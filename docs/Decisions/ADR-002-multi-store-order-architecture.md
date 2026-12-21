# ADR-002: Multi-store Order Architecture

- **Status:** Accepted
- **Date:** 2026-12-21
- **Decision owners:** Marketplace project owner

## 1. Context

The marketplace allows one customer-facing order to contain products from multiple stores. Existing documentation represents the store-specific portion of an order as a `StoreOrder`, but it does not fully state seller authority, cancellation behavior, shipment and delivery confirmation, or overall order completion.

This decision defines only the approved multi-store order behavior. It does not define a payment-provider workflow.

## 2. Approved decisions

### 2.1 Customer order and store orders

- One customer-facing `Order` may contain products from multiple stores.
- Each participating store receives a separate `StoreOrder`.
- A seller independently manages only their own `StoreOrder`.

### 2.2 Independent seller outcomes

- A seller's rejection of its `StoreOrder` does not cancel the other stores' portions.
- Only accepted `StoreOrder` portions are eligible for payment collection.
- Accepted status representation and determination of payment eligibility remain unresolved.
- This decision does not approve a payment provider, payment-provider workflow, or payment status.
- A `StoreOrder` remains pending if its seller does not respond.
- The initial version does not automatically reject a `StoreOrder` when a seller does not respond.

### 2.3 Seller cancellation

- A seller may request cancellation of their accepted `StoreOrder`.
- The cancellation request must include a reason.

### 2.4 Buyer cancellation

- A buyer may request cancellation of their own customer `Order` or individual `StoreOrders`.
- The effect of a buyer's request to cancel the customer `Order` is unresolved. This must not be interpreted as automatically cancelling all `StoreOrders` or as requiring separate requests for every `StoreOrder`. Ability to request cancellation of an individual `StoreOrder` remains approved.
- A buyer cancellation request must include a reason.
- The relevant seller reviews buyer cancellation requests.
- An authorized administrator may intervene in cancellation requests.
- Cancellation of one `StoreOrder` does not automatically cancel other `StoreOrders`.
- Approval/rejection outcomes and cancellation status transitions are unresolved. No cancellation states or transition rules are approved by this ADR.
- Administrator intervention in cancellation requests is an approved business capability, but the exact administrator role, permissions, and operational workflow remain unresolved.

### 2.5 Shipment and delivery

- Cancellation is not available after shipment in the initial version.
- Returns and refunds after shipment are deferred.
- Sellers mark their own `StoreOrders` as shipped.
- Buyers confirm delivery for their own `StoreOrders`.
- Administrators may resolve delivery exceptions.
- Delivery-exception states, evidence requirements, and resolution workflow remain unresolved.
- Administrator resolution of delivery exceptions is an approved business capability, but the exact administrator role, permissions, and operational workflow remain unresolved.

### 2.6 Overall order completion

- The overall `Order` is completed only when every `StoreOrder` reaches a final outcome.
- `Delivered`, `Rejected`, and `Cancelled` are conceptual final outcomes.
- Canonical status names and exact `StoreOrder` transitions are not approved.
- Pending or processing `StoreOrders` prevent overall completion.

## 3. Documented consequences

- Store-specific actions must be scoped to the owning store and its `StoreOrder`.
- Customer-facing order information may span multiple `StoreOrders`, while seller-facing management must remain store-specific.
- Independent seller and buyer actions can produce mixed outcomes across the `StoreOrders` in one customer `Order`.
- Overall order completion cannot be inferred from only one `StoreOrder` reaching a final outcome.

## 4. Unresolved questions

The following questions are not decided by ADR-002 and must not be inferred:

- The effect of a buyer request to cancel the customer `Order`; neither automatic cancellation of all `StoreOrders` nor a requirement for separate `StoreOrder` requests is approved.
- The exact `StoreOrder` status names and transitions outside the conceptual final outcomes stated above.
- Cancellation approval/rejection outcomes and cancellation status transitions.
- The authority and workflow for a seller to request cancellation of an accepted `StoreOrder`.
- The exact roles or permissions that constitute an "authorized administrator" and the workflows for administrator cancellation intervention and delivery-exception resolution.
- The representation of accepted status and the determination of payment eligibility.
- Whether and how payment collection is initiated or recorded.
- Delivery-exception states, required evidence, and resolution workflow.

## 5. Related documents

- `docs/01-business-requirements.md` (BR-010 and BR-011)
- `docs/02-system-architecture.md`
- `docs/Decisions/ADR-001-store-ownership.md`
