---
name: ef-core-sql-server
description: Apply EF Core and SQL Server work in Marketplace using inspected projects, Clean Architecture boundaries, approved ADRs, safe migrations, and honest verification.
---

# EF Core and SQL Server

Use this skill for persistence, EF Core, SQL Server, migrations, transactions, concurrency, and database-verification tasks in the Marketplace repository.

## 1. Inspect actual persistence implementation

Before proposing or changing persistence code:

1. Find solution and project files.
2. Inspect `src/`, `tests/`, and repository scripts.
3. Inspect packages and project references.
4. Find DbContext types, entity types, configuration classes, migrations, Identity setup, and provider configuration.
5. Find existing connection-string and secret-handling conventions.
6. Inspect existing Infrastructure and test patterns.

Do not assume any package, project, DbContext, entity, migration, configuration convention, or database project exists.

The repository currently has empty `src/` and `tests/` directories. The following are documented target architecture names, not confirmed existing projects:

- `Marketplace.Domain`
- `Marketplace.Application`
- `Marketplace.Infrastructure`
- `Marketplace.Web`

If actual structure conflicts with documentation, report the conflict and use confirmed repository structure.

## 2. Read governing documentation

Read `.github/copilot-instructions.md`, the Clean Architecture skill, relevant business requirements, architecture documentation, and applicable ADRs before persistence work.

Authority rules:

- Approved business requirements govern.
- Accepted ADRs govern.
- Proposed/recommendatory documents are not authority.
- Explicitly unresolved decisions must remain unresolved.

Do not convert unresolved StoreOrder lifecycle, cancellation, payment, or delivery-exception decisions into schema or status decisions.

## 3. EF Core architecture

Keep persistence implementation in Infrastructure.

Keep EF Core and SQL Server types out of Domain and Application.

Use Application interfaces/ports where appropriate rather than exposing EF Core or DbContext to MVC controllers.

Use actual project references and dependency directions. The documented intended direction is:

- Domain: no project dependencies.
- Application: Domain.
- Infrastructure: Application and Domain.
- Web: presentation/composition root and documented Infrastructure composition.

Do not introduce circular references or add projects/references without significant architectural approval.

Do not expose DbContext directly to MVC controllers or views.

Do not create generic repositories, unit-of-work abstractions, or excessive configuration abstractions unless they fit an inspected existing pattern or a specific need.

## 4. Entity and relationship configuration

Inspect existing entities and configurations before adding or changing mappings.

When approved requirements require persistence:

- Configure primary keys and foreign keys explicitly.
- Configure relationships and delete behavior intentionally.
- Do not infer cascade delete as safe for historical or store-scoped data.
- Use unique constraints and indexes for required invariants.
- Use decimal precision appropriate to approved values.
- Configure UTC timestamp storage according to actual SQL Server and application conventions.
- Use explicit entity configuration classes when that pattern exists or is established.
- Avoid reflection-heavy or unnecessary configuration frameworks.

Do not implement a schema for unresolved ADR-002 statuses or StoreOrder transitions.

### 4.1 Decimal database representation

ADR-003 approves decimal inventory quantities and up to three decimal places. It does not approve a specific SQL Server column type, precision/scale configuration, or rounding strategy.

Preserve the approved requirement to support decimal quantities and no more than three decimal places.

Explain available implementation choices, such as SQL Server decimal precision/scale options and application-side rounding/validation choices, and their trade-offs. Inspect existing conventions before recommending or applying a representation.

Do not silently choose a significant database representation or rounding policy as an approved design. Obtain approval before making a significant unapproved decimal representation decision.

### 4.2 Historical-data protection

Distinguish:

- **Soft deletion/archive:** logical lifecycle state; the record remains available for historical use.
- **Physical deletion:** actual row removal.
- **Historical order preservation:** order and purchase-time information must remain understandable and associated appropriately.
- **Immutable stock movement history:** stock movement records cannot be edited or deleted and corrections are new movements/adjustments.

Never configure cascading deletion or another relationship/delete behavior that destroys historical order records or stock movement records.

Review delete behavior carefully before changing relationships or migrations. Prefer explicit retention/archive behavior and preserve required foreign keys or historical snapshots where approved.

## 5. Marketplace database invariants

Documented approved invariants include:

- Store ownership and lifetime store-limit rules.
- Store closure as suspension, subject to ADR-001.
- Store-owner and cross-store authorization boundaries.
- Parent Order and separate StoreOrder records.
- Purchase-time product or variant price preservation.
- Historical order and inventory records.

Inventory must respect ADR-003:

