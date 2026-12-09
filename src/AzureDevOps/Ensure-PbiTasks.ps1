#Requires -Version 5.1
<#
.SYNOPSIS
  Ensure QA and PO Sign off child tasks exist for each PBI in a saved Azure DevOps query.
.DESCRIPTION
  Dry-run by default. Requires AZDO_PAT environment variable with Work Items read/write access.
  The saved flat query defines scope. Optional AreaPath and IterationPath guards restrict it further.
.EXAMPLE
  $env:AZDO_PAT = 'your-token'
  .\Ensure-PbiTasks.ps1 -Organization 'myorg' -Project 'myproject'
.EXAMPLE
  .\Ensure-PbiTasks.ps1 -Organization 'myorg' -Project 'myproject' -ExpectedAreaPath 'myproject\TeamA' -ExpectedIterationPath 'myproject\Sprint 42' -Apply
#>
[CmdletBinding(SupportsShouldProcess=$true, ConfirmImpact='High')]
param(
    [Parameter(Mandatory=$true)][string]$Organization,
    [Parameter(Mandatory=$true)][string]$Project,
    [string]$QueryId = '0f06d72e-04de-4e7f-8f13-73967a62958e',
    [string]$Team,
    [string]$ExpectedAreaPath,
    [string]$ExpectedIterationPath,
    [ValidateRange(1,10000)][int]$MaxCreates = 50,
    [switch]$Apply
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($env:AZDO_PAT)) { throw 'Set AZDO_PAT to a PAT with Work Items read/write permission before running.' }
$token = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(':' + $env:AZDO_PAT))
$headers = @{ Authorization = "Basic $token"; Accept = 'application/json' }
$base = 'https://dev.azure.com/{0}/{1}' -f [uri]::EscapeDataString($Organization), [uri]::EscapeDataString($Project)
function Invoke-AzdoGet([string]$Uri) { Invoke-RestMethod -Uri $Uri -Method Get -Headers $headers }
function Get-WorkItem([int]$Id) {
    Invoke-AzdoGet "$base/_apis/wit/workitems/$($Id)?`$expand=relations&api-version=7.1"
}
$teamPart = if ($Team) { '/' + [uri]::EscapeDataString($Team) } else { '' }
$queryUrl = "$base$teamPart/_apis/wit/wiql/$($QueryId)?api-version=7.1"
$result = Invoke-AzdoGet $queryUrl
if ($result.queryType -ne 'flat') { throw 'The saved query must be a flat list of work items.' }
$ids = @(@($result.workItems) | ForEach-Object { [int]$_.id } | Sort-Object -Unique)
Write-Host "Query returned $($ids.Count) work items. Mode: $(if ($Apply) {'APPLY'} else {'DRY RUN'})"
$planned = [System.Collections.Generic.List[object]]::new()
$skipped = 0
$errors = 0
foreach ($id in $ids) {
    try {
        $parent = Get-WorkItem $id
        $f = $parent.fields
        if ($f.'System.WorkItemType' -ne 'Product Backlog Item') {
            throw "Query returned non-PBI type '$($f.'System.WorkItemType')'."
        }
        if ($f.'System.TeamProject' -ne $Project) { throw 'PBI belongs to a different project.' }
        if ($ExpectedAreaPath -and $f.'System.AreaPath' -ne $ExpectedAreaPath) { throw "Area Path does not match expected value: $($f.'System.AreaPath')" }
        if ($ExpectedIterationPath -and $f.'System.IterationPath' -ne $ExpectedIterationPath) { throw "Iteration Path does not match expected value: $($f.'System.IterationPath')" }
        $childIds = @(@($parent.PSObject.Properties['relations'].Value) | Where-Object { $_.rel -eq 'System.LinkTypes.Hierarchy-Forward' } | ForEach-Object { [int]([regex]::Match($_.url, '/(\d+)$').Groups[1].Value) })
        $existing = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach ($childId in $childIds) {
            $child = Get-WorkItem $childId
            if ($child.fields.'System.WorkItemType' -eq 'Task') {
                [void]$existing.Add(([string]$child.fields.'System.Title').Trim())
            }
        }
        foreach ($title in @('QA','PO Sign off')) {
            if ($existing.Contains($title)) {
                Write-Host "[EXISTS] PBI $id : $title"
                $skipped++
            } else {
                $planned.Add([pscustomobject]@{ ParentId=$id; ParentTitle=$f.'System.Title'; Title=$title; AreaPath=$f.'System.AreaPath'; IterationPath=$f.'System.IterationPath' })
                Write-Host "[MISSING] PBI $id : $title"
            }
        }
    } catch {
        $errors++
        Write-Warning "PBI $id skipped: $($_.Exception.Message)"
    }
}
Write-Host "Planned creations: $($planned.Count); existing tasks: $skipped; validation/read errors: $errors"
if ($errors -gt 0) { throw 'Aborting: at least one PBI could not be validated or read. No changes were made.' }
if ($planned.Count -gt $MaxCreates) { throw "Aborting: $($planned.Count) tasks exceed MaxCreates=$MaxCreates." }
if (-not $Apply) { Write-Host 'Dry run only. Use -Apply to create tasks.'; return }
if (-not $PSCmdlet.ShouldProcess("$($planned.Count) child tasks in $Project", 'Create missing tasks')) { return }
$created = 0
$failed = 0
foreach ($item in $planned) {
    try {
        # Recheck each parent immediately before creation to reduce duplicate risk.
        $fresh = Get-WorkItem $item.ParentId
        if ($fresh.fields.'System.WorkItemType' -ne 'Product Backlog Item' -or
            $fresh.fields.'System.AreaPath' -ne $item.AreaPath -or
            $fresh.fields.'System.IterationPath' -ne $item.IterationPath) { throw 'Parent type/scope changed since planning.' }
        $freshChildren = @(@($fresh.PSObject.Properties['relations'].Value) | Where-Object { $_.rel -eq 'System.LinkTypes.Hierarchy-Forward' })
        $alreadyThere = $false
        foreach ($link in $freshChildren) {
            $childId = [int]([regex]::Match($link.url, '/(\d+)$').Groups[1].Value)
            $child = Get-WorkItem $childId
            if ($child.fields.'System.WorkItemType' -eq 'Task' -and ([string]$child.fields.'System.Title').Trim() -ieq $item.Title) { $alreadyThere = $true; break }
        }
        if ($alreadyThere) { Write-Host "[EXISTS NOW] PBI $($item.ParentId) : $($item.Title)"; continue }
        $patch = @(
            @{op='add';path='/fields/System.Title';value=$item.Title},
            @{op='add';path='/fields/System.AreaPath';value=$item.AreaPath},
            @{op='add';path='/fields/System.IterationPath';value=$item.IterationPath},
            @{op='add';path='/fields/Microsoft.VSTS.Common.Activity';value='Development'},
            @{op='add';path='/relations/-';value=@{rel='System.LinkTypes.Hierarchy-Reverse';url="https://dev.azure.com/$([uri]::EscapeDataString($Organization))/_apis/wit/workItems/$($item.ParentId)"}}
        ) | ConvertTo-Json -Depth 8
        $uri = "$base/_apis/wit/workitems/`$Task?api-version=7.1"
        $newTask = Invoke-RestMethod -Uri $uri -Method Post -Headers $headers -ContentType 'application/json-patch+json' -Body $patch
        $created++
        Write-Host "[CREATED] Task $($newTask.id) : $($item.Title) -> PBI $($item.ParentId)"
    } catch {
        $failed++
        Write-Warning "Failed to create '$($item.Title)' for PBI $($item.ParentId): $($_.Exception.Message)"
    }
}
Write-Host "Finished. Created: $created; failed: $failed; originally existing: $skipped"
if ($failed -gt 0) { throw "$failed task creations failed. Review warnings before retrying." }
