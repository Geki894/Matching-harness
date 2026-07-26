# Human Story Contracts — Domain Sample Audit

## Sample and packet integrity

| Story | Artifact SHA-256 | Packet hash | Packet intake |
|---|---|---|---|
| S02.5 | `230cedb7b805e8cb2f11308f0af2287760ae141a5c011d7ee9fdb17babcdc480` | `c997e5cbca485c9ff404e0586757daa250b30835e6f20713c06c8fdd90bed2ac` | Valid |
| S02.6 | `571051e9e53b45ea86583b89e72cd7e9fe313083d9df73f8c2b607be2c9d547b` | `665867c3da630279727cacaeedcd286fc462365ef97f640984aac0335f533bb6` | Valid |
| S04.7 | `057a89cc9468b64cba854ed4b3536bcd65ffac0475c886e7b0bc1cf84ddca4c5` | `ce73b1ca9c63f59334cf4c0a4799b529990cd02830f899401c7054efab90a39f` | Valid |
| S05.4 | `a785bf4612f5dc34e08b009f03de926ff996705424609dc4d6b6d920a67c6656` | `b604b0e0c9263aa4edfc0a411a5115d966dc6bc56b64cc6bff672211a00a4cd2` | Valid |

## Overall decision: FAIL — do not approve the 47-contract set

Per-Story result:

| Story | Result | Primary reason |
|---|---|---|
| S02.5 | **FAIL** | Deadline/state/attribution acceptance is compressed and non-deterministic. |
| S02.6 | **FAIL** | Final acceptance and late-cancellation authority/race consequences are incomplete. |
| S04.7 | **FAIL** | Import/review/revoke authority and historical cutoff behavior are not testable. |
| S05.4 | **FAIL** | Transfer/dissolution/revoke/retention rules omit authoritative values and outcomes. |

The four sampled contracts exhibit the same generator-wide defects. The 47-contract set should be regenerated or systematically enriched, then re-sampled before approval.

## Generator-wide findings

### GEN-01 — Acceptance outlines are copied as fragments, not executable Story criteria

- Severity: Critical
- Confidence: High
- Evidence: Every sampled contract's acceptance section consists of four to seven short noun phrases copied from the master outline (S02.5 lines 17–22; S02.6 lines 17–25; S04.7 lines 18–24; S05.4 lines 18–24). They do not define precondition/actor, command, authoritative state transition, exact boundary, result projection, denial, audit, or retry response.
- Risk: Implementers can choose incompatible state models while checking every bullet. Reviewers cannot derive deterministic positive, negative, boundary, or race tests from the human contract.
- Recommendation: Generate structured acceptance scenarios with `Given/When/Then` or an equivalent transition table. Each criterion must identify actor/context, source state/version, authoritative DB time, event/command, guard, target state, side effects, conflict/error code, audit/outbox result, and retry/idempotency behavior.
- Needs user decision: No.

### GEN-02 — Contracts do not carry exact requirement ownership from the stable master

- Severity: Critical
- Confidence: High
- Evidence: All four contracts embed source artifact hashes (for example S02.5 lines 53–62) but contain no `FR-*`, `NFR-*`, gate, master acceptance-row, or authority/deadline obligation identifiers. A hash proves which source version was named; it does not prove that every assigned requirement was copied into this Story or identify shared ownership/handoff.
- Risk: A generator can silently omit one requirement from every human contract while all hashes remain correct. Requirement-to-Story coverage cannot be closed at individual-contract level, and a later source revision cannot be impact-routed by requirement ID.
- Recommendation: Add `owned_requirements`, `shared_requirements`, `upstream_acceptance_refs`, and `handoff_to/from` sections. Generate one acceptance mapping row per exact FR/NFR/gate obligation and fail generation if a master-assigned requirement has no criterion.
- Needs user decision: No.

### GEN-03 — Migration predecessor is not derived from schema-producing dependencies

- Severity: Critical
- Confidence: High
- Evidence:
  - S02.5 depends on S02.4 and S01.8 but declares only S01.8 as migration predecessor (lines 12–16 and 42–44).
  - S02.6 depends on S02.5 and S02.1 but declares S02.1, even though its meeting creation consumes invitation acceptance from S02.5 (lines 12–16 and 45–47).
  - S05.4 depends on S05.1, S04.3, and S04.7 but declares S04.7, omitting the feedback schema owner S05.1 (lines 12–16 and 43–45).
