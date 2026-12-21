# ADR-003: Inventory and Stock Management

- **Status:** Accepted
- **Date:** 2026-12-21
- **Decision owners:** Marketplace project owner

## 1. Context

The marketplace supports customer orders containing products from multiple stores. Each participating store has a StoreOrder, and sellers manage their own StoreOrders.

Inventory decisions must support simple products, selectable-option products with variants, StoreOrder-level reservations, shipment deductions, stock adjustments, audit history, alerts, and reporting.

This decision does not define payment-provider behavior or unresolved StoreOrder lifecycle decisions from ADR-002.

## 2. Approved decisions

### 2.1 Reservations and StoreOrder lifecycle

- Stock is reserved when a buyer successfully places an order, not when a product is added to the cart.
- Reservations are tracked independently for each StoreOrder.
- Reservation must prevent overselling under concurrent purchases.
- There is no automatic reservation expiry in the initial version.
- Pending StoreOrders retain their reservations.
- Rejected StoreOrders release their reservations.
- Cancellation requests alone do not release reservations.
- Reservations are released after cancellation is completed.
- On-hand stock is deducted when the seller marks the StoreOrder as shipped.
- The corresponding reservation is released at shipment.
- A seller ships an entire StoreOrder in one shipment; partial shipments are not supported in the initial version.
- Stock deductions and reservation releases are concurrency-safe.

ADR-002 unresolved lifecycle decisions are preserved. This ADR does not define canonical StoreOrder status names or transitions, cancellation approval/rejection outcomes or states, or the workflow that represents cancellation completion.

### 2.2 Insufficient stock

- Checkout is blocked when requested quantities exceed available stock.
- Availability is validated during checkout.
- Buyers receive a clear message identifying the unavailable product or variant and available quantity.
- Backorders are not supported in the initial version.

### 2.3 Simple products and variants

- Simple products without selectable options use product-level inventory.
- Simple products have a product-level price.
- Products with selectable options use variants.
- Each variant has independent inventory.
- Each variant has its own price.
- Buyers select a variant before adding a variant product to the cart.
- All variants of a product use the same unit of measurement.
- Variants can be deactivated or archived.
- Variants used in orders cannot be permanently deleted.
- Zero available stock means the product or variant cannot be purchased.
- Sellers can manually adjust stock to zero.
- Product or variant deactivation prevents new purchases but does not invalidate existing orders or reservations.
- Product deletion is soft deletion/archive.
- Historical order information must be preserved.

### 2.4 Stock adjustments

- Sellers can increase or decrease stock for products or variants belonging to their own store.
- Every manual adjustment records:
  - Previous quantity.
  - Quantity change.
  - Reason.
  - Responsible user.
  - Timestamp.
- Stock cannot become negative.
- On-hand stock cannot be reduced below reserved stock.
- Sellers may reduce on-hand stock to exactly the reserved quantity.
- Stock adjustments are permitted while reservations exist if the reserved quantity remains protected.
- Stock adjustments are concurrency-safe.

### 2.5 Quantity, precision, and units

- Inventory supports decimal quantities.
- Every product has a defined unit of measurement.
- The predefined units include kg, g, litre, ml, metre, cm, and piece.
- Sellers select units from the predefined list; custom units are not supported.
- All variants of a product use the same unit.
- A product unit can be changed before the first order.
- Once a product has been used in an order, its unit cannot be changed.
- Stock quantities support up to three decimal places.
- The same precision applies to reservations, available quantities, order quantities, shipment deductions, and adjustments.

### 2.6 Stock quantities

- Sellers enter total physical stock as on-hand stock.
- Reserved stock is managed by the system.
- Available stock is calculated as:

  `Available Stock = On-hand Stock - Reserved Stock`

- Sellers cannot directly manipulate reserved stock.

### 2.7 Stock movement audit history

- The marketplace maintains complete stock movement history.
- History records initial stock creation, manual adjustments, reservations, reservation releases, and shipment deductions.
- Each movement records:
  - Product or variant.
  - Previous quantity.
  - Resulting quantity.
  - Quantity changed.
  - Movement type.
  - Reason.
  - Related order where applicable.
  - Responsible user.
  - Timestamp.
