# Representative/CSV Authorization Rerun

- Packet: `.geki/review/spec/product-brief.md-representative-csv-authorization-rerun.json`
- Verification: passed
- Result: Two high-confidence omissions remain beyond the explicit open decisions.

## RCRA-01 — CSV rows cannot identify a group across a `group_code` correction

- Severity: High
- Requirement: An import must distinguish creation of a new group from correction of an existing group's external code.
- Evidence: Group-owned data uses immutable internal `group_id`, but the CSV exposes only `group_code` as the group key. The brief prohibits code reuse but does not make the code immutable or provide `group_id`, a prior code, or an explicit correction operation.
- Risk: Correcting a typo can be interpreted as a new group. A delta import can leave both groups active; a snapshot import can deactivate the old group and create a new one, severing requests, proposals, invitations, and meetings from the roster entry.
- Confidence: High
- Suggested correction: Either declare `group_code` immutable for the MVP, or include a non-editable internal group identifier in exported update templates and model code correction as a separate audited operation. Never infer a rename from row omission plus a new code.
- Needs user decision: Yes — choose immutable codes or an explicit correction workflow. This choice is not in the current open-question list.

## RCRA-02 — One `status` field conflates group and representative-assignment lifecycle

- Severity: High
- Requirement: CSV operations must state whether they change the group itself or only its current representative assignment.
- Evidence: The template has one generic `status`, while the domain separately requires representative suspension, withdrawal, transfer, and group dissolution. No allowed values or entity ownership for `status` is defined.
- Risk: An “inactive” row can ambiguously dissolve the group, revoke its representative while preserving the group, or merely prevent future imports. Those outcomes have different effects on pending work, proposals, meetings, and the ability to assign a replacement.
- Confidence: High
- Suggested correction: Separate immutable group state from representative-assignment action/state—for example, `group_status` plus an explicit assignment operation—or restrict CSV to one of those concerns and route the other through a dedicated audited workflow. Define allowed transitions and reject ambiguous values.
- Needs user decision: Yes — decide which group and assignment lifecycle operations the CSV is authorized to perform. This is distinct from the open snapshot/delta and batch-atomicity choices.

## Rerun Disposition

The remaining listed choices about import mode, batch commit policy, identity evidence and collision recovery, transfer/meeting continuity, attendee handling, and second-administrator review are explicit open decisions and are not duplicated here. No other qualifying omission was found in the revised focused areas; this does not remove residual implementation or policy risk.
