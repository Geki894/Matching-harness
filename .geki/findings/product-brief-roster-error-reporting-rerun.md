# Roster Error Reporting Rerun

- Packet: `.geki/review/spec/product-brief.md-roster-error-reporting-rerun.json`
- Verification: passed
- Result: Two high-confidence contradictions remain beyond the explicit open decisions.

## RERR-01 — The primary report grouping still relies on untrusted `group_code`

- Severity: High
- Requirement: Diagnostic grouping must use the immutable source-block diagnostic ID; `group_code` may only be an untrusted display/lookup attribute.
- Evidence: The original reporting paragraph still says validation errors are grouped by `group_code` and that the report identifies exactly which team must resubmit. The integrated rule later says missing, duplicate, or malformed codes never merge source blocks and file/schema errors may be only file-level.
- Risk: Implementations can follow the earlier grouping rule, merge duplicate-code blocks, or falsely assign an unattributable error to a team despite the safer source-block model.
- Confidence: High
- Suggested correction: Replace the earlier statement with one rule: diagnostics are grouped by immutable source-block ID, annotated with recoverable untrusted group/team labels, and optionally correlated to an existing `group_id` only after unambiguous validation. State that file-level errors may require the uploader—not a particular team—to resubmit.
- Needs user decision: No — this removes an internal contradiction and preserves the integrated safety model.

## RERR-02 — The named commit options conflict with conflict-component atomicity

- Severity: High
- Requirement: The partial-success unit must be an independent conflict component, which may contain one or multiple groups.
- Evidence: The brief still presents “independent all-or-nothing units per group,” and open question 26 refers to row-level partial success. The integrated rule later requires groups connected by uniqueness or authority conflicts to be rejected or committed atomically as one component.
- Risk: A downstream implementation can choose the literal per-group/row-level option and split a conflict component, making authority assignment order-dependent despite the later invariant.
- Confidence: High
- Suggested correction: Rename the policy choice to either whole-batch atomicity or partial success by independent conflict component, where an isolated group is a one-group component. Remove row-level partial success from the open question and state that no policy may split a group or connected component.
- Needs user decision: No — the user still chooses whole-batch versus component-level success, but the invalid row/per-group interpretation must not remain an option.

## Rerun Disposition

Full-batch diagnostic access and report retention remain an explicit user decision and are not duplicated here. Source-block attribution, masked team reports, report/change-set binding, whole-group blocking, snapshot omission protection, conflict-graph enforcement, and observable batch results are represented in the revised artifact. No other qualifying omission was found; residual implementation and policy risk remain.
