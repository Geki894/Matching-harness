# Architecture — Data Integrity, Concurrency, and Migration Review

- Artifact: `_bmad-output/architecture.md`
- Artifact SHA-256: `f618313ce5d1c5da397795d3bd7bac094c4f7e831b50f6ca9a2b04046f7503e3`
- Packet: `.geki/review/spec/architecture.md-data-integrity-concurrency.json`
- Packet hash: `0fb8829893570622908c80db075093c6bd708ed79a0b68132f3a6fc3cd680b54`
- Lens: data integrity, concurrency, migration, rollback/forward-fix, and idempotency.

## DIC-01 — Outbox generations protect database commits but not out-of-order provider mutations

- Severity: High
- Confidence: High
- Requirement: External create/update/cancel operations for one resource must execute in causal order or be rejected before they can mutate the provider.
- Evidence: Workers claim any due message with `FOR UPDATE SKIP LOCKED`, call the adapter, then commit success/failure through an expected-generation RPC (line 247). Calendar updates/cancels increment a local generation (line 269), but the artifact defines neither an aggregate ordering key, a predecessor dependency, a pre-provider-call current-generation check, nor provider revision/ETag preconditions. It nevertheless requires a cancellation-versus-provisioning-completion race test (line 239).
- Risk: A delayed generation-1 create can run after a generation-2 cancel, creating a ghost Calendar event and sending invitations for a cancelled meeting. Conversely, a stale cancel/update can overwrite or remove a newer recovered resource. Rejecting the stale result in PostgreSQL does not undo the provider side effect.
- Recommendation: Give each provider resource a monotonic operation sequence and make only the next unsuperseded operation claimable. Revalidate current meeting/resource state and generation immediately before the provider call, use provider revision/ETag preconditions where available, and persist a required orphan-compensation action when a late side effect is detected.
- Needs user decision: No; this is required to uphold the stated database-authoritative lifecycle.

## DIC-02 — Email has no defined ambiguous-success idempotency policy

- Severity: High
- Confidence: High
- Requirement: A worker crash or timeout after provider acceptance must not silently duplicate lifecycle mail or leave the domain believing dispatch never occurred.
- Evidence: Domain email uses a stable message key (line 278), while webhook handling only says to deduplicate inbound webhooks (line 280). Invitation time starts after successful dispatch (line 282). The general worker commits success only after the provider call (line 247), but no provider idempotency mechanism, receipt lookup, ambiguous-outcome state, or reconciliation rule is defined.
- Risk: If Brevo accepts a message and the worker dies before the success RPC, retry may send a duplicate. If retry is suppressed, the invitation deadline may never start even though the candidate received the invitation. These choices alter deadline and reliability attribution.
- Recommendation: Define an outbound delivery ledger with provider request/receipt ID and states including `dispatching`, `accepted`, `ambiguous`, and terminal failure. Use provider-supported idempotency/lookup if proven by the mail gate; otherwise do not blindly retry an ambiguous non-idempotent send, and provide bounded reconciliation/operator resolution tied to invitation dispatch state.
- Needs user decision: Yes; choose the acceptable course policy when the provider cannot prove idempotent send—possible duplicate versus possible missed delivery/manual resolution.

## DIC-03 — API idempotency does not specify atomic first-writer reservation or retention

- Severity: High
- Confidence: High
- Requirement: Concurrent requests with the same idempotency key must execute the mutation at most once and replay an exact durable result for the full retry horizon.
- Evidence: Mutations require an `Idempotency-Key` (line 227), and a record binds actor/context/endpoint/body hash/result (line 231). The artifact does not define a unique key shape, `in-progress` reservation, transaction boundary between reservation and domain mutation, behavior for a concurrent duplicate before a result exists, recovery of abandoned reservations, or retention/expiry.
- Risk: Two simultaneous identical requests can both observe no completed record and execute. Premature expiry can duplicate a long-running provider workflow; indefinite retention can exhaust the free database. A crashed request may permanently block or re-execute without a deterministic rule.
- Recommendation: Define a database uniqueness key, atomically reserve `in-progress`, run/resume the domain command under the same execution identity, and store the exact response or stable result reference. Specify duplicate-wait/replay behavior, abandoned-owner recovery, and retention no shorter than every related deadline/outbox/retry horizon plus client retry window.
- Needs user decision: No; these semantics are part of the claimed idempotency contract.

## DIC-04 — READ COMMITTED invariants lack a constraint/lock ownership matrix

- Severity: High
- Confidence: High
- Requirement: Every uniqueness, cardinality, and predicate invariant must identify its database constraint or serialization lock.
- Evidence: The default is `READ COMMITTED` with row lock/CAS and exceptional advisory/serializable locking (line 230). The artifact explicitly names a partial unique constraint for active Leader and an exclusion constraint for resource intervals (lines 148 and 179), but not for other concurrent invariants represented by its own model and race suite: one active invitation/request, one appeal/sanction version, one pending leader transfer, one feedback per meeting-side, fourth-session eviction/max three, or selection freeze versus update (lines 135–188 and 233–241).
- Risk: Application checks under `READ COMMITTED` can pass concurrently and commit duplicate active rows or exceed cardinality limits. Race tests may reveal the issue but do not define which layer owns prevention, making fixes inconsistent across RPCs.
- Recommendation: Add an invariant matrix listing aggregate, predicate, constraint/index, lock key/order, expected version, and conflict code. Prefer partial unique/exclusion/check/FK constraints; use an account/aggregate row or advisory lock for count/predicate invariants that cannot be expressed directly.
- Needs user decision: No; the domain already requires these invariants.

