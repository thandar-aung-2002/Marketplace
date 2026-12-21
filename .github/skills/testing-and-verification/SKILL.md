---
name: testing-and-verification
description: Plan, write, execute, and report Marketplace tests from inspected repository infrastructure and approved requirements and ADRs without inventing test frameworks or unresolved behaviors.
---

# Testing and Verification

Use this skill to plan, write, execute, and report tests for the Marketplace repository. It focuses on test strategy, test quality, execution, verification evidence, and honest reporting.

This skill complements, but does not replace:

- `clean-architecture-development`, which covers repository structure and Clean Architecture boundaries.
- `ef-core-sql-server`, which covers persistence and SQL Server practices.
- `business-requirements-adr-compliance`, which supplies approved scope, traceability, acceptance criteria, and unresolved-decision boundaries.

## 1. Inspect repository and test infrastructure

Before planning or executing tests:

1. Inspect solution/project files, source folders, test folders, packages, project references, and repository scripts.
2. Identify actual test projects and test frameworks.
3. Inspect existing fixtures, test hosts, database setup, configuration, and external-service boundaries.
4. Identify available SDK and repository-supported commands.
5. Confirm whether SQL Server test infrastructure exists.

Do not assume test projects, frameworks, packages, commands, project references, or test infrastructure exist.

The repository is currently documentation-first. `src/` and `tests/` must be re-inspected for implementation and test artifacts; empty directories or absent project files mean test execution is not possible unless the repository has since been created.

## 2. Derive tests from approved scope

Use:

- approved business requirements;
- Accepted ADRs;
- reviewed acceptance criteria;
- actual implementation and repository interfaces.

Classify test intent:

- approved behavior;
- implementation detail;
- unresolved decision;
- out-of-scope behavior;
- not implementable because infrastructure or code is unavailable.

Do not invent test expectations for unresolved ADR-002 order, cancellation, payment, or delivery workflows.

## 3. Select appropriate test levels

Select the smallest useful level that proves the behavior:

- **Unit test:** isolated domain/application policy or deterministic helper behavior.
- **Integration test:** interaction across real application/persistence boundaries.
- **Functional/MVC test:** HTTP routing, model binding, controller/action behavior, authorization, or MVC responses.
- **End-to-end test:** critical workflows spanning multiple real application boundaries.

Do not duplicate the same business rule unnecessarily at every level.

Use unit tests for isolated invariants and use-case behavior. Use integration or functional tests for boundary behavior. Use end-to-end tests only for critical workflows that require cross-boundary evidence.

## 4. Project-specific test areas

Test approved behavior only where implementation exists or sufficiently representative infrastructure is available:

- one-store-per-account lifetime and store suspension/identity preservation;
- store ownership and store-management authorization;
- StoreOrder ownership and seller isolation;
- multi-store Order/StoreOrder behavior that is approved;
- simple-product product-level inventory;
- variant inventory and independent variant prices;
- reservations, available stock, rejection release, completed-cancellation release, shipment deduction/release, and no partial shipment;
- stock cannot be negative;
- on-hand stock cannot fall below reserved stock;
- sellers may reduce on-hand exactly to reserved stock;
- immutable stock movement history and correction entries;
- alert entry/reset/re-entry/dismissal behavior;
- inventory report scope and formats;
- insufficient-stock checkout behavior;
- decimal quantity precision and unit rules.

Do not add test expectations for unresolved ADR-002 canonical statuses/transitions, cancellation outcomes/completion workflows, payment/accepted-status workflows, or delivery-exception workflows.

## 5. SQL Server versus provider substitutes

Do not treat EF Core InMemory testing as equivalent to SQL Server integration testing.

When behavior depends on SQL Server semantics, constraints, transactions, isolation, locking, or concurrency:

- use a real, isolated SQL Server test environment when available and authorized;
- clearly report SQL Server-specific behavior as unverified if only provider substitutes or no database infrastructure are available.