- Simple products use product-level inventory.
- Variant products use independent variant-level inventory.
- Variants of a product share a unit.
- Inventory quantities support decimal values and up to three decimal places.
- Available = on-hand - reserved.
- Sellers enter on-hand; reserved is system-managed.
- Sellers cannot directly manipulate reserved stock.
- Reservations are tracked per StoreOrder.
- Stock reservation occurs on successful order placement, not cart addition.
- Pending StoreOrders retain reservations.
- Rejected StoreOrders release reservations.
- Cancellation requests alone do not release reservations.
- Reservations release after cancellation is completed.
- Shipment deducts on-hand and releases the associated reservation.
- Partial shipments are unsupported in the initial version.
- Stock movement history is complete and immutable.
- Corrections are new stock adjustments.

Do not define unresolved canonical StoreOrder statuses or transitions to implement these lifecycle effects.

## 6. SQL Server provider and configuration

Inspect actual startup/composition and configuration patterns before editing.

Provider configuration should remain in Infrastructure/composition code according to the actual project structure.

Connection strings and secrets:

- Do not commit real credentials or secrets.
- Do not hard-code production connection details.
- Use the repository/platform's established configuration mechanism.
- Do not invent environment-variable or secret-provider conventions without inspection.

No SQL Server provider configuration or secret convention is currently confirmed.

## 7. Migrations

Only use migrations when EF Core and migration tooling exist in an inspectable project.

Before migration work:

1. Inspect the DbContext location and startup project.
2. Inspect existing migration conventions and history.
3. Identify the target project/context.
4. Determine whether EF tooling is available.

When migrations are appropriate:

- Review generated migrations before application.
- Ensure migration names and organization follow existing conventions.
- Review data-loss and destructive-operation warnings.
- Preserve historical and audit records.
- Do not perform destructive schema/data changes without explicit approval.
- Do not assume migration rollback or application behavior.

Request approval for significant schema changes or destructive operations.

Report whether migration application was performed; do not imply success without command output.

## 8. Transactions and concurrency

Use transactions for approved atomic workflows such as inventory reservation/deduction/release only when those workflows and boundaries are clear.

Do not select or present an unapproved SQL Server concurrency strategy as an existing project decision.

Implementation choices that require later approval or investigation include, for example:

- locking;
- row versions or other optimistic concurrency;
- conditional updates;
- isolation level;
- retry policy;
- transaction scope;
- reservation record representation;
- overselling prevention mechanism.

Do not mix unresolved StoreOrder cancellation or status decisions into an inventory concurrency strategy.

For concurrent stock operations:

- Preserve on-hand/reserved invariants.
- Never allow on-hand to become negative or below reserved stock.
- Sellers may reduce on-hand to exactly reserved stock, not below it.
- Keep shipment deduction and reservation release atomic according to an approved implementation boundary.

### 8.1 Concurrency approval and verification

Preserve approved invariants independently of the chosen technical mechanism.

Inspect existing Infrastructure and database patterns before proposing a strategy.

Explain the proposed concurrency mechanism and trade-offs, including:

- correctness under concurrent operations;
- locking or contention behavior;
- retry and failure behavior;
- transaction scope;
- impact on throughput and maintainability.

Obtain human approval for a significant unapproved concurrency strategy.

Never claim concurrency safety without appropriate verification, such as applicable concurrent integration tests or other repository-approved evidence.

## 9. EF Core and SQL Server verification

Before running commands:

1. Inspect available solution/project files.
2. Inspect EF Core tooling/package availability.
3. Determine startup and migration project candidates.
4. Inspect test projects and database test configuration.

If no solution, EF Core project, DbContext, or test project exists:

- Report that fact.
- Do not claim that EF Core commands, migrations, builds, or tests passed.

When available:

- Run the narrowest relevant build.
- Run relevant persistence/integration tests.
- Review generated migrations.
- Report exact commands and actual output.

Never fabricate package, build, migration, test, or database results.

## 10. Significant approval boundaries

Require human approval before:

- Creating or renaming projects or changing project references.
- Adding a major persistence framework or changing providers.
- Changing aggregate boundaries or relationships with broad impact.
- Selecting a significant unapproved concurrency or decimal representation strategy.
- Resolving unresolved StoreOrder or payment lifecycle decisions.
- Applying destructive migrations or data changes.
- Changing an Accepted ADR.

Ordinary implementation choices already covered by approved requirements and existing repository patterns do not require extra approval.

## 11. Final report

Report:

- Actual projects/packages/DbContext/entities/configurations/migrations found.
- Files changed and responsibilities affected.
- Approved requirements/ADRs checked.
- Remaining unresolved business decisions.
- Migration review and data-risk findings.
- Commands attempted and actual results.
- Missing tooling or unavailable projects/tests.
