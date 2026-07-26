# Focused Stop-Check — Roster Conflict-Component Commit

- Packet: `.geki/review/spec/product-brief.md-roster-component-commit.json`
- Verification: passed
- Scope: component construction, atomicity, prior revisions, idempotent retry, stale changes, audit, and notifications

## RCC-01 — Conflict-component membership is not bound to the approved change set

- Severity: High
- Requirement: The administrator must approve the exact component graph and constraint edges that determine which groups commit or fail together.
- Evidence: The brief says cross-group uniqueness and authority conflicts form components, but the immutable preview binding lists source/output hashes, base roster revision, and proposed operations—not component IDs, membership, edge reasons, or a graph hash.
- Risk: Validation and confirmation can construct different components from the same operations, causing groups to commit or be rejected together in a way the administrator did not review.
- Confidence: High
- Suggested correction: Build a deterministic graph from a versioned constraint set and the locked base revision. Bind sorted component membership, every edge and reason, component operation hashes, and a graph hash to the preview. Show these boundaries before approval; confirmation must reject rather than apply if revalidation produces a different graph.
- Needs user decision: No — component membership is part of the approved authority change.

## RCC-02 — Existing out-of-batch groups are not distinguished from submitted component members

- Severity: High
- Requirement: Current authoritative groups that create a conflict but have no submitted operation must act as read-only constraint anchors, not as committable component members.
- Evidence: Components are described as connected groups that are rejected or committed atomically. The rules do not say how an incoming group is handled when its email, student ID, leader account, or external key conflicts with an existing group absent from the file.
- Risk: A component implementation can imply that the existing group is rolled back or modified without approval, or allow the incoming group to commit by treating the incumbent as outside the graph.
- Confidence: High
- Suggested correction: Model submitted operation nodes separately from read-only current-state anchors. A conflict with an anchor blocks the submitted component unless the approved change set contains an explicit compatible release/transfer operation for that incumbent group. Never change or supersede an out-of-batch group revision.
- Needs user decision: No — unsubmitted authoritative state cannot be mutated implicitly.

## RCC-03 — Stale-state handling is ambiguous under partial component success

- Severity: High
- Requirement: Confirmation must define whether staleness invalidates one component or the entire approved graph, and it must never commit against a changed dependency.
- Evidence: Confirmation “rejects a stale preview,” while the final result can mark individual groups/components `stale` and valid independent components otherwise commit separately. No rule specifies the scope of roster revisions or locks used to decide independence.
- Risk: One component can commit after a concurrent update changes a shared uniqueness constraint or connects it to another component, even though the administrator approved the old graph.
- Confidence: High
- Suggested correction: Use component-scoped compare-and-swap only when all constraint dependencies and read-only anchors have independent revision tokens bound to that component. If any concurrent change can alter graph membership across components, mark the whole change set stale and require a new preview. Never recompute and apply a different graph during confirmation.
- Needs user decision: Yes — select whole-change-set staleness or prove component-scoped dependency versioning; the latter is more complex.

## RCC-04 — Batch-level idempotency is insufficient for retry after partial success

- Severity: High
- Requirement: Every component must have a stable execution identity and terminal ledger outcome independent of the batch retry.
- Evidence: The preview has one idempotency key and base roster revision, while components may commit independently and retrying the same immutable change set must not apply an already committed component twice. The first successful components necessarily advance authoritative state before failed components are retried.
- Risk: A retry can be rejected as stale because of its own earlier commits, reapply a component under a new graph, or duplicate transfers and revision/audit events.
- Confidence: High
- Suggested correction: Derive and persist an idempotency key per approved component from the change-set ID, graph hash, and component operation hash. Record terminal component outcome and committed revision atomically. On retry, skip committed components by ledger identity; revalidate only unresolved components, and require a new preview if their dependencies or graph changed.
- Needs user decision: No — this is required by the chosen partial-success policy.

## RCC-05 — Roster authority, audit, and notification-outbox writes are not one transaction

- Severity: High
- Requirement: A committed component must atomically persist its roster revision, authority grants/revocations, component outcome, audit event, and durable notification intent.
- Evidence: The workflow says the import applies and then stores an audit record. Notifications are emitted through a durable post-commit mechanism, but the brief does not state that a notification outbox entry and commit audit are written in the component transaction or deduplicated during retry.
- Risk: A component can become authoritative without its required audit record or notification intent, or retries can send duplicate transfer/deactivation messages even though the roster update is idempotent.
- Confidence: High
- Suggested correction: In the component transaction, write the new authoritative revision, grant changes, component execution ledger, append-only commit audit, and notification outbox records. Deliver notifications after commit with at-least-once processing and a stable deduplication key such as component ID + roster revision + event type + recipient. Record failed attempts separately without presenting them as committed revisions.
- Needs user decision: No — exact delivery channel remains policy, but transactional intent and deduplication are consistency invariants.
