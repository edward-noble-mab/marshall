# Marshall: Project Charter

## Purpose

Provide small, composable capabilities that turn structured knowledge and repeatable work patterns into manageable action. Reduce administrative friction and unexpected change while preserving human oversight.

## Initial context

A local PowerShell script successfully created missing QA and PO Sign off Tasks for sprint PBIs selected by a saved Azure DevOps query. This is Marshall's first concrete example. Other possible consumers include MABOb (developer onboarding), Dev Practica (structured learning), and Starliner (cross-platform context and agent coordination).

## Principles

1. **Complexity must justify itself.** Start with a working example and extract abstractions only when needed.
2. **Modules, adapters and extensions, not an all-encompassing app.** Avoid coupling work definitions to Azure DevOps.
3. **Safe by default.** Read/plan before write; explicit apply; validate scope and permissions; audit outcomes.
4. **Specialists have defined responsibilities.** Humans and agents need identifiable roles, ownership and handoffs.
5. **Context survives participants.** Record decisions, assumptions, interfaces and unresolved questions in the repository.
6. **Detect drift, do not silently repair it.** Environment checks should report unexpected changes for human review.
7. **Learning is demonstrated capability.** Onboarding acceptance criteria should describe observable outcomes, not merely documents read.

## Initial deliverables

- Preserve and document the existing Azure DevOps script.
- Establish a minimal repository structure and contribution conventions.
- Prototype configuration, credential handling and environment preflight in small increments.
- Later, prove one structured onboarding work template can be instantiated, only after the foundation is understood.

## Explicitly out of scope for the first iteration

- A dashboard or web application.
- A generic workflow engine or multi-agent orchestration framework.
- Automated onboarding programme generation.
- Azure DevOps Pipelines, scheduled execution or unattended production deployment.
- Broad integrations with Starliner, MABOb or other platforms.
- Auto-correction of changed Area Paths, query definitions or team settings.
- Expanding the work-item mutation surface without review.

## Success criteria for the first increment

A developer can understand the existing script, run a safe dry run locally, identify required configuration, and inspect a clear preflight result. No new write operation occurs without deliberate approval.

## Ownership and authority

Project owner sets priorities and approves scope changes. GitHub agent acts as an implementation specialist, proposing rather than unilaterally deciding architecture or consequential changes. Human approval is required for applying work-item changes and changing security posture.
