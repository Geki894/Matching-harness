# Story Contract final re-sample — security/provider readiness

## Review binding

| Story | Packet hash | Artifact SHA-256 |
|---|---|---|
| S01.6 | `9453184504584666c7b4fa382c11a669d3c0401d774d8595f02dec268b5de178` | `aa9c60715fccd62df1af0fae85e156583b0c138a56c2ae626deaf5e755481a02` |
| S03.2 | `b1af588b18e325e524b1c7c956fb61fa552c20106611b082857168333bbc1477` | `a8215799d26ca4a45b5c50329c77514778a59a7c2ff835efe7ee1b40c87b1512` |
| S03.8 | `56a6f483b5db8a47e30c3bb034577f6d34112ddebbd62ca207aec58830907c90` | `332779b3d28589984c7f2be2e606ad276ddb9b0723f88ad3ec53c8279980cd7a` |
| S06.5 | `8350764c94fd991177c4aa26dde65d6ea5c31416662a9c3c293da1f9263f1d97` | `c21797bea20a24b3e7b829c6a6debb10032861e1296ab99e659a485e9b91b1e7` |
| S01.2 | `d09ec5308dc344a68e15e48edfdfaecba8b885fa66c33af22a6834e740256070` | `bebd5dcbebc415f979c2fedf511de19fd5edf1667e18c1583010823527abfad4` |

- **Lens:** `contract-security-final`
- **Stable master SHA-256:** `108ce7be10b74ffea534fc9e7488e0311d02596dce0e628a9a644f8a67ff2e5b`
- **Overall result for approving all 47 drafts:** **FAIL**
- **Material result:** regeneration substantially improved the four risk contracts, but the foundation control exposes a generator classification defect and schema ownership still overlaps across dependency boundaries.

## Per-Story results

| Story | Result | Assessment |
|---|---|---|
| S01.6 — trust-root lifecycle | **FAIL** | Security scenarios are now executable and migration/file ownership is precise, but it re-declares `role_assignments` and `authority_epochs` already owned by foundation S01.2. |
| S03.2 — live-mail gate | **FAIL** | Gate-result evidence and outcome computation are much stronger, but it claims the upstream quota schema and leaves the receipt/poll freshness threshold undefined even though that check controls `mail-pass`. |
| S03.8 — wrong-recipient containment | **FAIL** | Revocation proof, fencing, replacement confirmation, residual state, and stale-generation behavior are now testable; however, it claims `meeting_resources` and `recipient_delivery_ledger` that its upstream provider/delivery Stories hand off to it. |
| S06.5 — sanction projection containment | **PASS** | It defines the frozen sanction/resource snapshot, per-resource terminal/residual states, lift/retry races, dedicated schema, exact paths, and all three migration predecessors without reopening domain authority. |
| S01.2 — foundation control | **FAIL** | The generic generator turns test/policy criteria into fictional mutation commands and applies irrelevant mutation/deadline/provider-fault assertions, so the resulting foundation contract is not an executable oracle. |

## SC-FINAL-01 — The generic scenario generator does not classify command, query, policy, and test-only criteria

- **Severity:** High
- **Requirement:** Generated acceptance must model the actual kind of criterion; it must not fabricate a mutation command or irrelevant error/fault behavior for a query authorization rule, schema invariant, or negative policy test.
- **Evidence:** S01.2 AC2 says command `app.s01_2.ac2.v1` executes “positive/negative cross-context query RPC tests,” making the test description itself a command. AC4 similarly invents a command to perform “service-role raw domain read bị policy/test chặn.” All four ACs use the same broad actor set (`account holder, Admin, Owner hoặc Deployment Operator`), idempotency/version/deadline mutation result, and the test matrix adds provider-fault rollback/compensation even though S01.2 has no provider side effect. AC1 also leaves the actual idle/absolute deadlines and deterministic oldest-session eviction oracle unspecified.
- **Risk:** A generated contract can authorize roles that should only be negative-test actors, create APIs that do not correspond to product behavior, and require meaningless deadline/provider tests while failing to specify the real query/RLS/session invariant. Because S01.2 is the foundation control rather than a hand-tuned risk Story, the same template can silently corrupt many of the 47 drafts.
- **Recommendation:** Make the generator classify every source criterion as `command`, `query`, `invariant`, `policy-negative`, `provider-effect`, or `test-only`. Generate only applicable actor, idempotency, version, clock, race, and provider facets. For S01.2, specify actual session creation/validation/revocation commands, scoped query RPC projections, RLS/service-role negative probes, exact idle/absolute/max-three values, and deterministic eviction assertions; do not expose “run a test” commands.
- **User decision required:** No.
- **Confidence:** High

## SC-FINAL-02 — File paths are isolated, but schema-object ownership still overlaps upstream contracts

- **Severity:** High
- **Requirement:** A schema object must have one authoritative Story owner; downstream Stories may consume it or add separately named functions/projections, but must not re-declare ownership of upstream tables.
- **Evidence:** S01.2 owns `role_assignments` and `authority_epochs`; S01.6 also lists both as owned even though it consumes the identity foundation. S03.2 forbids reimplementing S01.8 private schema but claims `provider_quota_buckets`, while its purpose is to certify the quota foundation. S03.8 consumes S03.7/provider handoff but claims `meeting_resources` and `recipient_delivery_ledger`, the exact shared projections it is meant to fence/reconcile. The regenerated file paths and multi-parent migration lists are otherwise non-overlapping.
- **Risk:** Separate migrations can both create/alter or assume authority over the same table, defeating `owned_paths`, additive shared-contract rules, and parallel module sync. An agent may change foundation columns/RLS for a local Story without coordinating consumers, producing migration conflicts or security drift.
- **Recommendation:** Derive `owned_schema_objects` from the Story that introduces each object and generate `consumed_schema_objects` separately. S01.6 should own invitation/transfer commands or dedicated functions, not foundation role/epoch tables; S03.2 should consume quota buckets and own only gate/evidence-specific objects; S03.8 should consume meeting/delivery projections and own only containment incidents/state or separately named containment tables/functions. Add a global generation check that rejects duplicate schema owners across all 47 contracts.
- **User decision required:** No.
- **Confidence:** High

## SC-FINAL-03 — `mail-pass` still depends on an undefined freshness oracle

- **Severity:** High
- **Requirement:** Every mandatory check that controls a live-egress gate outcome must have an exact threshold and observable computation in the Story Contract.
- **Evidence:** S03.2 AC3 records bounce/poll freshness and computes `mail-pass` only when every mandatory check passes; AC4 says stale receipt prevents `mail-pass`. Neither AC nor the required test matrix defines how many minutes constitute stale, which clock is authoritative, or whether webhook and polling freshness are combined or evaluated independently.
- **Risk:** Two implementations can classify the same delivery telemetry differently and still satisfy the prose. A lenient or missing threshold can emit `mail-pass` and arm live mail while the mandatory bounce channel is no longer healthy.
- **Recommendation:** Bind freshness to the authoritative database clock and specify the exact maximum age for webhook and polling evidence, the evaluation window, source priority, and failure result. Add boundary tests immediately before/at/after the threshold and require the computed check record in `integration_gate_result`.
- **User decision required:** No.
- **Confidence:** High

## Approval consequence

Do not bulk-approve the 47 drafts yet. Preserve the improved high-risk scenario and migration generation, fix criterion classification and unique schema ownership globally, make gate thresholds exact, regenerate the full set, and re-sample at least one foundation query/policy Story plus the four risk classes before approval.
