# Human Story Contracts — Final Domain Re-sample

## Packet integrity

| Story | Artifact SHA-256 | Packet hash | Intake |
|---|---|---|---|
| S02.5 | `248028f086bf350fefb2c99cb9478783d22369a1d03bcc124cce9c2c99c53ca9` | `a9e849f33aada3ffc97e86100f36fa8b42abe477433e70afb341150b5154b4ad` | Valid |
| S02.6 | `77ebe37ce86267cd55e9754d43f042e70c68ff388f441682d5b0017d3f960526` | `4ab93dc781739ede36163f1f4a9e88bb13e85fc4129641861f9ead3f09978083` | Valid |
| S04.7 | `88fd271fc5b9ce133aa225653e40df0ca8abe3cfe8d8e8c3af9e5205e4044028` | `274c7c0b73c36eb647e8dabd4d26757450904557ac19042716ad86558f973adf` | Valid |
| S05.4 | `c78d9c873ee1bef4215efd18cd35ba27e9cf193c583ce3d5d87bdbb16123033c` | `1e7629ee14739a5e81a09204350133dce5ab148e34ca8f962c677b4d55c4d729` | Valid |
| S02.2 | `2d592cfe5778534b6d2c117371ce3ffb3aec06a5eddef49c88c27e24a0518021` | `389ec8d40765e4db58c9be83e907ff988a7d60abfcc7e0cc40da0f71f4fe2b36` | Valid |

## Overall decision: FAIL — do not approve the 47 draft contracts

| Story | Result |
|---|---|
| S02.5 | **FAIL** |
| S02.6 | **FAIL** |
| S04.7 | **FAIL** |
| S05.4 | **FAIL** |
| S02.2 low-risk control | **FAIL** |

The regenerated pattern closes much of GEN-02, GEN-03, and GEN-05, but material GEN-01/GEN-04/GEN-06 defects remain. The low-risk control demonstrates that the generator-wide fallback is not adequate even when a Story does not require bespoke domain logic.

## Generator-wide blockers

### FINAL-GEN-01 — Low-risk Stories receive pseudo-executable acceptance boilerplate

- Severity: Critical
- Confidence: High
- Evidence: Every S02.2 criterion uses the same generic actor set `Leader, invited professional hoặc Admin`, generic command name, and generic transaction result (S02.2 lines 27–41). AC1 turns “five-step Vietnamese form, autosave/safe restore” into one database command without defining fields, draft state, persistence boundary, or restore behavior. AC4 turns “group/Leader authority rechecked in DB” into a standalone command rather than a guard on the actual mutations.
- Risk: The contract explicitly authorizes professional/Admin actors for a Leader-owned request flow and still cannot tell a test what observable data/UI result is correct. If this fallback generated the rest of the lower-risk set, contracts can pass while implementing the wrong actor and no real acceptance behavior.
- Recommendation: Reject generic AC expansion. For each master acceptance bullet, generate or require a typed scenario template specific to its kind—UI flow, validation, authorization guard, state transition, provider operation, or quality evidence. Generation must fail closed when it cannot produce concrete preconditions and observable outcomes.
- Needs user decision: No.

### FINAL-GEN-02 — Required test matrices are still generic boilerplate

- Severity: High
- Confidence: High
- Evidence: All five contracts repeat the same four rows per AC, including `provider fault dùng fake clock/adapter` even for provider-neutral UI/DB criteria such as S02.2 form autosave and S04.7 profile review (S02.2 lines 70–87; S04.7 lines 74–95). The rows do not state the actual competing commands, exact boundary, winning/losing state, fixture, or evidence assertion.
- Risk: A superficial test can satisfy the label while missing the Story's real race. Irrelevant provider-fault obligations add noise and obscure missing domain-specific cases.
- Recommendation: Derive tests from the scenario semantics: only generate provider cases for provider operations; name exact concurrent commands, clock boundary, expected winner/loser code, database invariant, projection, audit/outbox evidence, and rollback assertion.
- Needs user decision: No.

### FINAL-GEN-03 — Requirement ownership is present but not conflict-checked

