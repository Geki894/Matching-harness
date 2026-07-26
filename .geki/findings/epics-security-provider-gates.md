# Epic/Story master review — security, provider gates, quota, cleanup readiness

- **Artifact:** `_bmad-output/epics/index.md`
- **Artifact SHA-256:** `e967ea348a9ec55c196d82a7ad15b0ea4e24ada8de7ae8b57bf14e54ee8a0057`
- **Packet:** `.geki/review/spec/index.md-security-provider-gates.json`
- **Packet hash:** `ee94f3bf497b2b2fba9d5db15d9d3b0502a055fd8a924d17c84539c623c77b36`
- **Lens:** `security-provider-gates`

## ESG-01 — Required-gate Stories are blocked by the gate evidence they must create

- **Severity:** High
- **Requirement:** A gate-producing Story must be ready to run with approved prerequisites before its live evidence exists; only downstream gate-consuming Stories should be blocked on a PASS outcome.
- **Evidence:** S03.2 and S03.4 are themselves the executable Stories for `GATE-MAIL-01` and `GATE-CAL-01`, and each declares that gate as “Required.” Section 9 then states without exception that a provider Story is not ready while required integration-gate evidence is missing. S03.5 depends on S03.4, and S07.4 depends on both gate Stories.
- **Risk:** Readiness can reject S03.2/S03.4 because their gate evidence does not yet exist, making it impossible to run the Stories that produce that evidence. A failed central-Calendar spike also has no explicit gate state that permits the documented conditional fallback or room-only course path.
- **Recommendation:** Define two distinct contracts: `gate-producer` Stories may become ready from prerequisite/test-account/egress controls and finish with a typed `pass|failed-degraded|blocked` result; `gate-consumer` Stories declare which result they require. Add an explicit outcome matrix for central Calendar PASS, delegated-fallback eligibility, room-only capability, mail PASS, and degraded prepared-session demo. Make Section 9 apply only to consumers.
- **User decision required:** No.
- **Confidence:** High

## ESG-02 — Ordinary OTP and the mail-gate Story form an implementation/evidence cycle

- **Severity:** High
- **Requirement:** The Auth Hook/reservation implementation and its exact-account live certification must have a one-way dependency with a testable boundary.
- **Evidence:** S01.3 delivers ordinary OTP “qua server/Auth Hook reservation” and requires a `GATE-MAIL-01 subset`. S03.2 is the Story whose goal is the unified Auth email hook and full `GATE-MAIL-01`, but it depends on S01.3. The plan does not say whether S01.3 implements the hook against a fake adapter, whether S03.2 only certifies an already implemented hook, or how S01.3 can pass its provider subset before S03.2 runs.
- **Risk:** Teams may duplicate the hook, defer the direct-Auth bypass defense until E03 while shipping an insecure S01.3, or block both Stories waiting for the other’s evidence. The milestone after E01 could claim “login/context thật” without a coherent provider/security gate.
- **Recommendation:** Choose one decomposition. Prefer S01.3 implementing the server route, reservation consumption, signed Hook, and direct-bypass negative tests against a fake/local mail adapter; rename S03.2 as exact-account live certification plus quota/bounce integration. S01.3 should depend only on fake security evidence, while downstream live-email Stories require S03.2 PASS.
- **User decision required:** No.
- **Confidence:** High

## ESG-03 — The daily quota ledger is a goal but not an acceptance-testable Story contract

- **Severity:** High
- **Requirement:** Before any live Auth or lifecycle dispatch, one Story must own and test the atomic hourly/daily admission ledger, category reserves, conservative ambiguous-send accounting, and threshold behavior.
- **Evidence:** S01.5 is named “rate/quota ledger,” but its acceptance outline only specifies rate buckets and IP retention. S03.2 says “hourly/daily admission,” yet its acceptance lists the 20-login/30-Auth hourly bound without the daily 80 Auth, 120 lifecycle, 10 alert, and 210/300 hard-admission partition. S03.3 assumes quota reserve protects Auth, while S07.4 does not prove the complete budget until the final rehearsal.
- **Risk:** S03.3 can begin using a ledger whose daily categories, atomic reservation/refund rules, ambiguous-send accounting, or 70/85/95 thresholds were never owned by an earlier acceptance gate. The first end-to-end proof may occur only after provider-dependent features are complete.
- **Recommendation:** Assign the shared quota schema/transaction to S01.5 or S03.2 and list exact acceptance cases: hourly rolling window, daily category caps and reserve priority, reservation before Auth Hook/outbox send, ambiguous sends charged, provider-stat reconciliation, day-boundary/time-zone behavior, concurrent admission, and 70/85/95 suppression. Make S03.3 depend on that completed contract and leave S07.4 as capacity rehearsal, not first correctness proof.
- **User decision required:** No.
- **Confidence:** High

## ESG-04 — Email/Calendar Stories violate their own cross-Epic readiness rule

