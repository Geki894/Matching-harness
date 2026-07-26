# Story Contracts testability final re-sample

## Verification and scope

Reviewed the current artifacts from these fresh packets:

- `.geki/review/spec/story-S03.4.md-contract-testability-final.json`
- `.geki/review/spec/story-S03.7.md-contract-testability-final.json`
- `.geki/review/spec/story-S04.2.md-contract-testability-final.json`
- `.geki/review/spec/story-S07.7.md-contract-testability-final.json`
- `.geki/review/spec/story-S01.1.md-contract-testability-final.json`

All five packets were valid before review and immediately before this report was written. No artifact was edited.

The review was limited to acceptance oracles, ownership/parallel overlap, migration evidence, affected/read/write paths, and exact dependencies/gates. An automated consistency pass also checked all 47 current draft machine contracts.

## Overall decision

**FAIL — do not approve all 47 Story Contract drafts yet.**

The regeneration closes the previous coarse-path and migration-evidence defects, and S03.7 now passes this lens. Material blockers remain in S01.1, S03.4, S04.2, and S07.7, including one generator-wide foundation-template defect and unresolved shared-schema ownership.

## Automated 47-contract results

Closed checks:

- 47/47 contracts match the stable master for exact dependency lists and required/produced gate labels.
- 0 unordered pairs share an identical non-migration `ownedPath`; the former 45 coarse-path collisions are closed.
- 0 contracts own a migration path without `database-migration` evidence.
- 0 contracts have migration predecessors different from their declared Story dependencies.
- Every declared affected surface is covered by either an owned path or an explicit allowed-read path.
- Every `specRevision` matches the current stable Epic/Story master.

Remaining material checks:

- **6 unordered Story pairs claim the same owned schema object**, despite having no dependency ordering between them:
  - S01.6 ↔ S04.3: `authority_epochs`
  - S01.6 ↔ S04.4: `role_assignments`
  - S01.6 ↔ S06.2: `authority_epochs`
  - S03.2 ↔ S03.3: `email_deliveries`, `provider_receipts`
  - S03.2 ↔ S03.4: `integration_gate_results`
  - S03.8 ↔ S04.6: `recipient_delivery_ledger`
- **8 foundation contracts** use the same runtime-domain mutation template beginning with account/Admin/Owner context, version, database clock, idempotency, transaction/audit, and race behavior even where the acceptance item is repository scaffolding or build configuration. S01.1 demonstrates the defect directly.

## Per-story decisions

### S01.1 — Scaffold modular monolith and design foundation

**FAIL**

What passes:

- No dependencies and the five master gates are reproduced exactly.
- It has no schema ownership or migration obligation, which is correct for the current contract shape.

Material blockers:

- AC1–AC4 incorrectly model repository scaffolding as authorized runtime commands `app.s01_1.ac*.v1` requiring active context, database clock, entity version, idempotency, transaction rollback, domain audit, and concurrency losers. Pinning tool versions, creating module folders/CI, establishing design tokens, and scanning client bundles do not have those runtime semantics.
- The declared write paths cannot implement the Story goal. S01.1 must create or change root manifests/lockfiles, tool configuration, CI workflow, Supabase local configuration, app-shell entry files, and shared design tokens. Its `ownedPaths` authorize only Story-specific identity/application directories, `app/(app)/s01_1/**`, `ui/story-s01_1/**`, and one e2e file; all actual shared scaffold surfaces are read-only or absent.
- The generic expected-test matrix repeats authorization/version/idempotency/provider-race cases instead of observable scaffold evidence such as pinned version assertions, clean install/build/type/lint/unit commands, module-boundary checks, accessibility/zoom snapshots, and bundle secret scanning.

This is not a harmless over-specification: an implementation cannot satisfy the stated goal while obeying the contract’s write boundary.

### S03.4 — GATE-CAL-01 exact-account Calendar capability spike

**FAIL**

What passes:

- Dependency `S03.1`, downstream handoffs, and `produces:GATE-CAL-01` are exact.
- Migration evidence and Story-specific file ownership are now explicit.
- Stale-token and missing-cleanup behavior is improved.

Material blockers:

- AC2 still invokes an unspecified “deterministic rule.” The contract never states which exact evidence maps central failure to `central-unsupported-delegated-eligible` rather than `central-unsupported-room-only`.
- AC1 tests only the exact school/central account. It contains no delegated consent, least-scope, token custody/revocation, account-departure, or cleanup scenario capable of proving the delegated-eligible outcome required by the stable product/architecture sources.
- S03.4 and unordered S03.2 both claim ownership of schema object `integration_gate_results`. Story-specific migration filenames do not resolve concurrent ownership of the same table/contract.

### S03.7 — Participant delivery ledger and Calendar reconciliation

**PASS**

- Dependencies and gates exactly match the master.
- AC1 defines ledger and deduplicated Leader-notice observables.
- AC2 defines stable event/generation behavior and a stale-callback result.
- AC3 makes room-only terminal consistency independent of Calendar.
- AC4 now fixes the roster snapshot boundary: old meetings retain their recipients and only new meetings consume the revised roster.
- Story-specific owned paths, allowed-read paths, migration evidence, schema objects, and predecessor ordering are internally consistent.
- No unordered owned-path or owned-schema collision was found for S03.7.

