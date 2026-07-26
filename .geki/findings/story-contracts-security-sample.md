# Story Contract sample audit — security and provider containment

## Review binding

| Story | Packet hash | Artifact SHA-256 |
|---|---|---|
| S01.6 | `5be149281d5cca16da792c7a4047091f9f16d5e2c19b86921aea35e4cd3d1d7a` | `e0c753c3ede41d278f6d76df57568b141b44b9362480264e23fc6df91892b84c` |
| S03.2 | `9c64de82291c0ca5d008990510a86a44d65f93328151267f30a43e8c985c873d` | `3a8bc2179c1ab4362a131be5d1f5b897385884d01b6c12c5bfc8a7f6f0dc8d21` |
| S03.8 | `72d9d3f8d4ab45753602eb5c35c712f6e2095b2396eeed46043ff3edddd8e04b` | `ed4fe960393c289b16d8e7665ee42998fb3ed2695b200f1025485611d20169b1` |
| S06.5 | `578c8e053511a1cf1a038e595d5bdab4c9df065a4094a0b0c1e7e41d6cf194e7` | `5d6f2ba5b4aae3235754b976f4d191c9c22a8407cde9f3b3195b2c3b4a881765` |

- **Lens:** `contract-security`
- **Stable master SHA-256:** `108ce7be10b74ffea534fc9e7488e0311d02596dce0e628a9a644f8a67ff2e5b`
- **Overall approval result for all 47 Story Contracts:** **FAIL**
- **Reason:** all four risk-selected samples preserve the master text and hashes, but share non-executable acceptance/evidence and unsafe ownership-generation patterns. Bulk approval is not justified until the generator is corrected, contracts are regenerated, and a new risk sample passes.

## Per-Story results

| Story | Master fidelity | Contract approval | Material reason |
|---|---|---|---|
| S01.6 — trust-root lifecycle | **PASS** | **FAIL** | Goal/dependencies/criteria match the stable master, but the contract does not turn the trust-root bullets into observable transaction, conflict, evidence, and negative-test cases; broad affected surfaces also exceed its declared owned paths. |
| S03.2 — live-mail gate | **PASS** | **FAIL** | Typed outcomes match the master, but no durable gate-evidence schema/location or exact outcome computation is defined; it also claims the same broad provider/worker trees as S03.8 without an ordering edge. |
| S03.8 — wrong-recipient containment | **PASS** | **FAIL** | Branch intent matches the master, but containment proof/fence completion is not test-defined; its broad ownership collides with S03.2 and its single migration predecessor drops another schema-producing dependency. |
| S06.5 — sanction projection containment | **PASS** | **FAIL** | Domain/provider split matches the master, but the resource snapshot and branch completion contract are not executable; its migration predecessor names only S03.8 despite depending on S06.2's sanction schema, and affected surfaces do not match owned paths. |

## SC-GEN-01 — Generated acceptance criteria are master outlines, not executable Story Contracts

- **Severity:** High
- **Requirement:** An approvable Story Contract must translate each master acceptance outline into uniquely identifiable, observable cases with preconditions, actor/session/context, command or event boundary, authoritative state transition, stable result/error, concurrency/failure behavior, and required evidence.
- **Evidence:** In all four samples, the `Acceptance criteria` text is a near-verbatim numbered rendering of the master bullets. `Expected tests và required gates` contains only labels such as “trust-root concurrency,” “wrong-recipient scenario,” and “branch e2e.” No sample names the RPC/API/event contract, fixture, expected database/provider states, stable conflict/result code, evidence artifact path, or pass/fail oracle.
- **Risk:** Readiness can approve a Story while two implementers interpret its security boundary differently, and review cannot determine whether a labeled test actually proves the stated invariant. High-risk races, provider ambiguity, and authority revocation can be “covered” by a test name without an auditable assertion.
- **Recommendation:** Change the generator to expand every master bullet into numbered Given/When/Then-style cases or an equivalent structured contract. Require actor/context, input/version/idempotency, DB/provider before-and-after state, negative/conflict code, race/fault fixture, and evidence path. Reject generated contracts whose acceptance is text-identical to the master outline or whose gate is only a free-text label.
- **User decision required:** No.
- **Confidence:** High

## SC-GEN-02 — Generated ownership declarations permit parallel agents to edit the same trees