- **Severity:** High
- **Requirement:** Every Story that emits email/Calendar side effects must enumerate recipient data class, quota accounting, ambiguous result, and cleanup, or explicitly inherit a named tested contract that covers them.
- **Evidence:** Section 9 declares all four obligations mandatory. S03.3 covers quota and ambiguous mail but not provider/log cleanup. S03.6 sends Calendar/email logistics but does not list quota accounting, ambiguous-result handling, or cleanup of superseded/fenced resources. S04.3 requires an “active member mail snapshot” and email-delivery gate, but depends only on S04.2/S01.3 rather than S03.3/S03.6 and lists none of the four cross-Epic obligations.
- **Risk:** These Stories cannot honestly pass the master’s own readiness rule. Implementations may send roster mail outside the unified ledger, fail to reconcile partial per-recipient outcomes, or leave stale Calendar/provider artifacts and delivery data without an owning cleanup test.
- **Recommendation:** Add explicit shared-contract references plus negative/cleanup acceptance to each affected Story. Make S04.3 depend on the transactional-mail capability (and on roster containment where Calendar logistics are involved). Define retention/cleanup owners for provider receipts, delivery events, superseded messages, old events/Meet resources, and wrong-recipient incidents.
- **User decision required:** No.
- **Confidence:** High

## ESG-05 — Sanction cascade can run before external recipient containment exists

- **Severity:** High
- **Requirement:** Disabling a group/profile must revoke application authority and contain every already projected Calendar/email access path in the same causal workflow.
- **Evidence:** S06.2 owns soft-disable, future-work cancel/cleanup, sanctioned-session allowlist, and epoch revocation. It depends on S03.5, which owns resource provisioning/recovery, but not S03.6, which owns attendee removal, conference fencing/recreation, per-recipient delivery, and wrong-recipient containment. S03.5 itself does not depend on S03.3 transactional email.
- **Risk:** S06.2 may be declared ready and implemented with database/session revocation while a sanctioned participant retains Calendar/Meet logistics or cancellation delivery is neither queued nor reconciled. This breaks the security meaning of the sanction cascade.
- **Recommendation:** Add S03.6 as a hard dependency for the external-containment portion of S06.2, or split sanction into an early domain-authority Story and a later provider-containment Story that cannot mark the sanction workflow operationally complete until projections are fenced/cleaned. Include provider-failure and residual-access incident cases.
- **User decision required:** No.
- **Confidence:** High

## ESG-06 — Cleanup implementation and rehearsal are deferred into the final deployment Story

- **Severity:** High
- **Requirement:** Retention/cleanup must be implemented and observable before the full rehearsal and final deployment gate, with a dedicated owner for due selection, CAS/hold behavior, provider cleanup, retries, and evidence.
- **Evidence:** S05.4 supplies a retention anchor/version/cleanup hold for one feedback lifecycle, and several provider Stories mention individual cleanup actions. S07.1 promises cleanup-failure observability before any Story owns the general cleanup worker. S07.4 runs the full BOM rehearsal without a dependency on an implemented cleanup pipeline. The first explicit “cleanup resources ≤24h, fixture 7d, retention jobs” acceptance appears in S07.5, which also performs deployment, bootstrap, smoke, handoff, and final review.
- **Risk:** The system can reach full rehearsal with no proven general cleanup engine, while observability monitors a path that does not yet exist. S07.5 becomes both implementation and final evidence for destructive/privacy-sensitive cleanup, leaving no earlier iteration for CAS races, legal holds, provider failures, idempotent retries, or restore validation.
- **Recommendation:** Create a dedicated cleanup/retention Story before S07.1/S07.4, or assign explicit cleanup slices to the domain/provider Stories and add one integration Story that composes them. Require fake-clock due selection, hold/reopen race, idempotent retry, provider partial failure, tombstone/audit, dry-run preview, and rehearsal cleanup evidence. Make S07.1 observe it, S07.4 exercise it, and S07.5 only verify deployment/handoff.
- **User decision required:** No.
- **Confidence:** High

## ESG-07 — Two E07 dependencies are not machine-addressable readiness edges

- **Severity:** Medium
- **Requirement:** Every Story must list exact predecessor Story IDs or an explicit artifact/gate predicate that readiness can evaluate deterministically.
- **Evidence:** S07.2 declares `E02–E06 relevant states`; S07.3 declares `E01–E06 UI complete`. Neither identifies which of the 29 earlier Stories is required, what “relevant” or “complete” means, or which approved evidence satisfies the edge. Other Stories use exact IDs.
- **Risk:** Readiness can either over-block all E02–E06 work or under-block security/fixture closure before a required exceptional state/UI exists. Parallel agents cannot safely determine ownership or completion from these free-text predicates.
- **Recommendation:** Replace both aliases with exact Story-ID lists and, where only selected acceptance evidence is needed, name the stable gate/artifact predicate. Keep optional demo fixtures separate from required security journeys so the graph remains acyclic and machine-checkable.
- **User decision required:** No.
- **Confidence:** High