- Risk: Parallel generation can order migrations before required tables/functions, branch from the wrong schema head, or let two dependent Stories share a predecessor. This defeats the stated forbidden-overlap rule and can make contracts impossible to implement independently.
- Recommendation: Derive migration predecessors from the transitive schema-object DAG, not from a single heuristic Story. Permit multiple required schema predecessors or a generated serialized migration-head contract; validate that every referenced schema object has an earlier owning migration.
- Needs user decision: No.

### GEN-04 — Owned paths do not cover the declared affected surfaces

- Severity: High
- Confidence: High
- Evidence:
  - S02.5 declares matching, scheduling, and `apps/web/app` as affected, but owns only `matching/**` plus its migration (lines 37–44).
  - S02.6 declares matching, scheduling, and app surfaces, but again owns only `matching/**` plus migration (lines 40–47), despite owning meeting/resource state.
  - S04.7 declares groups, professionals, and administration but owns only `professionals/**` plus migration (lines 39–46).
  - S05.4 declares feedback and app but owns only `feedback/**` plus migration (lines 39–45).
- Risk: A Story cannot implement its own UI or domain state without editing unowned paths, while the contract simultaneously forbids private overlap. Agents will either violate ownership or omit required surfaces.
- Recommendation: Generate exact owned paths for UI routes/components, module commands/RPC adapters, migrations, and tests. When a surface is intentionally consumed rather than owned, name the public contract and its owner instead of listing the surface ambiguously.
- Needs user decision: No.

### GEN-05 — Forbidden scope is generic and does not protect adjacent Story ownership

- Severity: High
- Confidence: High
- Evidence: All four contracts repeat only project-wide exclusions—mobile, payment/AI/scanning, institutional production, and paid services (for example S02.5 lines 24–29). None names its high-risk adjacent boundary: S02.5 versus meeting/resource creation, S02.6 versus provider Calendar/recovery, S04.7 versus canonical parser/component internals, or S05.4 versus Admin-authored testimony/new authority.
- Risk: A Story can absorb work from a neighboring Story while technically respecting every forbidden-scope bullet, creating duplicate schemas, provider coupling, or authority expansion.
- Recommendation: Generate Story-specific forbidden operations, schema objects, provider calls, authority changes, and UI surfaces from the master ownership/dependency graph.
- Needs user decision: No.

### GEN-06 — Test sections name categories but not required evidence cases

- Severity: High
- Confidence: High
- Evidence: Expected tests are labels such as `state-machine/concurrency/fake-clock`, `exclusion/race/idempotency`, or `cleanup CAS` (S02.5 lines 46–51; S02.6 lines 49–53; S05.4 lines 47–52). They do not enumerate fixtures, competing operations, exact boundaries, winning/losing results, stable error codes, or evidence artifacts.
- Risk: A test suite can contain one superficial test per label and still miss the races that define the Story's domain correctness.
- Recommendation: Generate a required test matrix from each acceptance scenario: happy path, permission negative, exact-deadline edge, stale version, duplicate idempotency key, concurrent winner/loser, rollback/no-partial-side-effect, and projection/audit evidence.
- Needs user decision: No.

## Per-Story findings

### S02.5 — FAIL

#### S02.5-01 — Invitation state and deadline contract is not testable

- Severity: High
- Confidence: High
- Evidence: AC1 combines one-active-invitation, 36-hour candidate deadline, 12-hour counter deadline, 24-hour proposal review, and remaining-time resume in one fragment (line 19). AC3 says only `timeout/cooldown attribution; exact boundary wins` (line 21).
- Missing material details: authoritative anchors, source/target phase table, `now >= deadline` winner, pause eligibility/count, proposal-review timeout state, candidate versus group/system attribution, cooldown duration/effect, stale response, and CAS/idempotency result.
- Recommendation: Add an explicit invitation transition/deadline table and concurrent cases for accept/counter/reject/expiry/pause/resume.
- Needs user decision: No; values and behavior must be carried from the stable master.

#### S02.5-02 — Atomic slot/mode acceptance omits its guard set and rollback result

- Severity: High
- Confidence: High
- Evidence: AC2 says only that the candidate chooses slot and mode atomically and a counter slot is at least 24 hours away (line 20).
- Missing material details: current phase/version, one-time acceptance nonce, chosen-slot membership/hash, allowed-mode intersection, roster/sanction/authority epoch, conflict/no-partial-lock result, and whether meeting creation belongs to this Story or S02.6.
- Recommendation: Specify the exact final-acceptance command boundary and the stable success/conflict response handed to S02.6.
- Needs user decision: No.