- Stock movement history cannot be edited or deleted.
- Corrections must be recorded as new stock adjustments.

### 2.8 Inventory alerts

- Sellers can configure a low-stock threshold for each product or variant.
- Low-stock alerts are based on available stock.
- A low-stock condition occurs when available stock reaches or falls below the configured threshold.
- Out-of-stock means available stock reaches zero.
- Low-stock and out-of-stock alerts are distinct.
- Alerts appear inside the seller dashboard only in the initial version.
- Email alerts are not sent in the initial version.
- Generate an alert when stock first enters a condition.
- Do not generate an alert for every subsequent stock change while the condition persists.
- Reset the condition after stock recovers above the threshold.
- Generate a new alert if the condition occurs again.
- Sellers can dismiss alerts.
- Dismissing an alert does not change stock or availability.
- Dismissed alerts remain in alert history.

### 2.9 Administrator access

- Administrators can view inventory information across all stores.
- Administrators can inspect stock quantities, stock movement history, and inventory alerts.
- Administrators cannot directly adjust seller inventory.
- Sellers can access only inventory information belonging to their own stores.

### 2.10 Inventory reporting

- Sellers can export inventory reports for their own stores.
- Administrators can export inventory reports across all stores.
- CSV and XLSX export formats are supported.
- Current inventory reports and stock movement history reports are supported.
- Export operations respect role permissions and store ownership.

## 3. Consequences

- Inventory availability and reservation behavior apply to successful orders and StoreOrders.
- Simple products and variant products require different inventory ownership and product/variant price handling.
- Store, product, variant, and historical order records must preserve enough information for approved historical and audit behavior.
- Sellers need store-scoped inventory, alert, adjustment, and export operations.
- Administrators have read/inspection/export access subject to approved conceptual scope, not direct adjustment authority.

## 4. ADR-002 dependencies and open questions

- ADR-002 remains authoritative for StoreOrder lifecycle decisions.
- The inventory effect of a Rejected StoreOrder can be documented because reservation release is approved, but canonical Rejected status representation and transition rules remain unresolved.
- Cancellation completion is not defined by ADR-002. This ADR can require that reservations release after cancellation is completed, but cannot define the workflow or cancellation states.
- Whole-Order buyer cancellation fan-out remains unresolved and is not assumed here.
- Accepted StoreOrder status representation and payment eligibility determination remain unresolved and are not used to define an inventory or payment workflow.
- Delivery-exception states, evidence, and workflow remain unresolved.
- Canonical StoreOrder status names and exact transitions remain unresolved.

## 5. Alternatives considered

### Alternative A: Reserve stock in the cart

Rejected: approved inventory policy reserves stock when a buyer successfully places an order.

### Alternative B: Partial StoreOrder shipments

Rejected: the initial version ships an entire StoreOrder in one shipment.

### Alternative C: Permanent deletion of variants or products with historical use

Rejected: variants used in orders cannot be permanently deleted and product deletion is soft deletion/archive.

## 6. Acceptance criteria

- Stock is not reserved when products are added to the cart.
- Successful order placement creates StoreOrder-specific reservations.
- Concurrent checkout cannot oversell inventory.
- Checkout rejects quantities exceeding available stock and identifies the unavailable item and available quantity.
- Pending StoreOrders retain reservations.
- Rejected StoreOrders release reservations.
- Cancellation requests alone do not release reservations.
- Completed cancellation releases reservations according to the approved lifecycle outcome.
- Shipping deducts on-hand stock and releases the corresponding reservation.
- A StoreOrder is shipped as one whole shipment in the initial version.
- Simple products use product-level price and inventory.
- Variant products use variant-level price and independent variant inventory.
- All variants of a product use the same unit.
- Stock cannot become negative or be reduced below reserved stock.
- Stock movement history is complete and immutable.
- Alert entry/reset/re-entry/dismissal behavior follows the approved rules.
- Sellers are restricted to their own inventory and reports.
- Administrators can inspect inventory/report across stores but cannot directly adjust seller inventory.

## 7. Related documents

- `docs/01-business-requirements.md`
- `docs/02-system-architecture.md`
- `docs/Decisions/ADR-001-store-ownership.md`
- `docs/Decisions/ADR-002-multi-store-order-architecture.md`
