# Story Contract testability sample review

## Review scope and verification

Reviewed packets:

- `.geki/review/spec/story-S03.4.md-contract-testability.json`
- `.geki/review/spec/story-S03.7.md-contract-testability.json`
- `.geki/review/spec/story-S04.2.md-contract-testability.json`
- `.geki/review/spec/story-S07.7.md-contract-testability.json`

All four packets were valid and current before artifact inspection and again immediately before writing this report.

The generated contracts point to the current stable master `_bmad-output/epics/index.md` at SHA-256 `108ce7be10b74ffea534fc9e7488e0311d02596dce0e628a9a644f8a67ff2e5b`. For all four samples, title, goal, dependencies, acceptance-outline items, and gate labels are faithfully copied from that master. The source-artifact hashes embedded in the contracts also match the current files.

In addition to the four packet reviews, an automated pattern audit examined the dependency DAG and declared `ownedPaths` of all 47 generated machine contracts. This audit did not change any artifact.

## Overall decision

**FAIL — do not approve the generated set of 47 Story Contracts yet.**

All four sampled contracts fail execution-readiness testability or parallel-safety requirements. The failure is not stale source material or dependency/gate drift; it comes from generator-wide contract expansion that copies outline-level acceptance text without producing deterministic test oracles and assigns coarse Epic-wide write surfaces.

## Per-story decisions

### S03.4 — GATE-CAL-01 exact-account Calendar capability spike

**FAIL**

What passes:

- Sizing is coherent for one provider capability spike.
- Dependency `S03.1` exactly matches the master.
- `produces:GATE-CAL-01` exactly matches the master.
- The three terminal capability outcomes are named.

Blocking issues:

