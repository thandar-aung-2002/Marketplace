---
name: clean-architecture-development
description: Implement Marketplace features with Clean Architecture while respecting actual repository structure, approved requirements and ADRs, dependency boundaries, and verification constraints.
---

# Clean Architecture Development

Use this skill for implementation and refactoring tasks in the Marketplace repository.

## 1. Distinguish actual structure from intended architecture

Before proposing or changing code:

1. Inspect the solution, project files, source folders, test folders, namespaces, and project references.
2. Read `.github/copilot-instructions.md`.
3. Read the relevant sections of:
   - `docs/01-business-requirements.md`
   - `docs/02-system-architecture.md`
   - applicable ADRs under `docs/Decisions/`
4. Inspect nearby implementations, tests, naming patterns, and project conventions.

The repository currently has empty `src/` and `tests/` directories. The following are documented target architecture names, not confirmed existing projects:

- `Marketplace.Domain`
- `Marketplace.Application`
- `Marketplace.Infrastructure`
- `Marketplace.Web`

Never claim that a project, namespace, dependency, implementation, test project, or pattern exists unless repository inspection confirms it.

If the documented target architecture differs from actual repository structure, state the distinction and follow established code unless the task explicitly approves an architectural change.

## 2. Determine requirements and decision authority

Check project documentation before implementation:

- Follow approved business requirements.
- Follow Accepted ADRs.
- Treat Proposed ADRs as proposals, not approved architectural authority.
- Preserve explicitly unresolved decisions.

Do not silently turn recommendations or Proposed ADRs into approved requirements. Do not invent answers to unresolved decisions.

Pay particular attention to ADR-002's unresolved order lifecycle, cancellation, payment, and delivery-exception decisions.

## 3. Decide which layer owns a change

Identify the relevant responsibility before editing:

- **Domain:** business entities, invariants, and domain state transitions.
- **Application:** use cases, workflows, application validation, DTOs/results, and infrastructure-facing interfaces.
- **Infrastructure:** EF Core, SQL Server, Identity persistence, external-service implementations, and persistence implementations.
- **Web:** MVC controllers, ViewModels, Razor views, authentication presentation, middleware, and composition.

Explain the proposed layer ownership and affected files before implementation.

If the task would place behavior in MVC, Application, Domain, or Infrastructure in a way that conflicts with the documented boundaries, stop and resolve the placement rather than duplicating or leaking logic.

## 4. Respect dependency boundaries

Use the repository's actual project graph. The documented intended direction is:

- Domain: no project dependencies.
- Application: Domain.
- Infrastructure: Application and Domain.
- Web: presentation/composition root; may participate in Infrastructure composition as documented.

Do not introduce circular dependencies.

Do not put EF Core or HTTP concerns in Domain.

Do not put MVC or Infrastructure dependencies in Application.

Keep controllers focused on HTTP concerns and delegate business operations to Application use cases.

Do not expose Domain entities directly to views. Use established ViewModels or presentation models.

Do not expose `DbContext` directly to MVC controllers.

Infrastructure implementations should satisfy Application interfaces/ports.

If documented projects do not exist, do not fabricate project files or references; report that implementation cannot safely proceed against those names until the repository structure is created or clarified.

## 5. Reuse patterns and avoid unnecessary abstractions

Prefer:

- Existing namespaces and folder organization.
- Existing project-registration and dependency-injection patterns.
- Existing DTO, command, result, mapping, validation, authorization, and error-handling patterns.
- Existing repository/unit-of-work patterns only if genuinely present and useful.
- Existing test-project conventions.

Do not introduce abstractions merely to satisfy terminology.

Avoid unnecessary:

- Generic repositories.
- Duplicate service layers.
- Premature mapping frameworks.
- CQRS/Mediator infrastructure.
- Cross-cutting frameworks.
- Interfaces or abstractions that have no repository need.

Follow the existing style and smallest maintainable solution.

## 6. Avoid common Clean Architecture mistakes

- Business logic in MVC controllers or Razor views.
- EF Core or HTTP types in Domain.
- Application depending on Infrastructure or Web.
- Controllers accessing `DbContext` directly.
- Trusting client-supplied ownership or user identifiers.
- Passing Domain entities directly to views.
- Duplicate business logic across controllers, Domain, and services.
- Treating a Proposed ADR or recommendation as approved.
- Inventing ADR-002 StoreOrder statuses, transitions, cancellation outcomes/completion workflow, or payment/delivery workflows.
- Assuming an unapproved database, concurrency, or framework implementation strategy.
- Claiming that a project or test exists without repository inspection.

## 7. Request approval for significant architecture changes

Require human approval before:

- Creating or renaming solution projects.
- Changing project references or dependency direction.
- Introducing architectural layers or major frameworks.
- Changing aggregate boundaries.
- Resolving unresolved business decisions.
- Changing an Accepted ADR.

Do not unnecessarily ask for approval for ordinary implementation details already covered by approved requirements and architecture.

## 8. Inspect before implementation

Before editing:

1. Summarize the relevant requirement and architecture.
2. Identify actual and documented project structure.
3. Identify the ownership layer and possible files.
4. Inspect existing implementations and tests.
5. Identify unresolved or ambiguous decisions.
6. Ask about business-significant ambiguities or significant architecture changes.

During implementation:

- Make one focused change at a time.
- Preserve existing behavior and scope.
- Use asynchronous I/O for I/O operations.
- Apply server-side validation and object-level authorization.
- Use transactions when an approved atomic workflow requires them.
- Keep controllers thin and avoid duplicate business rules.

## 9. Verification

Before selecting commands:

1. Inspect available solution files, project files, build configuration, test projects, and repository scripts.
2. Determine the narrowest relevant command.

If no solution or test project exists:

- Report that fact.
- Do not claim that build or test verification passed.

After significant changes:

1. Build the solution or affected projects if available.
2. Run relevant unit or integration tests if available.
3. Run applicable repository checks.
4. Report commands and actual results honestly.

Never fabricate build, test, Git, or verification results.

## 10. Final report

Report:

- Files changed.
- Responsibilities or layers affected.
- Requirements and ADRs checked.
- Any unresolved or ambiguous decisions.
- Verification commands attempted.
- Actual verification results.
- Remaining issues or unavailable tooling/projects.

Do not claim success from compilation alone or when evidence is unavailable.