Residual risk is limited to implementation detail and is not a blocker at Story Contract approval.

### S04.2 — Atomic component import and group lifecycle

**FAIL**

What passes:

- Dependency `S04.1`, gates, migration evidence, and Story-specific write paths are exact and coherent.
- AC1, AC2, and AC4 now define component atomicity, snapshot/delta boundaries, group invariants, error visibility, and audit observables materially better than the prior draft.

Material blockers:

- AC3 permits “deterministic rebase or `REVISION_CONFLICT`” but never defines the predicate selecting one branch. A test can accept either outcome for the same changed base revision, so it cannot prove determinism or prevent an implementation from always returning conflict.
- `Owned requirements: FR-GRP-01..10` overlaps the upstream S04.1 ownership of FR-GRP-03..04 and FR-GRP-09..10 while S04.2 simultaneously forbids reimplementing S04.1 private logic. The handoff boundary is therefore contradictory: the contract cannot tell whether those requirements are owned, consumed, or shared.

### S07.7 — GATE-BOM-01 and full rehearsal

**FAIL**

What passes:

- All eight dependencies and `produces:GATE-BOM-01` are exact.
- The previous two-hour ambiguity is closed: AC1 now says the rehearsals are separated by at least two hours.
- Migration, Playwright, sandbox evidence, Story-specific write paths, and read-only operational/fixture inputs are explicit.

Material blocker:

- The terminal result oracle is still incomplete and internally unsafe. AC2 says `mail-failed-degraded` “can only emit `bom-degraded`,” but the same run can also fail mandatory quota reserve, cleanup, Calendar/room proof, or another check that must fail closed as `bom-blocked`. AC4 lists a mandatory check matrix and all three outcomes without defining precedence. The contract therefore cannot deterministically distinguish degraded capability from a blocked rehearsal.

## Material findings

### F1 — Foundation Stories are still generated as fake domain mutations

- Severity: **high**
- Requirement: acceptance scenarios and expected tests must model the actual operation, and owned paths must authorize the files required to achieve the goal.
- Evidence: S01.1 turns tool pinning, CI scaffolding, design tokens, and bundle scanning into four runtime database commands with account context, entity version, DB clock, transaction, audit, idempotency, and race semantics. Its owned paths exclude root manifests, lockfiles, CI, shared app shell, Supabase config, and shared token files. The same foundation mutation template appears in eight E01 contracts.
- Risk: autonomous implementation either violates `ownedPaths` or creates useless application APIs/database behavior solely to satisfy a generated template.
- Recommendation: introduce a non-domain Story archetype for scaffold/build/config/security-scan work. Use file/command/render/scan observables and explicit shared-root ownership serialized through S01.1; apply domain mutation obligations only to criteria that actually mutate domain state.
- User decision required: **no**
- Confidence: **high**

### F2 — Schema-object ownership remains unsafe despite file-path isolation

- Severity: **high**
- Requirement: unordered parallel candidates must not own the same writable schema object or shared persistence contract.
- Evidence: the automated scan found six unordered pairs with identical “Owned schema objects”; the sampled S03.4 conflicts with S03.2 on `integration_gate_results`.
- Risk: separate Story-specific migrations can concurrently redefine or assume incompatible versions of the same table, constraints, indexes, or RPC contract even though their filenames and source directories do not overlap.
- Recommendation: assign each shared schema object to one foundational owner and make consumers use an additive/versioned public contract, or add an enforceable dependency that serializes schema evolution. Distinguish `ownedSchemaObjects` from `usedSchemaObjects`.
- User decision required: **no**
- Confidence: **high**

### F3 — Three branch-producing scenarios still lack deterministic selection rules

- Severity: **high**
- Requirement: every typed outcome or concurrency branch used by downstream work needs a complete, mutually exclusive test oracle.
- Evidence:
  - S03.4 does not define how delegated eligibility is proven or how evidence maps to its three gate outcomes.
  - S04.2 does not define when a stale base is safely rebased versus rejected.
  - S07.7 does not define precedence between degraded mail and other mandatory failures that require `bom-blocked`.
- Risk: tests may accept multiple outcomes for identical inputs, so downstream branches can be armed incorrectly while the Story still appears green.
- Recommendation: add explicit decision tables with mutually exclusive predicates and precedence. For S03.4, include delegated capability evidence or split it into a dependent gate; for S04.2, define rebase-safe versus conflict-causing graph changes; for S07.7, make any mandatory check failure override degraded capability and emit `bom-blocked`.
- User decision required: **no**; these rules follow existing fail-closed and deterministic-concurrency architecture.
- Confidence: **high**

## Approval condition

Regenerate after closing F1–F3, then re-run:

1. low-risk/non-domain S01.1;
2. gate producer S03.4;
3. concurrency-heavy S04.2;
4. terminal gate S07.7;
5. automated unordered schema-ownership scan across all 47.
