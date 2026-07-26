# Architecture — Data Integrity/Concurrency Stop Recheck

- Artifact: `_bmad-output/architecture.md`
- Artifact SHA-256: `69175232f853b87d8279e1af5443f4c56484d907c329e2c2677b7648bcfadb25`
- Packet: `.geki/review/spec/architecture.md-data-integrity-concurrency-stop.json`
- Packet hash: `37288b4647f7cc6f93b3b8ff9249072b8d2ebd9cdb0028f7c4168dd97cf4089c`
- Scope: stop recheck of the previously reported data-integrity, concurrency, migration, rollback/forward-fix, and idempotency findings.

## Result: PASS

No material unresolved finding remains in the reviewed scope.

### Provider causal ordering

- Every external resource now has a monotonic operation sequence; only the next unsuperseded operation with a satisfied predecessor may be claimed.
- Worker revalidates current resource state/generation before the provider call, uses provider ETag/revision where available, and requires orphan compensation for late side effects.
- Evidence: lines 518–529.

### Ambiguous email delivery

- The delivery ledger distinguishes reserved, dispatching, accepted, delivered/bounced, ambiguous, and terminal failure.
- Invitation deadline starts only on provider acceptance. Ambiguous acceptance is not blindly retried; it is reconciled and then routed to bounded Admin resolution, with late links carrying no authority.
- Evidence: lines 531–536.

### API idempotency reservation

- Idempotency has a concrete unique key, atomic `in_progress` reservation, canonical body binding, execution ID, stable async result, exact replay/conflict behavior, lease-based abandoned recovery, and bounded retention.
- Evidence: lines 510–516.

### Constraint and lock ownership

- The Architecture now defines a global lock order and maps Leader, invitation, transfer, appeal, feedback, session, selection, resource, meeting-lineage, and last-Owner invariants to concrete constraints/locks/CAS.
- Every constraint maps to a stable conflict code and race test.
- Evidence: lines 491–508.

### Import component revisioning

- Components touching one group serialize under the group revision lock.
- Each successful component advances/rebases remaining work, while a component execution ledger makes retry skip the exact committed hash/result.
- Evidence: lines 648–654.

### Migration compatibility and recovery

- Shared data now has an explicit preservation boundary.
- Deployments use expand, resumable backfill, compatible web/worker switch, and contract phases; migrations declare compatibility/forward-fix semantics, workers drain, and a verified encrypted snapshot/restore precedes shared-environment migration.
- Evidence: lines 656–663.

### Retention and cleanup CAS

- `retention_targets` now carries anchor, retention version, holds, cleanup state, and execution identity.
- Cleanup compare-and-sets lifecycle plus retention version; reopen/appeal/supersession advances the version before deletion, and tombstones exclude deleted sensitive content.
- Evidence: lines 617–635.

## Residual risk

This PASS is limited to the prior data-integrity/concurrency findings. Story-level schemas, migrations, RPCs, provider adapters, and concurrent tests must still implement these binding contracts exactly; this result does not establish global security, provider feasibility, cost, UX, or operational readiness.