- The contract does not define the evidence-to-outcome decision table. Phrases such as “testing-token expiry health,” “conference async poll,” and “evidence đủ” have no bounded timing, expected provider result, or deterministic rule selecting `central-supported`, `central-unsupported-delegated-eligible`, or `central-unsupported-room-only`.
- Its broad write ownership overlaps unordered Stories. For example, S03.4 and S03.2 can run after the same predecessor but both own `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, and `supabase/functions/worker/**`.
- The machine contract owns `supabase/migrations/*_s03_4_*.sql` but does not require `database-migration` evidence.

### S03.7 — Participant delivery ledger and Calendar reconciliation

**FAIL**

What passes:

- Dependencies `S03.3`, `S03.5`, and `S04.3` exactly match the master.
- Gates `roster-change race`, `late receipt`, and `reconciliation` exactly match the master.
- The online and room-only branches are explicitly separated, so the earlier room-only contradiction is not present.

Blocking issues:

- The contract alternates between “participant snapshot,” “toàn bộ roster hiện hành,” and a `roster-change race` gate without defining the snapshot instant or the expected winner and ledger state when the roster changes during dispatch. A race test cannot determine pass/fail from this contract.
- “DB-authoritative reconciliation sửa ... drift theo capability và generation” names a mechanism but gives no observable precondition, terminal state, or handling rule for stale generations and late receipts.
- Its broad ownership collides with unordered communications work, including S03.2 and S03.6, over the whole communications, platform, and worker trees.

### S04.2 — Atomic component import and group lifecycle

**FAIL**

What passes:

- Dependency `S04.1` and gates `concurrency/merge`, `partial retry`, and `audit` exactly match the master.
- The functional theme is coherent, but it is concurrency-heavy and therefore needs precise contract semantics.

Blocking issues:

- “Independent conflict component,” deterministic “serialization/rebase,” and partial-success ledger are not defined as observable boundaries. The contract lacks the component partition key, stale-base behavior, retry result, atomic rollback boundary, and expected revision/audit changes.
- The affected surfaces list groups, professionals, and administration, while the owned paths authorize only the groups module. The contract therefore does not say whether the Admin error report and cross-component import coordination are read-only integrations or implementation work owned by this Story.
- S04.2 and unordered S04.5 both own `apps/web/src/modules/groups/**`, so their declared parallel ownership is unsafe.

### S07.7 — GATE-BOM-01 and full rehearsal

**FAIL**

What passes:

- All eight dependencies exactly match the master.
- `produces:GATE-BOM-01`, the accepted upstream mail/Calendar outcomes, the 20-mailbox/8-meeting bounds, and the three terminal BOM outcomes are preserved.
- The Story is appropriately a validation/rehearsal Story rather than a new product slice.

Blocking issues:

- “two rehearsals ≥2h” is ambiguous in the generated contract. The stable architecture says the two rehearsals must be separated by at least two hours; the contract can be read as requiring each rehearsal to run for at least two hours.
- The contract defines the conditions for `bom-pass` and one degraded-mail case, but not a complete deterministic matrix for `bom-degraded` versus `bom-blocked` when reserve, cleanup, OAuth expiry, Calendar proof, provider behavior, or rehearsal evidence fails.
- `docs/operations` and `packages/test-fixtures` are declared affected surfaces but are absent from `ownedPaths`; conversely, `apps/web/src/platform/**` and `supabase/functions/worker/**` are owned but not declared affected surfaces.
- The Story owns a migration glob without requiring database-migration evidence.

## Generator-wide findings

### F1 — Outline acceptance text is not expanded into executable test oracles

- Severity: **high**
- Requirement: acceptance criteria must be observable and testable; CAS, deadline, idempotency, race, and fail-closed behavior must have automated boundary expectations.
- Evidence: all four samples reproduce the master’s acceptance-outline fragments nearly verbatim. S03.4 lacks a capability decision table; S03.7 lacks snapshot/race postconditions; S04.2 lacks conflict-component and rebase semantics; S07.7 lacks a complete terminal-result matrix and loses the exact two-hour separation wording available in architecture.
- Risk: different implementers can satisfy different interpretations while every test name still appears present. Gate-producing Stories may emit the wrong typed outcome and downstream Stories may be armed incorrectly.
- Recommendation: generate or author per-criterion test cases with explicit input/precondition, authorized actor, operation, observable database/provider/UI result, negative case, and bounded time/retry behavior. Pull binding clarifications from the hashed BRD/PRD/Architecture instead of merely linking their hashes.
- User decision required: **no**. The stable source artifacts already contain most of the required semantics; unresolved gaps should remain explicit open questions rather than being forced to `[]`.
- Confidence: **high**

### F2 — Coarse ownership declarations make the 47-contract set unsafe for parallel execution

- Severity: **high**
- Requirement: parallel candidates must not share unsafe write surfaces, and every Story must declare accurate affected surfaces, owned paths, shared contracts, and migration ordering.
- Evidence: an automated reachability comparison found **45 unordered Story pairs** sharing identical non-migration `ownedPaths`. Sample-linked examples include S03.4↔S03.2, S03.7↔S03.2, S03.7↔S03.6, and S04.2↔S04.5. The declarations grant whole-module or whole-platform ownership rather than Story-specific paths. S07.7 also has a direct affected-surface/owned-path mismatch.
- Risk: Geki may schedule contracts that are dependency-independent but authorized to edit the same files, causing merge conflicts, hidden contract changes, or one Story overwriting another’s provider/platform work.
- Recommendation: replace Epic-wide globs with Story-specific leaf paths; put genuinely shared code behind an explicit additive/versioned shared-contract owner; otherwise add an exact serialization dependency or `forbidden_overlap` relation that the runner can enforce.
- User decision required: **no**
- Confidence: **high**

### F3 — Conditional evidence and migration ownership are internally inconsistent

- Severity: **medium**
- Requirement: conditional migration, Playwright, sandbox API, and email obligations must be explicit and consistent with the authorized changes and user-visible behavior.
- Evidence: **8 of 47** contracts own a Story migration glob while omitting `database-migration` from `testObligations`; the sample includes S03.4 and S07.7. S04.2 declares an Admin-visible error report and administration as affected but has no UI-state or Playwright obligation. S07.7 declares generic UI states and Playwright while its affected/owned surface contract does not explain which operator UI it tests.
- Risk: a migration or user-visible failure state can be implemented without the evidence needed to validate it, while unrelated evidence may be demanded accidentally.
- Recommendation: derive evidence obligations from explicit per-Story `dataChanges`, UI routes/states, and provider operations. Add a generator validation rule: migration ownership requires database-migration evidence or an explicit `no-schema-change` declaration; every affected writable UI surface must have an owner and observable UI states.
- User decision required: **no**
- Confidence: **high**

## Approval condition

Regenerate the contracts after:

1. adding deterministic test oracles to each Story;
2. assigning non-overlapping Story-specific write surfaces or enforceable serialization;
3. reconciling affected surfaces, owned paths, migrations, and conditional evidence.

Then re-sample at least one provider gate producer, one provider consumer, one concurrency-heavy domain mutation, and one cross-cutting rehearsal before approving all 47.
