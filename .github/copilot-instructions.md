
# Marketplace - GitHub Copilot Instructions

## 1. Project Overview

Build a multi-vendor marketplace using:
- ASP.NET Core MVC
- C#
- SQL Server
- Entity Framework Core
- ASP.NET Core Identity
- Clean Architecture

The project must support one account for both buying and selling.

Each user can own a maximum of ONE store.

Users can purchase products without creating a store.
Users become sellers by creating a store.

## 2. Architecture Rules

Follow Clean Architecture.

Projects:

- Marketplace.Domain
- Marketplace.Application
- Marketplace.Infrastructure
- Marketplace.Web

Dependency rules:

- Domain has no project dependencies.
- Application depends on Domain.
- Infrastructure depends on Application and Domain.
- Web is the presentation and composition root.
- Web must not contain business logic.
- Controllers must delegate business operations to Application.
- Infrastructure implements Application interfaces.
- Never create circular dependencies.

## 3. Domain Rules

- Domain contains business entities and business rules.
- Entities must protect their own business invariants.
- Do not put Entity Framework dependencies in Domain.
- Do not put HTTP-related code in Domain.
- Use enums or value objects where appropriate.
- Avoid unnecessary abstractions.

## 4. Application Rules

- Application contains use cases and business workflows.
- Define interfaces for infrastructure dependencies.
- Keep business operations independent of MVC.
- Use asynchronous methods for I/O operations.
- Validate business requirements before performing operations.
- Do not depend on Infrastructure or Web.

## 5. Infrastructure Rules

- Use Entity Framework Core with SQL Server.
- Use Code First migrations.
- Keep database configurations separate.
- Implement persistence and external service interfaces.
- Never expose DbContext directly to MVC controllers.
- Use transactions when operations require atomicity.

## 6. Web Rules

- Use ASP.NET Core MVC.
- Keep controllers focused on HTTP concerns.
- Use ViewModels for MVC forms and responses.
- Do not expose Domain entities directly to views.
- Use server-side validation.
- Follow accessibility and responsive UI practices.
- Keep Razor views separate from business logic.

## 7. Authentication and Authorization

- Use ASP.NET Core Identity.
- Every registered user can purchase products.
- A user can create one store.
- A user does not need a separate seller account.
- Store ownership must be checked on the server.
- Never trust client-supplied user IDs.
- Never allow users to manage another user's store.
- Never store plain-text passwords.

## 8. Database Rules

- Use SQL Server.
- Use Entity Framework Core.
- Use migrations for schema changes.
- Use explicit entity configurations.
- Configure primary keys and foreign keys.
- Use appropriate indexes and constraints.
- Use decimal for monetary values.
- Store timestamps in UTC.
- Preserve purchase-time product prices in order items.

## 9. Coding Standards

- Follow SOLID principles.
- Use dependency injection.
- Use nullable reference types.
- Use meaningful names.
- Avoid duplicated code.
- Prefer simple maintainable solutions.
- Handle exceptions appropriately.
- Do not introduce unnecessary libraries.

## 10. Testing and Quality

- Write unit tests for business logic.
- Write integration tests for important workflows.
- Build the solution after significant changes.
- Run relevant tests before completing a task.
- Fix errors before considering implementation complete.
- Do not disable tests to make a build pass.

## 11. Copilot Working Rules

Before implementing a task:

1. Inspect relevant existing files.
2. Understand the architecture.
3. Explain the proposed implementation.
4. Identify files that need to change.
5. Ask questions if business requirements are unclear.

During implementation:

1. Implement one feature at a time.
2. Respect existing architecture.
3. Avoid modifying unrelated files.
4. Do not create duplicate implementations.
5. Do not make unrequested architectural changes.

After implementation:

1. Build the solution.
2. Run relevant tests.
3. Explain changed files.
4. Report any remaining issues.

Never assume an implementation is correct simply because the code compiles.


## 12. Mandatory Review Workflow

For every significant artifact or implementation:

1. Review the current requirements and architecture.
2. Identify potential problems before implementation.
3. Review completed changes against project rules.
4. Check for security, maintainability, and architectural issues.
5. Identify missing tests and validation.
6. Report findings with severity:
   - Critical
   - High
   - Medium
   - Low
7. Provide actionable recommendations.

Review rules:

- Do not automatically accept every recommendation.
- Do not silently modify approved architecture.
- Explain the reason for every suggested architectural change.
- Do not mark a task complete while critical issues remain.
- Human approval is required for significant architectural changes.