### S02.6 — FAIL

#### S02.6-01 — Final acceptance is under-specified as only a no-overlap transaction

- Severity: High
- Confidence: High
- Evidence: AC1 states only `group/candidate/room no-overlap transaction` (line 19); AC2–AC3 state provisioning before confirmed and a logistics snapshot (lines 20–21).
- Missing material details: accepted invitation/version handoff, group/professional authority and sanction epochs, roster snapshot, selected slot/mode identity, room capacity/capability, participant reservation keys, request fulfillment boundary, and rollback/no-partial-reservation result.
- Recommendation: Add a final-acceptance invariant table and exact database constraints/lock order owned by this Story.
- Needs user decision: No.

#### S02.6-02 — Late-cancellation lifecycle omits decision consequences

- Severity: High
- Confidence: High
- Evidence: AC5 keeps the meeting confirmed while pending and AC6 makes start expiry race Admin decision via CAS (lines 23–24).
- Missing material details: authorized submitters and Admin capability, one active request/side, mandatory reason/evidence, approval resource cleanup, supersession of competing requests, denial result, exact public/private notifications, idempotent retries, and audit attribution.
- Recommendation: Expand to submit/approve/deny/expire transition criteria with resource and notification assertions.
- Needs user decision: No.

### S04.7 — FAIL

#### S04.7-01 — Bulk preapproval reuse is asserted without a public import handoff

- Severity: High
- Confidence: High
- Evidence: AC1 says only `reuse parser/preview/component ledger + mailbox claim` (line 20), while the Story affects groups/administration but does not own those paths (lines 39–46).
- Missing material details: public import command/schema version, component type, preapproval-specific validation, partial success/error attribution, idempotency identity, account/email collision, and mailbox claim result.
- Recommendation: Name the canonical import contracts owned by S04.1/S04.2 and define only the professional adapter/activation behavior owned here.
- Needs user decision: No.

#### S04.7-02 — Review/revoke authority lacks exact state/version and historical cutoffs

- Severity: High
- Confidence: High
- Evidence: AC2–AC4 list profile transitions, reason/no-self-approval, and narrow historical authority through “normal feedback/note cutoff” (lines 21–23).
- Missing material details: actor capability/step-up, current profile revision, reopen rule, dual-profile isolation, epoch/session revocation, exact feedback submit/amend/note visibility/correction cutoffs, and revoke-versus-submit winner/loser results.
- Recommendation: Add a profile review state table and separate revoke authority/closure criteria with authoritative clock and epoch CAS.
- Needs user decision: No.

### S05.4 — FAIL

#### S05.4-01 — Transfer pause/resume omits every terminal outcome

- Severity: High
- Confidence: High
- Evidence: AC1 is only `transfer pause/resume CAS` (line 20).
- Missing material details: maximum 48-hour pause, saved submit/amend durations, claim/cancel/expiry/supersession transitions, immediate clock resume on cancellation, automatic resume at expiry, authority owner, and former-Leader denial.
- Recommendation: Carry the full transfer/feedback-clock transition table and exact race tests into the contract.
- Needs user decision: No.

#### S05.4-02 — Dissolution/revoke historical closure and retention are not bounded

- Severity: High
- Confidence: High
- Evidence: AC2–AC5 name snapshotted Leader closure, revoked-professional visibility, current-Leader note ownership, and generic retention anchor/version/hold (lines 21–24).
- Missing material details: meeting-start snapshot predicate, allowed object actions, ordinary seven-day/24-hour cutoffs, Admin-not-authoring rule, post-cutoff behavior, class-specific retention anchors, hold/reopen version winner, cleanup result, and tombstone content.
- Recommendation: Add explicit authority allowlists and a retention/cleanup transition matrix with lifecycle-version CAS.
- Needs user decision: No.

## Approval condition

Regenerate/enrich the human contract template to address GEN-01 through GEN-06, then:

1. Run a mechanical validation across all 47 contracts for exact requirement ownership, dependency existence, migration DAG, owned-path coverage, and source-hash consistency.
2. Re-audit these four high-risk Stories plus at least one provider Story and one security/cleanup Story.
3. Approve the set only if every sampled Story is PASS and no generator-wide Critical/High defect remains.

## Residual risk

This is a four-Story sample audit. It demonstrates a repeated contract-generation pattern but does not enumerate every defect in all 47 artifacts. Other individual contracts may have additional domain, dependency, security, provider, or parallel-ownership issues.
