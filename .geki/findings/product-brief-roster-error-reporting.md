# Focused Review — Roster Error Reporting

- Packet: `.geki/review/spec/product-brief.md-roster-error-reporting.json`
- Verification: passed
- Scope: team attribution, privacy-safe diagnostics, group activation integrity, and batch/group atomicity

## RER-01 — `group_code` cannot reliably identify every failing team

- Severity: High
- Requirement: Every diagnostic must identify either one unambiguous source group block or an explicitly file-level error without relying on a value that may itself be invalid.
- Evidence: Errors are grouped by `group_code` and include team/project identity “when recoverable,” while the report is also expected to identify exactly which team must resubmit. Missing, malformed, blank, conflicting, or duplicated `group_code` is itself a likely validation error.
- Risk: Errors can be unattributed, or rows from two source blocks with the same invalid/duplicate code can be merged into one team report and sent to the wrong group.
- Confidence: High
- Suggested correction: Assign an immutable source-block diagnostic ID before canonical validation and preserve source sheet/range or CSV row-span provenance. Report the submitted code and recoverable team label as untrusted display values. Keep schema/header/file errors in a separate file-level section, and never merge distinct source blocks solely because their invalid codes match.
- Needs user decision: No — error attribution must remain valid when the group key is the defect.

## RER-02 — Error-report access and redaction are not defined per recipient

- Severity: High
- Requirement: A report must disclose only the diagnostics and minimum identifiers authorized for its recipient.
- Evidence: The admin view and downloadable report may contain team/project identity, worksheet and cell addresses, canonical fields, explanations, and corrective actions. The brief says unnecessary personal data is excluded, but does not specify who may download the full multi-group report, whether a prospective leader receives it, or whether raw invalid names, student IDs, emails, and cell values may appear.
- Risk: A leader submission or forwarded report can expose other teams' membership and identity errors; human-readable explanations can accidentally echo sensitive raw values even when proposals are excluded.
- Confidence: High
- Suggested correction: Define an allowlisted report schema with masked identifiers and no raw cell values by default. Give roster administrators a scoped full-batch diagnostic view; generate separate per-group reports for authorized submitters/representatives and a file-level report for unattributable errors. Apply authorization, expiry, retention, download auditing, and revocation to every report artifact.
- Needs user decision: Yes — decide which recipients may access full-batch versus team-scoped diagnostics and for how long.

## RER-03 — The error report is not bound to the exact failed transformation/change set

- Severity: High
- Requirement: Every diagnostic must be traceable to the immutable source and normalization version that produced it.
- Evidence: The Excel transformation manifest and change set are strongly bound, but the error-report section does not require the report to carry the import/change-set ID, raw source hash, canonical output hash, adapter/parser version, base roster revision, or diagnostic revision.
- Risk: A downloaded report can be applied to a different file or a re-normalized workbook whose row/cell coordinates and group attribution have changed, leading users to “fix” the wrong source data.
- Confidence: High
- Suggested correction: Bind each report to the immutable import attempt and transformation manifest. Include non-sensitive identifiers for source hash, worksheet/range, adapter/schema version, base roster revision, diagnostic generation time, and expiry; reject report reuse as approval input.
- Needs user decision: No — this is required for reliable corrective action.

## RER-04 — “No partial activation” does not define the group-blocking error boundary

- Severity: High
- Requirement: Any error affecting a group's membership, identity, leadership, metadata, or intended operation must block every operation for that group.
- Evidence: The brief says no invalid group may be partially activated, but the workflow still displays valid and invalid rows and proposed creates/updates/deactivations. It does not state whether one invalid member row blocks otherwise valid rows, a leader transfer, group metadata updates, and deactivations for the same group.
- Risk: The system can apply valid-looking rows from a group while omitting an invalid member, or update/deactivate authority even though the submitted group roster was never valid as a whole.
- Confidence: High
- Suggested correction: Define group validity on the complete resulting group state. If any row, repeated metadata, identity conflict, exactly-one-leader check, or operation for that group fails, mark all of that group's creates, updates, transfers, and deactivations non-committable and show them as blocked rather than valid operations.
- Needs user decision: No — this is the enforceable meaning of the stated whole-group invariant.

## RER-05 — Invalid source blocks can still cause destructive snapshot omissions

- Severity: High
- Requirement: A failed or unattributable group block must never deactivate a previously valid group by being absent from normalized snapshot output.
- Evidence: Snapshot versus delta import remains open, while normalization may reject hidden content, ambiguous group boundaries, or invalid group codes before producing a canonical group. The brief does not define how a snapshot computes deactivations when source blocks fail normalization.
- Risk: A malformed replacement roster can preserve valid groups but interpret the failed group as omitted, revoking its representative or members despite the fail-closed validation intent.
- Confidence: High
- Suggested correction: If snapshot mode is selected, allow omission-based deactivation only when the entire source has normalized and validated successfully, or require explicit deactivation records independent of absence. Any unattributable or invalid source block must suppress destructive omission processing for the affected batch.
- Needs user decision: Yes — this constraint must shape the unresolved snapshot/delta policy.

## RER-06 — Per-group transactions do not cover cross-group conflicts

- Severity: High
- Requirement: All groups connected by a shared uniqueness or authority conflict must be validated and committed under one deterministic conflict boundary.
- Evidence: The proposed policy choices are whole-batch atomicity or independent all-or-nothing units per group. However, email/student-ID uniqueness, one-person leader limits, duplicate group codes, and transfers can involve two or more groups.
- Risk: Two groups can each appear internally valid but conflict with each other. Independent commits become order-dependent: one group activates and the other fails after both were previewed, or a transfer temporarily assigns one person to multiple groups.
- Confidence: High
- Suggested correction: Build a conflict graph across the complete change set and current roster. Either reject every group in a conflicting component, or commit the entire component atomically with a deterministic resolution already shown in preview. Never label groups independent when they share a constrained identity or external key.
- Needs user decision: No — the selected batch policy must still preserve cross-group invariants.

## RER-07 — The batch policy lacks a complete observable outcome contract

- Severity: High
- Requirement: The selected commit policy must define what is applied, what remains unchanged, and how retry and audit work after any failure.
- Evidence: The brief leaves whole-batch versus independent per-group commit as a PRD decision, but does not require the result to distinguish validation-blocked, conflict-blocked, committed, rolled-back, stale, and retryable groups.
- Risk: Administrators and teams cannot tell which roster revision is authoritative after a partially successful multi-group import, and a retry can duplicate or reverse already committed changes.
- Confidence: High
- Suggested correction: For either policy, define a batch result plus per-group/component statuses, committed roster revision IDs, unchanged prior revisions, rollback guarantees, idempotent retry behavior, notification timing, and separate safe reports for failed groups. Approval preview must state the selected commit policy before confirmation.
- Needs user decision: Yes — choose the whole-batch or per-group/component model, then make its observable outcomes mandatory.
