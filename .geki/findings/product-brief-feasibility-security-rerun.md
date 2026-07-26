# Product Brief Feasibility/Security Rerun

- Artifact: `_bmad-output/product-brief.md`
- Packet: `.geki/review/spec/product-brief.md-feasibility-security-rerun.json`
- Packet verification: passed
- Result: four high-confidence omissions remain beyond the explicitly listed open decisions.

## RFS-01 — Google authorization and organizer continuity still lack a deployable contract

- Severity: high
- Requirement: The production handoff needs one authorized Calendar/Meet integration model, including OAuth actor, scopes, tenant-admin approval, token/credential custody and rotation, organizer licensing, revocation recovery, and the supported API operations.
- Evidence: The revision requires a dedicated institution-controlled organizer and target-tenant validation, but it does not identify the authorization model or list university approval of OAuth/delegation as an open decision. Reconfiguring the organizer is explicitly limited to future provisioning.
- Risk: A prototype may work under a student's interactive consent but remain undeployable in the university tenant, or stop when consent, credentials, licensing, or account status changes.
- Confidence: high
- Suggested correction: Add an explicit open decision and architecture gate for the approved OAuth/delegation model, required scopes and license, admin owner, secret/token lifecycle, quota, revocation recovery, and tested Calendar/Meet capability matrix.
- User decision required: yes — the university must confirm what Workspace administrative support and authorization model it will permit.

## RFS-02 — Calendar guest permissions and Meet artifact custody are not included in the policy decision

- Severity: high
- Requirement: The generated event/space security policy must cover attendee invitation and modification rights, guest-list visibility, link forwarding/reuse, artifact ownership, authorized viewers, retention, deletion, and incident revocation.
- Evidence: The artifact adds attendees and requires validation of ownership and event artifacts. Open Question 13 covers recording, transcription, admission, and host policy, but omits Calendar guest permissions and the custody/access lifecycle of generated artifacts.
- Risk: Attendees may be able to invite unintended users or expose the roster, while recordings, transcripts, chat, or attendance artifacts may accumulate under the central organizer without enforceable cross-team separation or deletion.
- Confidence: high
- Suggested correction: Expand Open Question 13 and its downstream acceptance criteria to include Calendar guest controls and complete Meet artifact ownership, access, retention, deletion, and revocation behavior. Default generated artifacts off until that policy is enforceable.
- User decision required: yes — the university must choose attendee permissions and artifact retention/access policy.

## RFS-03 — Auditability remains scoped but undefined outside proposal access

- Severity: high
- Requirement: Security-sensitive actions and Google side effects need a defined audit boundary, safe event content, protected retention, and an operator investigation role.
- Evidence: “Administrative configuration and auditability” remains in scope, and proposal access has explicit audit events. No equivalent audit requirement covers authentication/authorization failures, organizer/configuration changes, booking transitions, resource conflicts, notes, Google provisioning/reconciliation, or operator recovery.
- Risk: The university cannot reconstruct unauthorized access, conflicting reservations, state changes, or external provisioning failures. Conversely, unconstrained diagnostic logs may leak OAuth tokens, signed proposal URLs, Meet links, notes, or attendee data.
- Confidence: high
- Suggested correction: Add a PRD requirement for append-only, correlated audit events across the listed security and lifecycle actions, with sensitive-field redaction, retention, access control, alerting, and operator runbooks. Add audit retention and investigator ownership to the open decisions.
- User decision required: yes — audit retention and the authorized investigator role require university policy.

## RFS-04 — Slot versions still lack a canonical time-zone contract

- Severity: medium
- Requirement: Availability, slot snapshots, resource conflicts, and Calendar events must resolve to unambiguous instants using a named time zone.
- Evidence: The revision adds immutable slot-version identities and snapshots but never defines a canonical time zone or whether users may operate outside it. No open question covers time-zone policy.
- Risk: A structurally valid slot can create a Calendar event at the wrong instant or compare availability incorrectly when a participant, server, or Google account uses a different time zone.
- Confidence: high
- Suggested correction: Store an IANA time-zone identifier with schedule definitions and materialize start/end instants in each invitation and meeting snapshot. Add an open decision on whether the course version is fixed to the university time zone or supports participant-local display/conversion.
- User decision required: yes — the supported time-zone model must be selected.
