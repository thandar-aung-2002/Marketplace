---
name: business-requirements-adr-compliance
description: Ensure Marketplace implementations trace to approved business requirements and Accepted ADRs, preserve unresolved decisions, and obtain approval for material business-rule changes.
---

# Business Requirements and ADR Compliance

Use this skill to determine whether a Marketplace feature is supported by approved business requirements and Accepted ADRs before implementation, and to report scope and compliance honestly.

This skill complements, but does not replace:

- `clean-architecture-development`, which covers actual repository structure and Clean Architecture boundaries.
- `ef-core-sql-server`, which covers persistence implementation choices and database work.

This skill owns requirement traceability, ADR authority, scope control, acceptance criteria, unresolved decisions, approval boundaries, and compliance reporting.

## 1. Inspect before deciding

Before implementation or a material recommendation:

1. Inspect the actual repository state.
   - Do not assume `src/`, `tests/`, solution, project, or test files exist.
   - Confirm whether a relevant implementation already exists.
2. Read applicable sections of:
   - `.github/copilot-instructions.md`
   - `docs/01-business-requirements.md`
   - `docs/02-system-architecture.md`
   - relevant Accepted ADRs under `docs/Decisions/`
3. Determine whether later approved documents clarify or supersede earlier text.
4. Search for the feature and related concepts, not only exact phrase matches.
5. Record exact requirement IDs and ADR sections that apply.

Do not treat a documented target architecture or a proposed/recommendatory document as evidence that approved business behavior exists.

## 2. Authority and precedence

Authority for approved business behavior is:

1. Business requirements.
2. Accepted ADRs.

The system architecture document guides technical structure and supporting interpretation. It must not independently override approved business decisions.

When documents conflict:

- Do not silently choose an interpretation.
- Identify the exact conflicting statements and affected business behavior.
- Ask the user for a decision when the conflict affects business behavior.
- If the conflict does not affect business behavior, report it and avoid extending scope beyond approved documents.

If business requirements and an Accepted ADR conflict, report both and request a decision rather than assuming the newer or more detailed document wins.

## 3. Classify recorded information

Classify each relevant statement before using it:

- **Approved requirement:** accepted business behavior in `docs/01-business-requirements.md`.
- **Accepted ADR decision:** approved behavior in an Accepted ADR.
- **Architecture guidance:** intended technical structure; not authority to change business behavior.
- **Recommendation or proposal:** not approved unless the repository records otherwise.
- **Explicit unresolved question:** known decision point that remains open.
- **Omission:** no recorded rule was found.
- **Ambiguity:** recorded text is unclear or can reasonably have multiple meanings.
- **Existing code behavior:** evidence of implementation, not necessarily approved policy.

Do not elevate architecture guidance, recommendations, Proposed ADR text, omissions, or unresolved questions into approved decisions.

## 4. Preserve unresolved decisions

Explicit unresolved decisions remain unresolved.

ADR-002 currently includes unresolved order lifecycle, cancellation, payment, and delivery-exception matters. Preserve these boundaries and do not invent:

- canonical StoreOrder statuses or transitions;
- cancellation approval/rejection outcomes;
- cancellation completion workflow;
- whole-Order cancellation fan-out;
- accepted-status/payment eligibility workflow;
- payment provider or payment workflow;
- delivery-exception states, evidence, or resolution workflow;
- administrator roles or operational permissions not approved.

ADR-003 inventory decisions are approved business behavior, but technical choices not expressly approved remain implementation choices. Do not present database types, rounding policies, concurrency mechanisms, persistence representations, or other technical choices as business decisions.

When unresolved matters block implementation:

- State the blocker.
- Identify the affected approved behavior.
- List the decision needed.
- Do not silently use a reasonable default.

## 5. Build feature traceability

For each feature or change:

1. Identify applicable requirement IDs and ADR sections.
2. Identify each approved behavior that applies.
3. Identify explicit exclusions or unresolved dependencies.
4. Identify architecture sections that guide technical placement.
5. Identify existing implementation or tests, if any, and report whether they exist.
6. Separate:
   - implemented;
   - missing;
   - blocked;
   - inferred;
   - not verified.

The final report should distinguish:

- requirements coverage;
- ADR coverage;
- deviations;
- unresolved items;
- verification evidence.

## 6. Translate approved behavior into scope

Create a concise scope statement:

- **In scope:** approved behavior supported by identified requirements/ADRs.
- **Out of scope:** deferred, prohibited, or unapproved behavior.
- **Blocked:** approved behavior whose unresolved dependency prevents implementation.
- **Technical choices:** implementation decisions delegated to the applicable technical skill unless they also change business behavior.

Do not expand scope because architecture documentation, a recommendation, or an implementation pattern suggests additional behavior.

## 7. Derive testable acceptance criteria

Where approved behavior is sufficient:

- Convert requirements and ADR decisions into observable outcomes.
- Include normal behavior and relevant failure/invariant cases.
- Cover authorization and ownership boundaries when applicable.
- Include store isolation and cross-store behavior where applicable.
- Distinguish an acceptance criterion from an implementation detail.
- Reference the supporting requirement ID or ADR section.

Do not create acceptance criteria that silently resolve:

- canonical statuses or transitions;
- cancellation outcomes/workflows;
- payment or accepted-status workflows;
- delivery-exception workflows;
- unresolved administrator roles or permissions.

If no implementation or test exists, report that criterion is documented but not implemented or verified.

## 8. Identify conflicts, omissions, ambiguities, and dependencies

Before implementation, review for:

- conflicts between approved requirements and Accepted ADRs;
- conflicts between architecture guidance and approved business behavior;
- missing rules needed to implement approved behavior;
- ambiguous wording;
- dependencies on unresolved decisions;
- duplicate or inconsistent requirements;
- scope overlap with other features or ADRs;
- implementation claims not supported by actual repository code.

If approved documents conflict and the conflict affects business behavior, stop and ask the user for a decision.

For omissions or ambiguities that do not create an immediate unresolved business dependency, report them explicitly and avoid inventing a rule.

## 9. Approval boundaries

Ask the user for approval before:

- changing approved business requirements;
- changing an Accepted ADR;
- resolving a material unresolved business question;
- selecting behavior that depends on unresolved business policy;
- expanding scope in a way that creates or changes business behavior.

Do not unnecessarily ask for approval for ordinary implementation details already covered by approved requirements and architecture.

Technical implementation choices belong to the applicable technical skill unless they create or alter business policy.

Architectural changes belong to the Clean Architecture process unless they create or alter business policy.

## 10. Deviation and compliance reporting

Report:

- applicable requirements and ADR sections;
- approved scope;
- implemented behavior found in the actual repository;
- deviations from approved behavior;
- unresolved or omitted items;
- conflicts requiring a decision;
- verification evidence actually available;
- missing projects/tests/tooling.

Use explicit statuses:

- `Covered`
- `Deviated`
- `Missing`
- `Blocked`
- `Unresolved`
- `Not verified`

Never claim a requirement is implemented or verified without repository evidence.

Do not fabricate build, test, Git, or verification results.

## 11. Handoff

For Clean Architecture and EF Core/SQL Server concerns, refer to:

- `clean-architecture-development`
- `ef-core-sql-server`

This skill should not repeat their general architecture or persistence instructions; it should supply the approved business scope and decision status needed for those skills to operate.

Stop and report unresolved business blockers rather than proceeding through them by assumption.
