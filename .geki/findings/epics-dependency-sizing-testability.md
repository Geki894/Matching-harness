# Epic/Story master review — dependency, sizing, testability, parallel safety

- Packet: `.geki/review/spec/index.md-dependency-sizing-testability.json`
- Artifact: `_bmad-output/epics/index.md`
- Lens: `dependency-sizing-testability`
- Packet verified before and after review: valid
- Review basis: artifact content referenced by the packet only

## EP-DS-01 — Ordinary/Admin email authentication has a hidden circular dependency

- **Severity:** Critical
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** A Story must be implementable and testable using only completed dependencies or an explicitly scoped fake capability.
- **Evidence:** S01.3 promises ordinary OTP “qua server/Auth Hook reservation” and requires a GATE-MAIL-01 subset, while S03.2 is the Story that builds the “unified Auth email hook” and depends on S01.3. S01.4 also includes forgot-password mailbox proof but depends only on S01.2. The plan does not distinguish local fake OTP proof from live Brevo/Auth Hook delivery.
- **Risk:** S01.3 cannot satisfy its stated Auth Hook acceptance before S03.2, but S03.2 cannot start before S01.3. S01.4 can be marked done without its required mailbox path being executable.
- **Recommendation:** Split the contract explicitly:
  1. E01 implements provider-neutral auth flow and a local fake/Mailpit adapter, reservation interface, non-enumerating UX, and all authorization/session behavior.
  2. S03.2 replaces the fake with Supabase Send Email Hook + Brevo and owns GATE-MAIL-01.
  3. Add a later live-mail dependency/gate to the course deployment and any Story whose acceptance requires actual recipient delivery.

## EP-DS-02 — Central Calendar gate failure blocks the delegated fallback that is supposed to handle that failure

- **Severity:** Critical
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** A failed integration spike must produce a valid dependency outcome for the fallback path rather than leave all downstream Stories blocked.
- **Evidence:** S03.4 requires GATE-CAL-01 and is phrased as delivering the central organizer adapter. S03.5, which contains the “central then conditional delegated adapter capability,” depends on S03.4. If the exact school account fails the central gate, S03.4 cannot complete and S03.5 cannot implement the delegated fallback.
- **Risk:** The planned failure path is unreachable in the dependency graph, even though provider failure is an expected architecture outcome.
- **Recommendation:** Split S03.4 into a gate/spike Story with two terminal evidence outcomes: `central-supported` or `central-unsupported-with-reason`. Then make separate adapter Stories conditional on that result: central adapter when supported, delegated OAuth adapter when unsupported. S03.5 should depend on one approved resource-capability branch plus the room baseline, not on central success specifically.

## EP-DS-03 — Professional bulk preapproval imports bypass the import foundation

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Stories that import external tabular data must depend on the versioned parser/preview/commit contracts rather than implement a second ingestion path.
- **Evidence:** S04.4 includes “bulk preapproval import + mailbox claim” but depends only on S01.3 and S02.1. S04.1 owns CSV/XLSX parsing and preview; S04.2 owns atomic component import/idempotency.
- **Risk:** Professional import can duplicate parsing, validation, preview, security, and audit behavior or become parallel-unsafe against roster import migrations.
- **Recommendation:** Either add S04.1/S04.2 as dependencies to the bulk-preapproval portion, or split S04.4 into profile self-registration/review and a later professional-import Story that reuses the common import engine.

## EP-DS-04 — Leader roster/transfer Story requires real email delivery without depending on the delivery Stories

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Any acceptance gate that asserts real email delivery must depend on the provider-neutral notification ledger and the live mail capability Story.
- **Evidence:** S04.3 requires claimant email/link, active-member mail snapshot, and an “email delivery” gate, but its dependencies are S04.2 and S01.3. Transactional lifecycle email is delivered by S03.3, which is not a dependency.
- **Risk:** S04.3 can be implemented with ad-hoc mail calls, marked complete using a fake without saying so, or blocked unexpectedly when Brevo is unavailable.
- **Recommendation:** Split S04.3 acceptance into domain/in-app behavior versus live delivery. Depend the former on the notification/outbox contract; add S03.3 for real claimant/member delivery, or make live-email evidence an explicit later integration acceptance that cannot block domain concurrency tests.

