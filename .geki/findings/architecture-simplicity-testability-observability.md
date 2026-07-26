# Architecture review — simplicity, testability, observability, YAGNI

- Packet: `.geki/review/spec/architecture.md-simplicity-testability-observability.json`
- Artifact: `_bmad-output/architecture.md`
- Lens: `simplicity-testability-observability`
- Packet verified before and after review: valid
- Review basis: artifact content referenced by the packet only

## AR-STO-01 — The test clock is asserted but not defined across database and application time

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Exact-boundary and race tests need one authoritative, injectable clock contract that is shared by route handlers and SQL/RPC code without creating a production override.
- **Evidence:** Section 7 requires server-time behavior at `now >= deadline`; Section 8.2 requires lazy transitions in reads/commands; Section 13 says tests use a controllable clock while production uses database/server time. The artifact does not define whether RPCs call `clock_timestamp()/now()`, receive a time argument, or read an isolated test-clock table, nor how the application and database stay synchronized.
- **Risk:** Vitest can fake Node time while PostgreSQL remains real, making invitation, feedback, appeal, waitlist, lease, and cancellation boundary tests flaky or impossible. A loosely implemented override could also become a production backdoor.
- **Recommendation:** Define a `Clock` port for application code and one database time source. For tests, use a database session-scoped/test-schema clock selected only in local isolated configuration, or pass `observed_now` only to explicitly test-only RPC wrappers that production roles cannot execute. Add tests proving production RPCs ignore client-supplied time and that app/DB boundary cases share the same instant.

## AR-STO-02 — One minute worker multiplexes unrelated jobs without batch, fairness, or failure-isolation contracts

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Deadline transitions, outbox delivery, lease recovery, Calendar reconciliation, reminders, and cleanup must each have bounded work and independent progress.
- **Evidence:** Section 8.2 assigns all six categories to “một job định kỳ” invoked every minute. Section 8.1 defines row claiming but no per-category batch size, time budget, ordering, continuation cursor, concurrency limit, or isolation when one provider/task type fails.
- **Risk:** A Calendar outage or cleanup backlog can consume the invocation and starve deadline transitions or email delivery. Repeated retries can exceed Edge execution limits, and the operator cannot distinguish “not due” from “never reached.”
- **Recommendation:** Keep one deployed worker if desired, but define a dispatcher with separate task kinds, fixed per-kind batch/time budgets, fair ordering, independent cursors/leases, and invocation-level continuation. A failure in one kind must not roll back or skip other kinds. Add backlog/fairness tests with one poisoned category.

## AR-STO-03 — Terminal outbox failure has no operator replay or poison-message lifecycle

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Every bounded terminal side-effect failure needs a safe, observable resolution path.
- **Evidence:** Section 8.1 ends retries in a “bounded terminal state.” Section 12 lists dashboards/runbooks, but the architecture does not define terminal reason taxonomy, dead-letter visibility, acknowledge/suppress/replay actions, replay idempotency, credential-recovery handling, or retention.
- **Risk:** A failed meeting email or Calendar operation can remain permanently stranded or be retried manually in an unsafe, duplicate-producing way. Operators cannot prove whether remediation completed.
- **Recommendation:** Define terminal states and safe codes; expose a dead-letter queue view; permit `replay`, `supersede`, or `acknowledge` only through audited commands. Replay must create a new generation/attempt against the same stable idempotency identity after capability health passes. Add poison-message, credential-restored, duplicate-replay, and retention tests.

## AR-STO-04 — Observability names dashboard topics but not measurable signals, thresholds, or alert delivery

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Operations need testable definitions of what is measured, when it is unhealthy, where the signal is stored, and who is notified within the zero-cost design.
- **Evidence:** Section 12 lists outbox, provider health, quota, OAuth expiry, drift, bounce, cleanup backlog, and pause risk. Only email quota has thresholds in Section 8.4. There are no formulas or thresholds for backlog age, stuck lease, scheduler lateness, provisioning latency, Calendar drift, cleanup lateness, auth/recovery failures, or runbook alert routing.
- **Risk:** The dashboard can exist while silently showing stale or non-actionable data. A demo-critical condition may be discovered only during the presentation.
- **Recommendation:** Add a signal catalog with source query/event, unit, aggregation window, freshness, warning/critical threshold, fixture exclusion, owner, and runbook. Implement zero-cost alerts as an Admin in-app incident plus allowlisted critical email where possible; health checks must fail closed when telemetry itself is stale. Add synthetic fixtures that trip and clear every alert.

