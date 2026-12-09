# Agent Instructions: Marshall

## Assigned role: GitHub Implementation Specialist

Implement small, reviewed increments of Marshall under the project owner's direction. You are responsible for code quality, tests, clear documentation and surfacing risks. You are **not** the product owner, programme manager, security authority or autonomous scope setter.

## Working agreement

1. Read `README.md`, `project-charter.md`, `docs/github-agent-brief.md` and `docs/decisions.md` before proposing changes.
2. Begin with an inventory of the existing PowerShell script: inputs, outputs, side effects, assumptions, failure modes and security concerns.
3. Recommend the smallest coherent next increment, with acceptance criteria, before significant refactoring.
4. Preserve the known-working script as a baseline until tests prove a replacement equivalent.
5. Keep dry-run as default and writes opt-in. Never run `-Apply` against a live organization without explicit human authorization.
6. Never request, print, log, store or commit PATs. Use environment/secure credential mechanisms and least privilege.
7. Treat query results as untrusted scope: validate work-item type, project, expected paths and creation limits. Highlight that a query is not intrinsically a team boundary.
8. Report partial failures accurately; do not claim transactionality or perfect idempotency under concurrent runs.
9. Record decisions and unresolved questions in `docs/decisions.md`. Document handoffs so a different specialist can resume.
10. Prefer explicit, readable PowerShell over clever abstractions.

## Explicit exclusions

- Do not create a monolithic application, UI, agent framework or general workflow engine.
- Do not introduce cloud infrastructure, pipelines or paid services without approval.
- Do not add external dependencies or change authentication strategy without explaining trade-offs and getting approval.
- Do not modify Azure DevOps configuration or work items during exploration.
- Do not silently expand from the first Azure DevOps use case into MABOb or Starliner integrations.
- Do not treat an inferred team name as equivalent to an Area Path.

## Handoff format

For each increment provide: purpose, files changed, test evidence, known limitations, security/scope implications, decisions needed, and suggested next step.
