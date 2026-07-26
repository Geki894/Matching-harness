# All-Members Notification/Attendance Rerun

- Packet: `.geki/review/spec/product-brief.md-all-members-attendees-rerun.json`
- Verification: passed
- Result: Four high-confidence omissions remain beyond the explicit open decisions.

## AMAR-01 — Non-account recipients still lack a first-use privacy and correction notice

- Severity: High
- Requirement: Roster-driven contact must provide every non-account recipient with source transparency and a safe way to report an incorrect or misused address.
- Evidence: The brief resolves that an approved roster is sufficient to send invitations, including to external addresses, but defines no first-use notice explaining why the person was contacted, which group supplied the address, or how to report a stale/shared/wrong mailbox without application access.
- Risk: An unintended recipient can continue receiving project and meeting metadata and has no channel to correct the record except through a leader they may not know.
- Confidence: High
- Suggested correction: Add a minimal first-use notice and a signed, non-enumerating correction/report-abuse path that does not expose roster data or grant application authority. Route corrections into the approved roster-change workflow and audit the resolution.
- Needs user decision: No — the institutional contact basis is resolved, but transparency and misdelivery correction remain necessary safeguards.

## AMAR-02 — “Verified attendee email” contradicts the resolved roster-email policy

- Severity: High
- Requirement: The delivery eligibility predicate must distinguish mailbox-verified addresses from administrator-approved roster addresses.
- Evidence: Authentication still says the organizer invites “verified attendee email addresses,” while the revised policy explicitly permits `official_roster` external addresses that may not be mailbox-verified.
- Risk: One implementation can exclude valid roster members because their mailboxes are unverified, while another can incorrectly label roster approval as mailbox verification, obscuring delivery and privacy risk.
- Confidence: High
- Suggested correction: Replace the generic phrase with an explicit predicate: the leader/mentor/investor uses an account-verified address, while non-account members use an approved active roster address whose trust state is preserved and shown. Never promote `official_roster` to `mailbox_verified` without proof.
- Needs user decision: No — this aligns two already stated policies.

## AMAR-03 — Acceptance does not enforce the invitation-bound roster revision

- Severity: High
- Requirement: Provisioning must use the same roster revision and participant count the mentor/investor accepted, or require a new acceptance.
- Evidence: Candidate invitations bind a roster revision and participant count, but acceptance enters provisioning by freezing the then-authoritative roster. The brief does not require those revisions/counts to match.
- Risk: A roster update between invitation and acceptance can silently add or remove recipients, change room capacity, and schedule a participant scope different from what the candidate reviewed.
- Confidence: High
- Suggested correction: At acceptance, compare the invitation-bound revision/count with the current authoritative roster. On any participant-affecting mismatch, mark the invitation stale and issue a revised proposal; do not snapshot the newer roster under the old acceptance.
- Needs user decision: No — binding has no protective value unless it is enforced.

## AMAR-04 — The correction-and-resend workflow can bypass roster approval

- Severity: High
- Requirement: Correcting a non-account member's delivery address must not alter the approved roster or invite a new address without the required authorization.
- Evidence: Delivery failures are visible to the leader and administrator and both receive a “correction-and-resend workflow,” while roster membership and external-address authority come from an administrator-approved roster. The workflow does not distinguish resending to the same address from replacing it.
- Risk: A leader can potentially substitute an arbitrary email after a bounce and send confidential meeting details to a person who was never present in the approved roster.
- Confidence: High
- Suggested correction: Permit the leader to retry only the immutable snapshotted address. Any address replacement must create an audited roster correction requiring the configured administrator approval and then follow the explicit pre/post-confirmation reconciliation policy before new delivery.
- Needs user decision: No — address replacement changes the approved recipient identity and cannot be treated as a delivery retry.

## Rerun Disposition

Mandatory versus optional attendance, post-confirmation roster reconciliation, unresolved-delivery impact, Calendar guest visibility/permissions, and non-account cancellation/completion content are explicit open decisions and are not duplicated here. The attendee snapshot timing, minimal sensitive-content rule, delivery states, and non-authoritative RSVP behavior are represented in the revised artifact. No other qualifying omission was found; residual implementation and policy risk remain.
