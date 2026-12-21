# Marketplace – System Architecture

## 1. Architecture Overview

The Marketplace application follows Clean Architecture using ASP.NET Core MVC.

The system consists of four main projects:

1. Marketplace.Domain
2. Marketplace.Application
3. Marketplace.Infrastructure
4. Marketplace.Web

The architecture separates business rules, application workflows, infrastructure implementations, and presentation concerns.

## 2. Project Responsibilities

### 2.1 Marketplace.Domain

Contains the core business model.

Responsibilities:
- Business entities
- Enumerations
- Value objects
- Domain business rules
- Domain exceptions

Examples:
- Store
- Product
- Category
- Order
- StoreOrder
- OrderItem
- Review

Rules:
- Must not depend on other projects.
- Must not contain Entity Framework Core dependencies.
- Must not contain ASP.NET Core MVC dependencies.
- Must not contain database access code.

### 2.2 Marketplace.Application

Contains application use cases and business workflows.

Responsibilities:
- Application services and use cases
- DTOs
- Interfaces
- Application validation
- Business workflow coordination

Examples:
- RegisterUser
- CreateStore
- CreateProduct
- UpdateProduct
- AddToCart
- PlaceOrder
- GetCustomerOrders

Rules:
- Depends only on Domain.
- Defines interfaces required by external services.
- Must not depend on Infrastructure.
- Must not depend on Web.
- Must not contain HTTP-specific logic.

### 2.3 Marketplace.Infrastructure

Contains external technology implementations.

Responsibilities:
- Entity Framework Core
- SQL Server integration
- Database context
- Entity configurations
- Database migrations
- Repository implementations where needed
- ASP.NET Core Identity persistence
- External service integrations

Rules:
- Implements interfaces defined by Application.
- Can depend on Application and Domain.
- Must not contain MVC controllers or Razor views.
- Must not own business workflows.

### 2.4 Marketplace.Web

Contains the presentation layer.

Responsibilities:
- ASP.NET Core MVC controllers
- Razor views
- ViewModels
- Authentication and authorization presentation
- Middleware
- Dependency injection composition root
- Static files

Rules:
- Controllers handle HTTP requests and responses.
- Controllers delegate application operations to Application.
- Use ViewModels for presentation.
- Never expose Domain entities directly to views.
- Never access DbContext directly from controllers.
- Keep business logic outside controllers.

## 3. Project Dependency Rules

Allowed project references:

- Marketplace.Domain: No project references.
- Marketplace.Application: Marketplace.Domain.
- Marketplace.Infrastructure: Marketplace.Application and Marketplace.Domain.
- Marketplace.Web: Marketplace.Application and Marketplace.Infrastructure.

Marketplace.Web is the composition root and registers Infrastructure implementations through dependency injection.

Dependency direction must point inward.

Infrastructure implements Application interfaces. Application must never depend on Infrastructure.

Circular project dependencies are prohibited.

## 4. Database Architecture

Database technology:
- Microsoft SQL Server
- Entity Framework Core
- Code First migrations

Database access is managed by Infrastructure.

Entity configurations must use IEntityTypeConfiguration.

Database migrations must be generated and reviewed before application.

## 5. Authentication Architecture

Use ASP.NET Core Identity.

Authentication responsibilities:
- User registration
- User login
- User logout
- Password management
- Account security
- Role-based administration

A registered user can act as both buyer and seller.

Every user can purchase products.

A user becomes a seller by creating a store.

Each user account can own at most one store during its entire lifetime.

Store closure is suspension, not permanent deletion. Suspending a store preserves the store record, owner, products, and historical order information. A suspended store cannot receive new purchases. If reactivation is permitted, it must reactivate the same store record and owner; suspension does not permit a replacement store. Store ownership cannot be transferred.

Identity implementation and persistence belong in Infrastructure. Application-facing operations must be exposed through appropriate interfaces.

The Domain layer must not depend on ASP.NET Core Identity.

## 6. Marketplace Domain Relationships

### User and Store
- One user account can own zero or one store during its entire lifetime.
- Each store has exactly one owner.
- A suspended store remains associated with its owner and counts toward the lifetime store limit.
- A suspended store cannot receive new purchases.
- Reactivation, if permitted, must use the same store record and owner.
- Store ownership cannot be transferred.
- A user can purchase without owning a store.

### Store and Product
- One store can have multiple products.
- Every product belongs to one store.
- Store owners can manage only their own products.

