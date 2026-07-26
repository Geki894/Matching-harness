# Roster Component-Commit Rerun

- Packet: `.geki/review/spec/product-brief.md-roster-component-commit-rerun.json`
- Verification: passed
- Result: Two high-confidence omissions remain beyond explicit or deferred decisions.

## RCCR-01 — `retryable` conflates component outcome with retry disposition

- Severity: High
- Requirement: The component ledger must distinguish the immutable result of an execution attempt from whether and how another attempt may be made.
- Evidence: The final result lists `validation-blocked`, `conflict-blocked`, `committed`, `rolled-back`, `stale`, and `retryable` as peer component statuses, while the component transaction writes a “terminal execution ledger.” A rolled-back, stale, or blocked attempt may also be retryable, so these values are not mutually exclusive.
- Risk: An implementation can treat `retryable` as a terminal outcome and lose the failure cause, or treat a terminal ledger entry as preventing a permitted retry. Idempotency behavior then differs across clients and workers.
- Confidence: High
- Suggested correction: Model `attempt_outcome` separately from `retry_disposition`. Keep immutable outcomes such as `committed`, `validation-blocked`, `conflict-blocked`, `rolled-back`, and `stale`; add a separate value such as `not_retryable`, `retry_same_component`, or `requires_new_preview`. Give every attempt its own ID while preserving the stable component execution identity and committed deduplication rule.
- Needs user decision: No — this is needed to make the stated ledger and retry semantics coherent.

## RCCR-02 — Failed, stale, and blocked confirmation attempts lack an explicit audit contract

- Severity: High
- Requirement: Every approval and confirmation attempt must be auditable even when no authoritative roster revision commits.
- Evidence: A committed component atomically writes an append-only commit audit, but the revised component rules do not require audit events for approval, stale confirmation, validation/conflict blocking, transaction rollback, or administrator retry. Those cases produce batch statuses but no stated append-only audit record.
- Risk: Repeated or suspicious attempts to transfer authority, resolve conflicts, or confirm stale rosters can leave no durable investigator trail because the authoritative component transaction never committed.
- Confidence: High
- Suggested correction: Record immutable attempt-level audit events for preview approval, confirmation start, stale rejection, validation/conflict blocking, rollback, retry, and final batch result. Correlate them with change-set, graph, component, attempt, actor, and prior-revision IDs; keep them separate from commit audits so failed attempts never appear as authoritative revisions.
- Needs user decision: No — retention and investigator access remain open, but the existence and correlation of security-relevant audit events are required.

## Rerun Disposition

The integrated artifact binds the deterministic graph, protects out-of-batch anchors, invalidates the whole change set when dependencies become stale, preserves prior revisions, assigns per-component execution identity, and atomically persists committed authority, audit, and notification intent. No other qualifying omission was found in the focused area; explicit/deferred product decisions and implementation risk remain.
