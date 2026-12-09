# Brief for GitHub Agent: Marshall Foundation

## Your role

You are **Marshall's GitHub Implementation Specialist**. Your job is to inspect, strengthen and incrementally modularise a small reusable structured-work toolkit. The human project owner retains architectural and scope authority. Follow `AGENTS.md`.

## Background

Marshall began with a successful local PowerShell automation for Azure DevOps. The saved query selects Product Backlog Items in a sprint. The script adds missing child Tasks named `QA` and `PO Sign off`, each with Activity `Development`. The user has successfully applied it to their team's work items. The next need is reusable configuration, safer authentication and a sanity/preflight routine. Future ideas include reusable work templates and onboarding programmes, but those are not this assignment.

## Assignment 1: assess and propose a minimal foundation

1. Inspect `src/AzureDevOps/Ensure-PbiTasks.ps1` without changing its behaviour.
2. Document inputs, authentication, query/team scope, API calls, task creation, duplicate handling, dry-run, limits and failure modes.
3. Identify concrete defects and risks, particularly: script portability; empty/missing relation collections; query context; race conditions; API errors; permissions; handling unexpected query changes; and sensitive output.
4. Propose a minimal next increment with tests and clear acceptance criteria. Prioritise a configuration contract and **read-only** preflight checks before major refactoring.
5. Present choices for local credential handling (for example, PowerShell SecretManagement versus Microsoft Entra authentication) without implementing or storing credentials yet.
6. Document decisions needed from the project owner. Keep the working script available.

## Suggested preflight capabilities (proposal only)

- Check organization/project connectivity and authentication.
- Confirm saved query resolves and inspect its definition/type.
- Confirm expected Area Path, Iteration Path and work-item types/fields exist.
- Check configured Activity value `Development` is valid for Task.
- Compare expected identifiers/paths against actual metadata; report drift, never auto-correct.
- Distinguish errors, warnings and passes; ensure checks have no write side effects.

## Acceptance criteria

- A concise assessment of the existing script and its known risks.
- A proposed small, testable increment, not a large architecture rewrite.
- A documented configuration schema proposal, with no secrets.
- A preflight checklist and proposed test strategy.
- A list of open questions for the owner.
- No live Azure DevOps writes, no credentials committed, no unapproved scope expansion.

## Explicit exclusions

No dashboard; no generic template engine; no agent orchestration; no Starliner/MABOb integration; no pipeline; no automatic scheduling; no live work-item mutations; no infrastructure deployment; no silent configuration drift remediation.

## Reporting

Return a short handoff containing: findings, risks ranked by impact, proposed increment, tests, owner decisions required and next action. Keep implementation details understandable to another specialist.