### Order and StoreOrder
- One order belongs to one buyer.
- One order can contain products from multiple stores.
- One StoreOrder represents the portion of an order belonging to one store.
- One StoreOrder contains multiple order items.
- Each participating store receives a separate StoreOrder.
- Sellers independently manage only their own StoreOrders.
- A seller's rejection does not cancel StoreOrders belonging to other stores.
- Only accepted StoreOrder portions are eligible for payment collection.
- Accepted status representation and determination of payment eligibility remain unresolved. No payment provider, payment-provider workflow, or payment status is defined.
- A StoreOrder remains pending without an automatic rejection if the seller does not respond in the initial version.
- Sellers may request cancellation of their accepted StoreOrders with a reason.
- Cancellation is not available after shipment, including seller cancellation requests.
- Buyers may request cancellation of their own orders or individual StoreOrders with a reason; the relevant seller reviews the request and an authorized administrator may intervene.
- The effect of a buyer request to cancel the customer order is unresolved and must not be interpreted as automatically cancelling all StoreOrders or requiring separate requests for every StoreOrder.
- Cancellation approval/rejection outcomes and cancellation status transitions are unresolved.
- Cancellation of one StoreOrder does not automatically cancel others, and cancellation is not available after shipment.
- Sellers mark their own StoreOrders as shipped; buyers confirm delivery for their own StoreOrders.
- Administrators may resolve delivery exceptions.
- Administrator intervention and delivery-exception resolution are approved capabilities, but exact administrator roles, permissions, and operational workflows remain unresolved.
- Delivery-exception states, evidence requirements, and resolution workflow are unresolved.
- The overall order is completed only when every StoreOrder reaches a final outcome; delivered, rejected, and cancelled are conceptual final outcomes, while pending or processing portions prevent completion.
- Canonical StoreOrder status names and exact transitions are not approved.
- Returns and refunds after shipment are deferred.

### OrderItem
- Belongs to one StoreOrder.
- References the purchased product.
- Preserves the product name and unit price at purchase time.
- Stores the purchased quantity.

### Inventory

Inventory architecture is store-scoped and must preserve the distinction between simple-product and variant inventory:

- Simple products use product-level price and inventory.
- Products with selectable options use variants.
- Each variant has independent inventory and its own price.
- All variants of one product use the same unit of measurement.
- A simple product or variant has on-hand, reserved, and available stock. Available stock is on-hand stock minus reserved stock.
- Sellers enter on-hand stock. Reserved stock is maintained by the system and cannot be directly manipulated by sellers.
- A reservation is associated with the applicable StoreOrder and is created when a buyer successfully places an order.
- Pending StoreOrders retain reservations. Rejected StoreOrders release reservations; cancellation requests do not, and completed cancellation releases reservations.
- Shipment of a whole StoreOrder deducts on-hand stock and releases the associated reservation. Partial shipment is not supported in the initial version.
- Stock adjustments, shipment deductions, and reservation releases must preserve inventory invariants and remain concurrency-safe.
- Stock cannot become negative or be reduced below reserved stock. Sellers may reduce on-hand stock to exactly the reserved quantity, but never below the reserved quantity.
- Stock movement history is append-only and records inventory movements and their related orders where applicable.
- Low-stock and out-of-stock alerts are seller-dashboard concerns based on available stock.
- Sellers access and report only their own store inventory. Administrators can inspect/report inventory across stores but cannot directly adjust seller inventory.
- Current inventory and stock movement history can be exported in CSV and XLSX formats subject to role and store ownership.

Clean Architecture responsibilities for inventory are conceptual:

- Domain responsibilities include inventory invariants, simple-product versus variant inventory rules, units and precision, on-hand/reserved/available calculations, and append-only movement semantics.
- Application responsibilities coordinate checkout availability validation, successful-order StoreOrder reservations, rejection/cancellation/shipment inventory effects, adjustments, alerts, and reporting use cases.
- Infrastructure responsibilities implement persistence and external export/reporting adapters while preserving Application-defined inventory workflows.
- MVC presentation responsibilities provide seller and administrator views/controllers and delegate inventory operations to Application use cases.

The architecture does not approve a SQL Server concurrency strategy or specify entities, database schemas, EF Core configurations, migrations, or concrete implementation mechanisms.

ADR-002 StoreOrder status and lifecycle decisions remain authoritative. This inventory architecture does not define canonical StoreOrder statuses or transitions, cancellation outcomes/completion workflow, whole-Order cancellation fan-out, or payment eligibility workflows.

## 7. Application Request Flow

The standard request flow is:

1. Browser sends an HTTP request.
2. MVC controller receives the request.
3. Controller validates the request model.
4. Controller invokes an Application use case.
5. Application coordinates business operations.
6. Application uses required interfaces.
7. Infrastructure implements database or external operations.
8. Results return to the controller.
9. Controller returns a View or redirects.

Controllers must not contain database business logic.

## 8. Testing Architecture

Create two initial test projects:

- Marketplace.UnitTests
- Marketplace.IntegrationTests

Unit tests:
- Test domain business rules.
- Test application use cases.
- Test validation and business constraints.

Integration tests:
- Test database operations.
- Test important application workflows.
- Test authentication and authorization.
- Test MVC request workflows where appropriate.

Tests must be automated and repeatable.

## 9. Dependency Injection

Infrastructure exposes a registration extension method for its implementations.

Web acts as the composition root and registers Application and Infrastructure services.

Controllers receive their dependencies through constructor injection.

## 10. Architecture Quality Rules

- No business logic in MVC controllers.
- No direct database access from controllers.
- No Entity Framework dependencies in Domain.
- No Infrastructure dependency in Application.
- No circular project dependencies.
- No duplicated business logic.
- No direct exposure of persistence entities as MVC ViewModels.
- All ownership checks must be enforced server-side.
- Important business workflows must have automated tests.

## 11. Future Extensions

The architecture should allow future integration of:

- Payment gateways
- Shipping providers
- Email notifications
- Product image storage
- Seller commissions
- Order tracking
- Marketplace reporting
- Background processing

These extensions must not compromise Clean Architecture.