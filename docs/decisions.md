# Decisions and Open Questions

## Established

- Working name: **Marshall**.
- Modular toolkit; Azure DevOps is first adapter, not the whole product.
- First artifact: PowerShell `Ensure-PbiTasks.ps1`.
- Saved query ID: `0f06d72e-04de-4e7f-8f13-73967a62958e`.
- Required Tasks: `QA` and `PO Sign off`; Activity: `Development`.
- Run locally for now; no pipeline in initial scope.
- Dry-run and scope validation are essential.
- Agent roles and explicit exclusions belong in project briefs.

## To decide

- Repository ownership, visibility and licensing.
- How to store per-environment configuration and team-to-path mappings.
- Whether and when to move from PAT to Microsoft Entra authentication.
- How to identify current iteration safely and detect query drift.
- Which module boundaries are justified by the second real use case.
- Where reusable work templates should ultimately live.

## Notes

The original script has been used successfully, but this repository does not assert that all error paths or concurrency cases have been tested.