## EP-DS-05 — Epic-level graph serializes work that Story dependencies explicitly allow in parallel

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The displayed dependency graph must reflect actual readiness edges or clearly state that it is only a milestone graph.
- **Evidence:** The graph says E02 → E03 and E02 → E04, yet S03.1 depends only on S01.5, S03.2 on S03.1/S01.3, and S04.1 only on S01.5. It also says E04 → E05, while S05.1 depends only on S02.6. The cross-Epic rules then say provider spikes may be interleaved after foundation.
- **Risk:** A readiness tool or team can unnecessarily wait for whole Epics, losing parallelism; alternatively, teams may ignore the graph and create inconsistent execution plans.
- **Recommendation:** Replace the Epic DAG with two views: a milestone/value-flow map and an authoritative Story dependency DAG. Mark S03.1/S03.2, S04.1, and S05.1 as parallel lanes after their actual foundations. Readiness must consume Story edges only.

## EP-DS-06 — Shared migrations and cross-cutting contracts have no parallel ownership protocol

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Parallel Stories need explicit ownership for migrations, shared Zod/OpenAPI contracts, audit/idempotency primitives, and provider envelopes.
- **Evidence:** S01.5, S02.5/S02.6, S03.1/S03.3, S04.1/S04.2, S05.3, and S06.2 all touch shared operational tables or contracts. Section 9 says a Story only creates schema it uses, but does not define migration numbering/serialization, shared-file ownership, compatibility windows, or merge order.
- **Risk:** Parallel agents can create conflicting migrations, modify the same shared envelope incompatibly, or merge a consumer before its schema/contract provider.
- **Recommendation:** Add a parallel-safety table per Story: owned module paths, owned schema objects, shared contracts consumed/changed, migration predecessor, compatibility rule, and forbidden overlap. Serialize foundation-contract migrations; require additive contract changes and consumer/provider merge order before destructive cleanup.

## EP-DS-07 — Several Stories are multi-subsystem Epics in Story form

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** A Story should have one independently demonstrable outcome, a bounded schema/API surface, and a failure boundary small enough for one autonomous implementation run.
- **Evidence:** Examples:
  - S01.5 combines audit roles, idempotency execution leases, DB rate limiting, quota ledger, deterministic seeds, fixture disclosure, and egress control.
  - S03.5 combines central/delegated capability, provisioning, retries, causal ordering, compensation, recovery, replacement, and mode changes.
  - S03.6 combines email/Calendar recipient delivery, drift reconciliation, delivery errors, attendee revocation, fencing, and conference recreation.
  - S07.3 closes security, accessibility, visual, performance, long-copy, and all exception states across E01–E06.
- **Risk:** Acceptance can partially pass while the Story is still marked incomplete; reviews become unfocused; repair attempts touch too many modules; autonomous runs become too large to reason about safely.
- **Recommendation:** Split these into thin Story contracts. For example, S01.5 into audit/operation envelope, idempotency, rate/quota, and fixture seed; S03.5 into online provisioning, mode/resource swap, and recovery/replacement; S03.6 into recipient ledger, drift reconciliation, and wrong-recipient containment; S07.3 into security, accessibility/visual, and performance closure gates.

## EP-DS-08 — E07 uses non-executable wildcard dependencies

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Every Story dependency must resolve to stable Story IDs and a checkable completion condition.
- **Evidence:** S07.2 declares “Dependencies: E02–E06 relevant states”; S07.3 declares “Dependencies: E01–E06 UI complete.” Neither identifies which Stories/states are required. S07.5 then depends on S07.3/S07.4, inheriting those ambiguous prerequisites.
- **Risk:** Readiness cannot determine when these Stories are safe. They either start too early with missing fixture states/screens or wait for unrelated work, and parallel teams cannot know which upstream changes can break them.
- **Recommendation:** Replace wildcard Epic references with a fixture/state matrix and explicit Story IDs. Split S07.2 by exceptional-state cohort if needed. For S07.3, define per-journey closure batches with exact upstream screens/contracts, then make S07.5 depend on the completed required batches.
