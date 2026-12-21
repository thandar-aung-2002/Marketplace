# ADR-001: Store Ownership and Lifecycle

- **Status:** Accepted
- **Date:** 2026-12-21
- **Decision owners:** Marketplace project owner

## 1. Context

The marketplace allows one registered account to act as both a buyer and a seller.

A user becomes a seller by creating a store. The business requirements need an unambiguous policy for store ownership, store closure, and ownership transfer.

The policy must preserve historical order information and prevent users from bypassing the one-store limit by suspending or closing an existing store.

## 2. Decision

The following rules are approved:

### 2.1 Lifetime store ownership limit

- A user account may own at most one store during its lifetime.
- A user who has never created a store may create one, subject to the marketplace's store creation requirements.
- A user who already owns or previously created a store cannot create another store.
- Suspending a store does not release the user's store ownership allowance.

### 2.2 Store closure means suspension

- Normal store closure is implemented as suspension, not permanent deletion.
- A suspended store remains in the database.
- Suspension preserves its products, ownership information, and historical order records.
- A suspended store is not publicly available for new purchases.
- Existing order history must remain available to appropriately authorized users.
- Reactivation, if permitted, must restore the same store record and owner. It must not create a replacement store or release the lifetime ownership restriction.

The exact reactivation permissions and approval process are outside the scope of this decision.

### 2.3 Ownership cannot be transferred

- Store ownership is immutable in the initial marketplace version.
- Store owners cannot transfer their stores to another user.
- Administrators cannot transfer store ownership through normal marketplace functionality.
- Any future ownership-transfer capability requires a separate architectural decision and updated business requirements.

## 3. Database and implementation implications

The eventual database design must enforce these rules rather than relying only on application-level validation.

- Each store must have one required owner user ID.
- The owner user ID must be unique across all store records.
- Suspension must not remove or change the owner user ID.
- A suspended store must continue to participate in the lifetime uniqueness constraint.
- Store ownership must not be reassigned through ordinary application operations.
- Application services must verify store ownership using the authenticated user's identity.

A SQL Server unique constraint or unique index on `Store.OwnerUserId` is expected to enforce the one-store-per-user invariant.

The implementation must not use a filtered unique index that allows a suspended store's owner to create another store.

## 4. Alternatives considered

### Alternative A: One active store at a time

A user could create another store after the previous store was closed.

**Rejected:** This introduces additional lifecycle complexity and does not match the approved lifetime ownership policy.

### Alternative B: Permanent store deletion

A user could delete a store and create another one.

**Rejected:** Permanent deletion risks losing historical information and undermines the lifetime ownership rule.

### Alternative C: Store ownership transfer

A store could be transferred to another user.

**Rejected for the initial version:** Ownership transfer introduces additional authorization, audit, and historical ownership requirements.

## 5. Consequences

### Positive consequences

- Store ownership is unambiguous.
- Users cannot bypass the one-store limit by suspending a store.
- Historical order information can be preserved.
- Database enforcement is straightforward.
- Ownership authorization is easier to reason about and test.

### Trade-offs

- A user cannot start a replacement store after closing their original store.
- Mistaken store creation may have long-term consequences.
- Ownership transfer is unavailable in the initial version.
- Account deletion and its effect on an existing store require a separate policy decision.

## 6. Acceptance criteria

The eventual implementation must satisfy all of the following:

1. A user who has never created a store can create one.
2. A user who already owns a store cannot create a second store.
3. A suspended store still prevents its owner from creating another store.
4. Concurrent store creation attempts cannot result in two stores for the same user.
5. Store suspension preserves the store record and ownership information.
6. A suspended store cannot receive new purchases.
7. Historical orders remain available to authorized users after store suspension.
8. Store ownership cannot be changed through normal owner or administrator operations.
9. Database constraints enforce the lifetime one-store-per-user rule.
10. Reactivating a suspended store uses the same store record and owner.

## 7. Related documents

- `docs/01-business-requirements.md` (BR-004, BR-005, BR-013)
- `docs/02-system-architecture.md`

This decision must be reflected consistently in the business requirements, architecture documentation, database design, authorization rules, and automated tests.