- Severity: High
- Confidence: High
- Evidence: S04.7 declares `FR-FBK-09` as owned (line 20). S05.4 also declares `FR-FBK-08..09` as owned (line 20). Neither lists the overlap as shared or identifies one authoritative owner and one consumer.
- Risk: Two parallel Stories can independently define revoked-professional historical authority, schema, and tests. Conflicting implementation can satisfy each local contract while violating the master ownership ledger.
- Recommendation: Add a set-wide generator validation that each FR/NFR obligation has one authoritative owner unless explicitly declared shared with a named handoff and non-overlapping acceptance clauses.
- Needs user decision: No.

### FINAL-GEN-04 — Owned-path coverage remains inconsistent for generated UI Stories

- Severity: High
- Confidence: High
- Evidence: S02.6 owns “in-app lifecycle” and requires an end-to-end room journey, lists `apps/web/app` as affected, but owns no app/UI/e2e path (lines 67–76 and 78–107). Its allowed app path is read-only. Other sampled UI Stories receive explicit `apps/web/app/(app)/<story>/**`, UI, and e2e paths (for example S02.5 lines 63–72).
- Risk: S02.6 cannot implement or test its own user-visible lifecycle without violating `ownedPaths`, or the UI acceptance will be omitted.
- Recommendation: Validate that every Story with UI/E2E acceptance owns concrete app/UI/test paths or names an upstream/downstream UI contract that owns them. Affected-but-read-only is insufficient.
- Needs user decision: No.

## Per-Story blockers

### S02.5 — FAIL

#### S02.5-F1 — Candidate deadline is anchored to downstream delivery without a state/handoff contract

- Severity: High
- Confidence: High
- Evidence: AC1 says the dispatch transaction creates the invitation and sets `deadline=accepted delivery+36h` while writing the outbox (line 29). S03.3 is downstream and consumes S02.5 rather than being an upstream dependency (line 23); provider calls are forbidden here (line 55).
- Risk: `accepted delivery` is not known in the S02.5 transaction. Implementations may start the clock at enqueue, leave it null without a transition owner, or let S03.3 mutate invitation state through an unspecified private boundary.
- Recommendation: Define `pending-delivery` plus a public `record_dispatch_accepted` handoff owned by S02.5 and invoked by S03.3, including accepted timestamp, exact deadline CAS, bounce/ambiguous behavior, and provider-neutral in-app fixture behavior.
- Needs user decision: No.

#### S02.5-F2 — Counter-response deadline uses an ambiguous delivery anchor

- Severity: High
- Confidence: High
- Evidence: AC2 creates a counter in one atomic phase transition (line 33), but AC3 starts from `candidate counter accepted-delivery anchor` (line 37) without defining a delivery operation or which channel must accept it.
- Risk: The 12-hour Leader response clock can start at counter submission, in-app projection, email acceptance, or participant read, producing different expiry winners.
- Recommendation: Name the authoritative counter deadline anchor and the transaction that records it; do not reuse the initial-invitation delivery concept implicitly.
- Needs user decision: Yes; the artifact must select the authoritative anchor.

### S02.6 — FAIL

#### S02.6-F1 — Competing late requests have no supersession/result contract

- Severity: High
- Confidence: High
- Evidence: AC4 permits one active late request per side/version (line 41), so both sides may have a pending request. AC5 defines approve/deny/expiry for “pending late request” but does not state what happens to the other side's request when one approval cancels the meeting (line 45).
- Risk: The second request can remain active against a cancelled meeting, be approved twice, duplicate cleanup/notices, or be miscounted in reliability.
- Recommendation: Define winning approval to atomically mark every other active request `superseded-by-cancellation`, preserve reasons/audit, and make later retries replay the terminal linked result.
- Needs user decision: No.

#### S02.6-F2 — In-app lifecycle has no owned UI/e2e surface

- Severity: High
- Confidence: High
- Evidence: The Story goal and handoffs require user-visible meeting lifecycle, but owned paths contain only matching application/infrastructure, migration, and pgTAP files (lines 67–76). The required gate includes an end-to-end room journey (lines 104–107).
- Risk: The contract cannot be implemented within its own forbidden-overlap rules.
- Recommendation: Add explicit app/UI/e2e owned paths or move those acceptance obligations to a named UI Story and handoff.
- Needs user decision: No.

