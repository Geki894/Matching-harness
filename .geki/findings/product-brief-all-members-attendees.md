# Focused Review — All Active Members as Attendees

- Packet: `.geki/review/spec/product-brief.md-all-members-attendees.json`
- Verification: passed
- Scope: privacy/consent, external delivery, room capacity, roster changes, confidentiality, and lifecycle notifications

## AMA-01 — Roster approval is treated as authority to contact without a notice/objection contract

- Severity: High
- Requirement: Every non-account member must receive a clear privacy/communication notice and a correction or objection path before their roster email is repeatedly used for meetings.
- Evidence: An administrator-approved roster is declared sufficient authority to send Calendar/Meet details to all active members, including external addresses, and the leader cannot exclude an active member from a booking. No member consent, notice, correction, or objection process is defined.
- Risk: A stale, personal, shared, or unwilling recipient can receive recurring startup/mentor meeting information and cannot stop it without being removed from the official group roster.
- Confidence: High
- Suggested correction: Define the institutional basis for roster-driven transactional contact, send a minimal first-use notice, expose a non-account correction/report-abuse path, and distinguish stopping delivery from changing academic group membership. Keep the policy auditable for external addresses.
- Needs user decision: Yes — decide whether members may opt out of delivery while remaining active roster members or whether the institution treats these messages as mandatory course communications.

## AMA-02 — Calendar guest visibility can disclose every member email to external participants

- Severity: High
- Requirement: Automatic attendance must not implicitly expose the roster's email addresses or permit guest actions beyond the product's authority model.
- Evidence: Every active member plus the mentor/investor is added as an explicit Calendar attendee. The brief does not state whether guests can see one another, invite others, modify the event, or expose external/FPT addresses across the demand and supply sides.
- Risk: Team membership and personal email addresses can be disclosed to mentors, investors, and other external recipients; a non-leader guest may also change or redistribute an event despite having no application authority.
- Confidence: High
- Suggested correction: Make guest-list visibility and guest permissions a tested provisioning invariant. Hide attendee identities where the Calendar platform permits; otherwise disclose the limitation before confirmation or use a delivery design that does not expose the full list. Disable guest modification/invitation capabilities unless explicitly required.
- Needs user decision: Yes — confirm the acceptable attendee-visibility and guest-permission policy in the target Workspace tenant.

## AMA-03 — The attendee snapshot occurs too late for room allocation

- Severity: High
- Requirement: The attendee set and roster revision must be frozen before the system chooses and reserves a room.
- Evidence: Attendees are snapshotted “at confirmation” and room capacity equals active members “at confirmation,” but `confirmed` is defined as successful provisioning, which already requires the room reservation.
- Risk: Room selection is circular or races a roster change: the allocator can reserve against one member count and confirm against another, producing an undersized room or an unexplained provisioning failure.
- Confidence: High
- Suggested correction: Freeze the authoritative roster revision and attendee snapshot atomically when acceptance enters `provisioning`. Allocate the room from that frozen count, then confirm only if the reservation succeeds. Any relevant roster change before commit must make provisioning stale and require a new snapshot.
- Needs user decision: No — capacity must be known before reservation.

## AMA-04 — Pending invitations can change participant scope without candidate agreement

- Severity: High
- Requirement: The mentor/investor must know the participant set or count they are accepting, and material roster changes must not silently alter it.
- Evidence: All active members automatically attend, but the candidate invitation model does not snapshot or display roster revision, attendee count, or identities before acceptance. Only the later meeting confirmation snapshots attendees.
- Risk: A candidate can accept a meeting expecting a small group and be scheduled with a materially larger or different group after a roster update.
- Confidence: High
- Suggested correction: Bind the invitation to a roster revision and at least the participant count, with the privacy-appropriate identity summary. If active membership changes materially before acceptance/provisioning, mark the invitation stale or require explicit re-acceptance under a defined threshold.
- Needs user decision: Yes — decide whether any membership change or only a count/identity change above a threshold requires re-acceptance.

