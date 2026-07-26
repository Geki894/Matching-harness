# Architecture review integration

- Artifact: `_bmad-output/architecture.md`
- Source findings:
  - `.geki/findings/architecture-data-integrity-concurrency.md`
  - `.geki/findings/architecture-security-identity-privacy.md`
  - `.geki/findings/architecture-feasibility-cost-provider.md`
  - `.geki/findings/architecture-simplicity-testability-observability.md`

## Accepted

- Protected reads now use database-authorized projection RPCs; service-role ad-hoc reads are forbidden.
- One authoritative DB clock and test-only isolated clock contract.
- Explicit constraint/lock matrix, atomic idempotency reservation and retention.
- Provider causal ordering, ambiguous outcome handling and executable adapter contracts.
- Authenticated/fresh Cron invocation, worker fairness/budgets and dead-letter replay lifecycle.
- Correlation envelope, measurable signals/thresholds and stale-telemetry behavior.
- Shared database rate limiter with 24-hour pseudonymous IP buckets.
- Wrong-recipient Calendar/Meet containment by attendee removal and resource recreation.
- Atomic Owner bootstrap/recovery trust root with exact configured operator.
- Audit role separation, retention-version CAS and cleanup ledger.
- Versioned OAuth AES-GCM envelope and key rotation.
- Serialized per-group import merge protocol, bounded archive parsing and deployed XLSX spike.
- Expand/backfill/switch/contract migration protocol and shared-rehearsal data preservation.
- Physical vertical slices, pinned Edge runtime and contract tests.
- Numeric live-egress cohort/mail reserve and provider result semantics.
- Supabase Send Email Hook with exact reservation nonce, server-only Auth surface and negative direct-`/otp` test.
- Hourly Auth-mail/rehearsal mapping plus mandatory bounce webhook/provider-receipt polling.

## Integrator classification of reviewer decisions

The following were classified as safe architecture defaults rather than unresolved product choices:

1. Hold ambiguous email for reconciliation/manual resolution instead of blind duplicate retry.
2. Serialize import components per affected group for the course.
3. Preserve mutable data after the first shared rehearsal; allow reset only before it.
4. Retain pseudonymous limiter IP keys for 24 hours and avoid IP-only sanctions.
5. Recreate/fence Meet resources when wrong-recipient access cannot be disproved.
6. Use no hosted preview in the one-project course BOM.
7. Keep XLSX as a required gate; do not silently degrade the approved scope to CSV-only.

These choices do not change the approved product behavior, cost ceiling or user authority. Institutional policy choices remain explicitly blocked at handoff.