### S04.7 — FAIL

#### S04.7-F1 — Historical authority is jointly owned with S05.4

- Severity: High
- Confidence: High
- Evidence: S04.7 owns FR-FBK-09 and defines revoke-versus-feedback/note semantics (lines 20 and 40–42), while S05.4 also owns FR-FBK-09 and implements the same revoked-professional authority (S05.4 lines 20 and 36–38).
- Risk: Duplicate schema/command ownership and conflicting cutoffs can emerge.
- Recommendation: Make S04.7 own profile revoke/epoch transition and hand a typed revoke snapshot to S05.4; make S05.4 the sole owner of historical feedback/note authority.
- Needs user decision: No.

### S05.4 — FAIL

#### S05.4-F1 — Note behavior consumes S05.3 without declaring it as a dependency

- Severity: High
- Confidence: High
- Evidence: AC4 explicitly relies on immutable shared versions “per S05.3” (line 42), but dependencies and upstream handoffs list only S05.1, S04.3, and S04.7 (lines 12–24). Migration predecessors likewise omit S05.3 (line 71).
- Risk: S05.4 can be marked ready before the note schema/contract exists, and its migration may branch before the objects it consumes.
- Recommendation: Add S05.3 to dependencies, upstream acceptance refs/handoff, allowed-read contracts, and migration predecessors.
- Needs user decision: No.

#### S05.4-F2 — Cleanup execution absorbs downstream S07.1 scope

- Severity: High
- Confidence: High
- Evidence: S05.4 hands off to S07.1 and forbids absorbing downstream acceptance (lines 24 and 55), but AC5 implements cleanup due selection, hold/reopen race, tombstone preservation, and idempotent cleanup retry (line 46)—the cleanup engine rather than only retention-anchor ownership.
- Risk: S05.4 and S07.1 can both implement cleanup workers/schema and conflict on deletion authority.
- Recommendation: Limit S05.4 to creating/updating class-specific retention anchors and holds transactionally. Move due selection, deletion, tombstone, and retry execution to S07.1 through a typed handoff.
- Needs user decision: No.

#### S05.4-F3 — Disabled login is collapsed into historical-cutoff expiry

- Severity: Medium
- Confidence: High
- Evidence: AC3 returns `HISTORICAL_AUTHORITY_EXPIRED` for either a post-cutoff attempt or a disabled-login attempt (line 38).
- Risk: Authentication disablement and an elapsed object cutoff have different audit/security meanings and remediation. Combining them can leak or misclassify account state internally and break support/audit attribution.
- Recommendation: Keep external copy non-enumerating as required, but use distinct internal stable codes/audit reasons for account disabled versus historical cutoff elapsed.
- Needs user decision: No.

### S02.2 low-risk control — FAIL

S02.2 independently proves FINAL-GEN-01 and FINAL-GEN-02. Its actor precondition grants invited professionals/Admin the same generic authority as the Leader, its UI/validation bullets are converted into opaque commands without observable outcomes, and its tests are mechanically identical regardless of criterion type.

## Closure status of prior generator findings

| Prior finding | Status |
|---|---|
| GEN-01 executable acceptance | **Not closed generator-wide** |
| GEN-02 exact requirement ownership | **Partially closed; conflict validation missing** |
| GEN-03 migration predecessor | **Substantially closed; S05.4 dependency omission remains** |
| GEN-04 owned-path coverage | **Not closed for S02.6** |
| GEN-05 Story-specific forbidden scope | **Closed in sampled high-risk contracts** |
| GEN-06 required evidence cases | **Not closed generator-wide** |

## Approval conditions

1. Fix the generic low-risk scenario/test generation and regenerate all affected contracts.
2. Run set-wide validation for unique requirement ownership, dependency/handoff consistency, migration predecessors, and UI/e2e owned-path coverage.
3. Resolve the S02.5, S02.6, S04.7, and S05.4 blockers above.
4. Re-sample at least these five Stories plus one provider and one security/cleanup contract.

## Residual risk

This five-Story sample identifies repeated material patterns but does not enumerate every defect in all 47 contracts. No artifact was edited during review.