Provider substitutes may be appropriate for isolated application or mapping behavior if their limitations are identified. They must not be presented as evidence of SQL Server-specific behavior.

## 6. Concurrency and transaction testing

When approved behavior requires concurrency safety:

- test approved invariants, including:
  - no overselling;
  - reservation safety;
  - stock never negative;
  - on-hand stock never falling below reserved quantities;
  - StoreOrder-specific reservation behavior where approved;
  - approved shipment deduction/reservation-release effects;
- use controlled, repeatable concurrent operations;
- include failure/rollback scenarios supported by the actual test infrastructure.

Do not prescribe or assume an unapproved technical concurrency mechanism.

Explain the technical mechanism's trade-offs and obtain required approval before installing or changing infrastructure for an unapproved strategy.

Never claim concurrency safety without appropriate execution evidence.

## 7. Authorization and isolation

Where applicable, test:

- unauthenticated and unauthorized access;
- store-owner versus non-owner access;
- seller access only to their own StoreOrder(s);
- buyer access only to their own Order/StoreOrder resources;
- administrator scope defined by approved capabilities;
- cross-store data isolation;
- forged or changed ownership identifiers;
- inventory/report/export scope.

Do not invent administrator roles or permissions not approved.

## 8. Test quality

Tests should be:

- deterministic;
- isolated;
- repeatable;
- self-cleaning;
- appropriately scoped;
- independent of uncontrolled wall-clock, network, payment, or production dependencies;
- explicit about setup, expected invariant, and cleanup.

Avoid tests that depend on:

- production databases;
- real payment providers;
- external services;
- personal credentials;
- uncontrolled shared environments.

Use test doubles for external services only where they do not undermine the behavior being proven. Report which boundary is simulated.

## 9. Framework and package selection

If a test framework or package is not already established:

- recommend suitable options for the actual repository type;
- explain trade-offs;
- separate framework choice from package installation approval.

Common .NET options may include xUnit, NUnit, or MSTest for unit/integration tests and a suitable ASP.NET Core test host or browser test tool for functional/end-to-end coverage. Package or tool choices must be based on inspected repository needs, not assumed.

Do not install packages or change project configuration without explicit approval.

Do not add packages for speculative coverage or introduce unnecessary test frameworks.

## 10. Inspect before execution

Before running commands:

1. Inspect solution/project files, test projects, package references, and repository scripts.
2. Confirm SDK/tool availability.
3. Determine the narrowest supported command.
4. Confirm SQL Server test environment availability if required.
5. Identify whether credentials or external services are required and avoid unsafe execution.

If no solution, test project, framework, or supported command exists:

- report that fact;
- do not claim tests can pass or coverage can be achieved.

## 11. Execution and evidence

When supported infrastructure exists:

1. Build the narrowest relevant projects.
2. Run the smallest relevant test scope.
3. Escalate only if targeted results require broader coverage.
4. Capture exact commands and actual output.
5. Report build, test, and coverage results separately.

Distinguish:

- planned;
- written;
- executed;
- passed;
- failed;
- skipped;
- blocked;
- not run.

Never fabricate build, test, coverage, or Git results.

Coverage is achieved only with actual coverage execution and evidence. Do not claim coverage from test presence alone.

When automated tests are unavailable:

- recommend appropriate manual or non-automated verification if useful;
- clearly identify the limitation;
- do not represent it as automated test evidence.

## 12. Handoff

Use:

- `clean-architecture-development` for repository structure and layer placement;
- `ef-core-sql-server` for persistence and SQL Server test design;
- `business-requirements-adr-compliance` for approved scope and acceptance criteria.

This skill should consume their findings rather than duplicate general architecture, persistence, or requirements-compliance instructions.

## 13. Final report

Report:

- repository/test infrastructure found;
- test scope and test levels selected;
- requirements/ADRs traced;
- unresolved items excluded;
- tests planned/written/executed/skipped/not run;
- build/test/coverage evidence;
- SQL Server-specific verification limitations;
- commands attempted and actual results;
- remaining risks and unavailable tooling.