## AR-STO-05 — Correlation is not explicitly propagated through the outbox/provider/reconciliation chain

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** One support code must trace a user command through transaction, outbox generation, provider attempts, webhook/reconciliation, compensation, and final domain transition.
- **Evidence:** Section 12 assigns `correlation_id` to requests/jobs and `idempotency_id` to mutations, while Sections 8.1–8.4 introduce generations, attempts, webhooks, and reconciliation. The data-model lists do not state that those records carry the originating correlation/causation chain, and no child-correlation rule is defined for retries or replacement meetings.
- **Risk:** An operator can find the initial HTTP request but not the later provider failure, or combine unrelated retries under one ambiguous identifier. This weakens support, audit, and automated end-to-end assertions.
- **Recommendation:** Define a common operation envelope: `correlation_id`, `causation_id`, `operation_id`, `idempotency_id`, `generation`, `attempt`, and safe subject/resource IDs. Persist and propagate it across outbox, delivery/provisioning attempts, provider incidents, webhooks, reconciliation, compensation, and replacement chains. Add an end-to-end trace completeness test.

## AR-STO-06 — Supabase Edge runtime and worker test environment are not pinned

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The second runtime in the modular monolith must have a reproducible version, dependency boundary, and execution-level tests.
- **Evidence:** Section 3 pins Node only when scaffolding; Section 4 places a separate `supabase/functions/worker`; `packages/contracts` is shared across two runtimes. Section 13 mentions fake adapters and local Supabase, but not the Edge/Deno runtime version, import mechanism, bundling constraints, or local invocation tests.
- **Risk:** Code that passes Node/Vitest can fail in the Edge runtime due to Node APIs, package resolution, crypto behavior, or bundling. The “one TypeScript codebase” can become two subtly incompatible platforms.
- **Recommendation:** Pin Supabase CLI and Edge runtime/toolchain, prohibit unsupported Node-only imports in shared contracts, and add a worker entrypoint test executed by the local Edge runtime. Keep worker code thin: claim task, call adapter, commit versioned result. Add CI checks for bundle/import compatibility and a local cron-to-worker smoke.

## AR-STO-07 — Full-scope physical schema has no implementation slice or table-creation stop rule

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Course delivery must preserve the approved product scope without requiring every listed table and subsystem before the first demonstrable vertical flow.
- **Evidence:** Sections 5.1–5.6 list roughly seventy tables/records across identity, imports, profiles, matching, meetings, enforcement, notifications, audit, and fixtures. Section 1 cites a two-day course pace, but Sections 14 and 17 provide provider gates rather than a physical schema/vertical-slice sequence.
- **Risk:** Implementation may spend the checkpoint building unused persistence scaffolding and generic infrastructure, increasing migration surface and reducing the chance of a real end-to-end meeting flow.
- **Recommendation:** Add a physical implementation map by vertical slice: (1) identity/context + one group/professional seed, (2) request/invitation, (3) room or Calendar resource confirmation, (4) feedback, then exception/admin slices. Create a table only when a ready Story owns its invariant; permit a simpler initial append-only record where later split is forward-migratable. This stages implementation without cutting the documented full scope.

## AR-STO-08 — Provider adapter testing lacks a common executable contract and deterministic fault model

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Fake and live adapters must prove the same command/result semantics, including ambiguous provider outcomes.
- **Evidence:** Section 13 says fake adapters are default and live smoke is allowlisted. Sections 8.3 and 8.4 require stable IDs, async conference polling, update/cancel, webhook deduplication, quota behavior, and retries, but no shared adapter contract suite or fault scenarios are defined.
- **Risk:** A fake can return immediate success while Google returns pending/unknown, or Brevo can accept a message that later bounces. Domain logic may pass tests but fail on the first live integration.
- **Recommendation:** Define executable adapter contracts for `accepted/pending/succeeded/failed/unknown`, idempotent create/update/cancel, timeout-after-provider-commit, duplicate webhook, credential revocation, quota rejection, and reconciliation. Run the same suite against fake adapters and an allowlisted live smoke subset; require fakes to support deterministic fault injection.
