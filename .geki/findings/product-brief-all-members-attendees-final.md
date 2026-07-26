# Final Stop-Check — All-Members Notification/Attendance

- Packet: `.geki/review/spec/product-brief.md-all-members-attendees-final.json`
- Verification: passed
- Result: Two high-confidence omissions remain beyond the explicit open decisions.

## AMAF-01 — Invitation-version validation and attendee snapshot are not explicitly atomic

- Severity: High
- Requirement: Acceptance must compare the invitation-bound roster revision and create the provisioning attendee snapshot under one concurrency boundary.
- Evidence: The brief requires the revision/count to match at acceptance and says “only then” provisioning snapshots the current roster, but does not state that a roster revision cannot commit between that check and the snapshot.
- Risk: A concurrent roster update can pass the initial comparison and then be included in the snapshot, changing recipients and capacity without the mentor/investor accepting that revision.
- Confidence: High
- Suggested correction: In one transaction or compare-and-swap operation, verify the invitation-bound roster revision, create the immutable attendee snapshot from that exact revision, and transition the invitation/meeting to provisioning. If the revision changes at any point, make the invitation stale and create no provisioning side effects.
- Needs user decision: No — this is required to enforce the already resolved revision binding.

## AMAF-02 — Room capacity does not use the defined provisioning attendee snapshot

- Severity: High
- Requirement: Room capacity must be derived from one immutable attendee/capacity snapshot created before allocation.
- Evidence: Provisioning snapshots every active member plus the mentor/investor before resource allocation, while the lifecycle section calculates capacity from active members “at confirmation” plus “any separately approved required participant.” That extra participant category is absent from the snapshot model.
- Risk: Allocation can use a later roster state or omit an additional required person, producing an undersized room or a Calendar/product attendee set that disagrees with the capacity reservation.
- Confidence: High
- Suggested correction: Define one provisioning snapshot containing all capacity-bearing people, including any supported additional required participant, and compute room capacity only from that snapshot. Replace “at confirmation” with the frozen provisioning revision and remove the undefined participant category unless its approval and notification rules are specified.
- Needs user decision: No — whether invited members are mandatory remains open, but every person counted for capacity must be represented consistently.

## Stop-Check Disposition

Mandatory versus optional attendance, confirmed-meeting roster reconciliation, unresolved-delivery impact, Calendar guest permissions, and non-account lifecycle content remain explicit open decisions and are not duplicated here. Recipient trust states, first-use notice, approved address correction, pre-acceptance revision checks, minimal content, and delivery tracking are represented in the revised artifact. No other qualifying omission was found; residual implementation and policy risk remain.