## DIC-05 — Independent import-component commits have no aggregate revision merge protocol

- Severity: High
- Confidence: High
- Requirement: Partial component success must not cause lost roster updates or make later independent components stale solely because an earlier component committed.
- Evidence: Import preview binds a base roster revision and graph hash (line 148), while each independent conflict component commits in its own transaction/idempotency scope (line 293). The artifact does not define whether components share one aggregate roster revision, how parallel commits from the same base merge, how dependencies are recomputed after each commit, or how an already committed component is recorded when the rest are retried.
- Risk: If component A advances the group revision, component B can fail its original base-version check despite being declared independent. If both branch from the same revision, last-write-wins can erase A. Retrying the job can duplicate authority notifications or produce a different partial result.
- Recommendation: Define a job/component execution ledger and deterministic commit order. Either serialize all components touching one group under a group revision lock and rebase/revalidate each remaining component, or use component-scoped revisions plus a deterministic aggregate revision fold. Persist committed component hashes/results so retry skips them exactly.
- Needs user decision: Yes; choose serialized group-level revisioning versus genuinely mergeable component-scoped revisions.

## DIC-06 — “Forward-only” migrations lack deploy compatibility and forward-fix/restore semantics

- Severity: High
- Confidence: High
- Requirement: Schema/RPC migrations must remain safe while old web and worker code may still execute, and a failed data migration must have a rehearsed recovery path.
- Evidence: The only migration rule is Supabase CLI SQL migrations with “forward-only” posture (line 59). Deployment requires migrations/pgTAP and restore-from-seed rehearsal (lines 386–394), but defines no expand/backfill/contract phases, transaction/non-transaction classification, resumable backfill ledger, application/schema compatibility window, worker drain, pre-migration backup, or forward-fix procedure.
- Risk: Deploying a renamed column/RPC can break the still-running Vercel instance or Edge worker. A partially applied backfill can leave mixed invariants, while restore-from-seed destroys mutable course evidence instead of recovering the failed database.
- Recommendation: Adopt an expand–migrate/backfill–switch–contract protocol with schema compatibility assertions for web and worker. Classify migrations as transactional or resumable, ledger backfill progress, drain/pause incompatible workers, take a verified pre-migration snapshot when data must survive, and document rollback-to-compatible-code versus forward-fix criteria.
- Needs user decision: Yes; decide whether course data is disposable at each deployment gate or must be preserved, because that controls snapshot/restore requirements.

## DIC-07 — Cleanup references PRD policy but has no retention-version data contract

- Severity: High
- Confidence: High
- Requirement: Cleanup must compare-and-set the authoritative lifecycle/retention anchor so a reopen, appeal, supersession, or replacement wins against deletion.
- Evidence: The scheduler only “tạo reminder/check cleanup” (line 257), and security says the retention/cleanup job follows PRD while tombstones keep a typed anchor (line 322). The data model lists domain and operational tables (lines 130–189) but no retention anchor/version, deletion intent, legal/open-case hold, cleanup execution ledger, or FK/tombstone strategy.
- Risk: Cleanup can erase an evidence URL while an appeal is being committed, delete content after a lifecycle reopens, or fail halfway through a referential graph. Retrying without an execution identity can double-notify or leave parent/child rows in inconsistent redaction states.
- Recommendation: Model `retention_anchor_at`, `retention_version`, hold reason/version, cleanup state, and stable execution ID. Claim due records with CAS on lifecycle plus retention version, write tombstone/redaction and cleanup outbox intents transactionally, order dependent deletions explicitly, and make reopen/supersession increment the version before cleanup can commit.
- Needs user decision: No; this implements the artifact's stated retention and database-authoritative contracts.

## Consolidated decisions

1. When email provider acceptance is ambiguous and provider-side idempotency cannot be proven, should the system risk a duplicate send or hold for operator reconciliation? Recommendation: hold an `ambiguous` dispatch for bounded reconciliation rather than blindly retrying invitation mail.
2. Should independent import components be serialized at group revision level or use mergeable component-scoped revisions? Recommendation: serialize components per affected group for the course implementation; it is simpler and safer.
3. Is course data disposable across failed migrations, or must mutable evidence/audit survive? Recommendation: preserve data after any shared rehearsal/demo begins and require a verified pre-migration snapshot plus forward-fix plan.

## Residual risk

This review is limited to the verified Architecture packet and the data-integrity/concurrency/migration lens. Security, provider feasibility, UX, accessibility, cost, and broader operational readiness require their own independent reviews.
