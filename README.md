# Marshall

**Structure the work. Unlock the capacity.**

Marshall is an early-stage, modular toolkit for defining, organising, inspecting and safely automating structured work. It begins with Azure DevOps (AzDO) and may later provide capabilities to Dev Practica, MABOb and Starliner. It is **not** a monolithic application or an agent orchestration platform.

## Status

Exploratory project. One existing PowerShell automation has been used successfully by its author in a local environment. The repository is an initial handoff, not a production-ready toolkit. No GitHub repository has been created or pushed by this package.

## Layout

- `src/AzureDevOps/Ensure-PbiTasks.ps1`: initial working script, retained as a baseline.
- `project-charter.md`: mission, boundaries and principles.
- `AGENTS.md`: GitHub agent role, responsibilities and explicit exclusions.
- `docs/github-agent-brief.md`: first implementation assignment.
- `docs/decisions.md`: decisions and open questions.
- `tests/`: future test fixtures and automated checks.
- `examples/`: future sample configurations (never credentials).

## Existing automation

`Ensure-PbiTasks.ps1` executes saved query `0f06d72e-04de-4e7f-8f13-73967a62958e` by default and ensures each returned Product Backlog Item has child Tasks `QA` and `PO Sign off`, both with Activity `Development`. It uses a PAT supplied through the `AZDO_PAT` environment variable, is dry-run by default, and requires `-Apply` to write. The query defines the primary scope; optional exact Area Path and Iteration Path guards are supported.

Example (dry run):

```powershell
$env:AZDO_PAT = '<PAT from secure storage>'
./src/AzureDevOps/Ensure-PbiTasks.ps1 -Organization '<org>' -Project '<project>' -ExpectedAreaPath '<area>' -ExpectedIterationPath '<iteration>'
```

Review output before using `-Apply`. Do not commit tokens or real tenant configuration. The existing script has not yet been reviewed as a reusable library component; preserve it until regression coverage exists.

## Getting started

Read `project-charter.md`, then `AGENTS.md`, then `docs/github-agent-brief.md`. The first objective is a small, verifiable foundation, not broad feature delivery.