## AMA-05 — Delivery failure has no effect on meeting readiness for non-account members

- Severity: High
- Requirement: The product must define what confirmation means when one or more mandatory attendees cannot receive the invitation.
- Evidence: Bounces and delivery failures are visible to the leader and administrator, but other members have no application accounts and therefore cannot use the stated in-application notification fallback. The source of authoritative bounce/delivery status and required remediation are not defined.
- Risk: A meeting can be reported confirmed while mandatory attendees have no usable time, location, or Meet link, and operators may assume Calendar creation proves delivery.
- Confidence: High
- Suggested correction: Track delivery per snapshotted attendee with states such as queued, sent, provider-rejected, bounced, and unresolved. Validate which signals the Calendar/email providers actually expose, provide an administrator/leader correction-and-resend path, and define whether unresolved mandatory recipients block confirmation or create a visible degraded-confirmation state.
- Needs user decision: Yes — decide the delivery threshold for confirmation and the fallback channel for non-account members.

## AMA-06 — Roster changes after confirmation have no complete reconciliation invariant

- Severity: High
- Requirement: A confirmed meeting must preserve an auditable attendee snapshot until an authorized reconciliation explicitly changes Calendar attendees and room capacity together.
- Evidence: Later roster changes never silently mutate a confirmed meeting, but the treatment of already-confirmed future meetings is left open. The new all-members policy says removal from future meetings requires a roster revision, without defining whether newly active members are added or inactive members are removed from existing meetings.
- Risk: Calendar recipients, room capacity, and the product's attendee record can diverge; removed members may retain links, while new members may be considered mandatory but never invited.
- Confidence: High
- Suggested correction: Define an explicit reconciliation operation with source and target attendee snapshots, authorization, re-capacity check, Calendar update, link revocation where possible, failure rollback/forward-fix, notifications, and audit. Do not change the authoritative meeting attendee set unless all required side effects reach a defined consistent outcome.
- Needs user decision: Yes — decide whether confirmed meetings preserve their original roster or track approved membership changes.

## AMA-07 — Calendar RSVP and external edits have no domain meaning

- Severity: High
- Requirement: Non-leader attendee responses must not accidentally exercise leader authority or create ambiguous attendance state.
- Evidence: All roster members become Calendar attendees and can potentially accept or decline, while only the leader has application authority and the product database remains authoritative. The brief does not say whether member RSVP, decline, deletion, or forwarding affects meeting confirmation, room capacity, notifications, or no-show recording.
- Risk: A member decline can be ignored even though attendance is mandatory, or an external Calendar action can be mistaken for an authorized cancellation/reschedule.
- Confidence: High
- Suggested correction: Define Calendar responses as non-authoritative delivery/intent signals unless an explicit product rule consumes them. Only authorized product actions may cancel, reschedule, or change the attendee snapshot. Surface declines to the leader without silently reallocating capacity or changing lifecycle state.
- Needs user decision: Yes — decide whether individual member declines are allowed and whether they change the all-members attendance policy.

## AMA-08 — Cancellation and outcome notifications lack a confidentiality-safe content matrix

- Severity: High
- Requirement: Each lifecycle notification must define recipients and a minimum data payload appropriate to non-account members.
- Evidence: Every active member is a notification recipient, while cancellation reasons, no-show information, meeting notes, and outcome summaries can contain sensitive data and their visibility remains open. Non-account members cannot follow an authenticated in-app link to enforce fine-grained access.
- Risk: Raw cancellation reasons, attendance disputes, proposal information, investor feedback, or meeting notes can be emailed to every roster address and persist outside product access controls.
- Confidence: High
- Suggested correction: Create a notification matrix for invitation, confirmation, provisioning failure, reminder, reschedule, cancellation, no-show, and completion. Email only minimal logistical/status content; never include proposal files/links, meeting notes, outcome details, or unrestricted cancellation reasons unless a separate visibility decision explicitly authorizes that recipient and secure delivery method.
- Needs user decision: Yes — decide which post-meeting and cancellation information, if any, non-account members may receive beyond a generic status notice.