- **Severity:** High
- **Requirement:** `owned_paths` and `forbidden_overlap` must be mutually exclusive, machine-checkable, and narrow enough that Stories without a dependency edge cannot concurrently own the same private implementation.
- **Evidence:** S03.2 and S03.8 both claim all of `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, and `supabase/functions/worker/**`. Their Story DAG has no ordering edge between them. The generic forbidden-overlap sentence only says not to edit another module's private persistence, but both contracts declare these same trees as their own. S01.6 lists `apps/web/app`, `src/ui`, and all `supabase` as affected while owning only identity plus one migration pattern; S06.5 lists administration/app as affected while owning neither.
- **Risk:** Parallel runs can make conflicting edits to provider adapters, worker dispatch, routes/UI, or migrations while each believes it is within scope. Conversely, missing owned paths can cause an agent either to mutate files without authority or to leave required UI/incident work unimplemented.
- **Recommendation:** Give shared provider/worker foundations to one contract owner and expose versioned extension points; allocate later Stories exact subdirectories/files or serialize them with explicit predecessor edges. Make affected surfaces derive from owned/read-only paths, fail generation when two unordered Stories overlap, and distinguish `owned_paths`, `allowed_read_paths`, and `shared_contract_consumers`.
- **User decision required:** No.
- **Confidence:** High

## SC-GEN-03 — A single generated migration predecessor loses multi-parent schema dependencies

- **Severity:** High
- **Requirement:** A Story joining multiple schema-producing branches must declare every required migration predecessor or an explicit merge-barrier migration that is downstream of them all.
- **Evidence:** S06.5 depends on S06.2, S03.6, and S03.8 but declares only `Migration predecessor: S03.8`; its sanction-projection work necessarily consumes the sanction committed by S06.2. S03.8 depends on S03.7, S04.3, and S04.7 but declares only S04.7, despite containment using provider/delivery projections owned by the S03 branch. The generic warning about serializing migrations with the same predecessor does not restore omitted predecessors.
- **Risk:** Readiness/module sync can order a containment migration before the sanction, delivery, or provider schema it references. Independent branches may both migrate successfully alone and then fail or encode incompatible foreign keys/state enums when merged.
- **Recommendation:** Generate `migration_predecessors` as a set derived from schema objects actually consumed, or insert a merge-barrier migration after all parent branches. Validate that every referenced table/function/type is introduced by an ancestor of the migration node and reject a contract whose single predecessor is not a descendant of all schema dependencies.
- **User decision required:** No.
- **Confidence:** High

## SC-S03.2-01 — The gate producer has typed names but no durable outcome/evidence contract

- **Severity:** High
- **Requirement:** `GATE-MAIL-01` must have a machine-readable result schema and deterministic rule that computes `mail-pass` versus `mail-failed-degraded` from exact-account evidence.
- **Evidence:** S03.2 lists nonce, hourly load, delivery, bounce, stale behavior, cleanup, and the two outcome names. It does not define the gate-result file/table, required evidence fields and timestamps, exact stale threshold, which failed checks force degraded, whether partial FPT/Gmail delivery can pass, or how cleanup failure affects the outcome. The required-gates section only says `produces:GATE-MAIL-01`.
- **Risk:** Two reviewers can classify identical provider evidence differently, downstream consumers cannot validate the gate programmatically, and a manually written `mail-pass` can arm live egress despite a missing direct-bypass, bounce-freshness, quota, or cleanup proof.
- **Recommendation:** Define a versioned gate-result schema containing account/sender/plan/date, test matrix, message/provider receipt IDs, hourly/daily quota observations, direct-bypass count, bounce/poll freshness, cleanup receipt, redacted evidence links, check statuses, and computed terminal outcome. Make `mail-pass` a pure rule requiring every mandatory check PASS; otherwise emit the typed degraded result with reasons.
- **User decision required:** No.
- **Confidence:** High

## SC-S03.8-01 — “Access revoked” and containment completion have no test oracle

- **Severity:** High
- **Requirement:** Wrong-recipient containment must define the authoritative proof that permits an online resource to remain, the state transition when proof is absent, and the completion condition for online and room-only branches.
- **Evidence:** S03.8 says “nếu không chứng minh access đã thu hồi thì fence rồi recreate” and lists branch behavior, residual incident, idempotent cleanup, and late-callback safety. It does not define what provider response/read-back constitutes revocation proof, the database states/generations for `fenced|recreating|contained|residual`, whether meeting confirmation is withheld during containment, or the expected outputs for attendee-removal and callback races.
- **Risk:** An implementation can mark containment complete after sending a provider update rather than proving the stale recipient lost access, or keep a meeting confirmed while the old Meet resource remains usable. Race tests have no stable oracle for whether late callbacks are ignored versus compensated.
- **Recommendation:** Add branch-specific state-machine cases: exact trigger snapshot/epoch, provider removal/read-back evidence, mandatory fence transition, new event/conference generation and participant snapshot, confirmation eligibility, old-resource cleanup/incident outcome, room-only projection behavior, and stale callback conflict/compensation code. Bind each case to fake-adapter fixtures and evidence artifacts.
- **User decision required:** No.
- **Confidence:** High

## SC-S06.5-01 — Sanction projection lacks a frozen resource set and completion semantics

- **Severity:** High
- **Requirement:** External sanction containment must bind one committed sanction version to a deterministic resource/recipient snapshot and record per-resource terminal or residual outcomes without ever reopening domain authority.
- **Evidence:** S06.5 says cancel/update/fence “future external resources theo causal generation,” supports room-only/online completion, records ambiguous/failure incidents, and retries idempotently. It does not define the cutoff/query that selects future resources, the sanction version and snapshot hash, per-resource completion states, behavior when new work races with sanction commit, or the aggregate condition reported to Admin.
- **Risk:** A resource created concurrently can be omitted from containment; a retry can act on a later sanction/lift generation; and the UI can report branch completion while some resources remain ambiguous. “Do not rollback sanction” is preserved, but the residual exposure inventory is not reliably complete.
- **Recommendation:** Define an atomic sanction-outbox snapshot keyed by sanction version/generation with selected resource IDs/participant epochs and a uniqueness/idempotency key. Specify per-resource `contained|not-applicable|ambiguous-residual|terminal-residual`, late-create fencing, lift/supersession behavior, aggregate Admin status, and tests for sanction-vs-create, lift-vs-retry, partial provider success, and late callback.
- **User decision required:** No.
- **Confidence:** High

## Approval consequence

Do not approve all 47 Story Contracts from this generated set. Regenerate after fixing the shared acceptance, ownership, and migration-predecessor rules; then verify source hashes and re-sample at least one trust-root Story, one gate producer, one provider containment Story, one multi-parent migration Story, and one ordinary low-risk Story to show that the correction is generator-wide rather than hand-patched.
