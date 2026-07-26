# Product Brief Review — Feasibility and Security

- Artifact: `_bmad-output/product-brief.md`
- Packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet verification: passed
- Lens: feasibility-security
- Review date: 2026-07-24

## FS-01 — A personal student account is not a safe organizer boundary

- Severity: critical
- Requirement: Online meetings need a durable, institution-controlled organizer identity with a defined owner, license, credential lifecycle, recovery path, and successor procedure.
- Evidence: The brief says the system uses a central `system organizer`, but permits the course prototype to use “the student's university-provided account.” It also leaves account departure and meeting ownership unresolved.
- Risk: One student's suspension, graduation, password reset, consent revocation, license change, or compromised account can stop all meeting creation and expose or orphan events and Meet artifacts across unrelated teams. Replacing the address through deployment configuration does not transfer existing event ownership, credentials, or artifacts.
- Confidence: high
- Suggested correction: Make a dedicated, least-privileged institution-controlled Workspace identity the default even for the prototype. Specify licensing, account custodian, credential storage/rotation, revocation handling, continuity for existing events, and a tested organizer migration/recovery procedure. If a personal account must be used temporarily, explicitly constrain it to disposable demo data and prohibit confidential proposals and persistent meeting artifacts.
- User decision required: yes — decide whether the university will provision a dedicated Workspace organizer for the course version or explicitly accept a disposable, non-production student-account prototype.

## FS-02 — The Google authorization and API capability path is unspecified

- Severity: high
- Requirement: Architecture approval needs one executable Google integration model, including OAuth actor, approved scopes, consent/admin approval, token custody, license prerequisites, and the exact Calendar/Meet operations the chosen APIs support.
- Evidence: The brief commits to creating Calendar events and Meet links and mentions API quota, but does not choose between user-delegated OAuth, a service identity with Workspace delegation, or another handoff. It also does not state who can authorize the integration or which Meet controls can actually be set by API.
- Risk: The team can implement a flow that works under a developer's consent but cannot be deployed under university Workspace policy. Missing admin approval, incompatible licensing, revoked refresh tokens, or unsupported host/co-host configuration would make the committed online workflow infeasible.
- Confidence: high
- Suggested correction: Add an architecture gate requiring a capability matrix tested in the target Workspace tenant: authentication model, scopes, admin actions, organizer license, event creation, Meet conference creation, attendee delivery, space/admission configuration, artifact access, revocation, and quotas. Record a fallback if the institution will not grant the required access.
- User decision required: yes — confirm what Workspace administrator support and OAuth/delegation model the university will authorize.

## FS-03 — Concurrent Meet creation is not the same as operable concurrent meetings

- Severity: high
- Requirement: Each confirmed online booking must be joinable and governable at its scheduled time, including when several meetings share the same central organizer and slot.
- Evidence: The brief allows a single organizer account and explicitly says concurrent meeting behavior, admission rules, and co-host permissions still require validation. The slot model has no organizer-capacity rule.
- Risk: The system may confirm several simultaneous meetings and generate valid links while the central organizer cannot be present to admit users or exercise host controls in each meeting. External guests may remain blocked, and student or mentor participants may lack the controls needed to run or secure the session.
- Confidence: high
- Suggested correction: Before treating online mode as available, test a concurrency/admission matrix in the target tenant covering simultaneous sessions, internal and external attendees, organizer absence, quick-access/admission policy, host and co-host assignment, participant removal, and emergency cancellation. Model any verified organizer or license limit as schedulable capacity rather than an operational note.
- User decision required: yes — choose whether meetings must run without the system organizer present and which participant role receives host/co-host authority.

## FS-04 — Supply-side slots and rooms lack one atomic reservation model

- Severity: critical
- Requirement: A confirmation must atomically reserve every exclusive resource: mentor/investor time, room when applicable, and any organizer capacity established by validation.
- Evidence: Matching checks availability, selection creates a pending request, room allocation “must prevent double booking,” and candidate holds/parallel requests remain open questions. The brief does not prohibit a mentor or investor from accepting two requests for the same slot or define the order in which acceptance, mode choice, and room allocation commit.
- Risk: Concurrent requests can both pass availability checks and become confirmed for the same person and time. Concurrent in-person acceptances can race for the last room. A late room failure then pressures the system to change mode after acceptance, despite the rule that mode must not change silently.
- Confidence: high
- Suggested correction: Define a single reservation transaction and conflict key for each exclusive resource, with database uniqueness or equivalent locking, hold expiry, deterministic conflict responses, and idempotent acceptance. Specify whether selection places a temporary hold, whether teams may request multiple candidates in parallel, and when losing requests return to matching. Allocate the room within the same confirmation boundary or keep the booking unconfirmed until allocation succeeds.
- User decision required: yes — decide parallel-request policy, hold duration, and whether a mentor/investor may ever have overlapping meetings.

## FS-05 — “Confirmed” has no safe boundary around Google provisioning

- Severity: high
- Requirement: Local booking state and external Calendar/Meet state must remain consistent across timeouts, retries, partial success, and duplicate acceptance actions.
- Evidence: The lifecycle jumps from `pending-approval` to `confirmed`, while the online flow says the platform creates an event and Meet link on acceptance. No provisioning state, idempotency key, retry rule, compensation, or manual-recovery state is defined.
- Risk: A timeout after Google creates an event can cause duplicate invitations on retry; a database commit followed by API failure can leave a confirmed booking without a link; an API success followed by a local failure can leave an orphaned event. Users cannot tell whether it is safe to retry.
- Confidence: high
- Suggested correction: Add an explicit provisioning substate or state, persist the external event/conference identifiers and request idempotency key, and define retryable versus terminal errors. Do not expose `confirmed` until required external resources exist. Define compensation for orphaned events, an operator reconciliation queue, and idempotent cancel/reschedule behavior.
- User decision required: no — the PRD and architecture can add these reliability semantics without changing product intent.

## FS-06 — External Calendar edits can silently diverge from the booking record

- Severity: high
- Requirement: The product must define the source of truth and reconciliation behavior when an organizer or attendee changes, deletes, declines, or reschedules the Google event outside the application.
- Evidence: The brief creates Calendar events with attendees but defines lifecycle transitions, cancellations, attendance outcomes, and historical slot stability only inside the product. It does not address external event changes or lost notification delivery.
- Risk: The application can show a confirmed time and active link after the Calendar event was deleted or moved, or record completion for a meeting participants never received. External changes can bypass room release, cancellation reasons, audit requirements, and slot conflict checks.
- Confidence: high
- Suggested correction: Decide which external edits are allowed. Persist event revision data, consume supported change notifications or run periodic reconciliation, detect attendee declines and event deletion, and route conflicting changes to a visible exception workflow. Keep rescheduling inside the application's conflict and room-allocation rules, or make external events read-only to guests where policy permits.
- User decision required: yes — decide whether Calendar is merely a projection of the booking or an allowed place to reschedule/cancel it.

## FS-07 — Proposal files need quarantine and safe-delivery controls before any review

- Severity: critical
- Requirement: Uploaded proposals must be treated as untrusted content until they pass server-side validation and malware handling, and they must be delivered without exposing durable storage locations.
- Evidence: The brief accepts `.doc`, `.docx`, and `.pdf`, requires only type and size validation, and leaves malware scanning open. Legacy Office documents and PDFs can contain active or malformed content.
- Risk: Extension-only validation permits disguised files; direct download can deliver malware or exploit parser/viewer vulnerabilities to mentors and investors. A central scanning or preview process can itself become a target if it parses files without isolation.
- Confidence: high
- Suggested correction: Require content-signature/MIME validation, quarantine on upload, malware scanning before availability, scan-failure and timeout states, isolated preview/conversion where used, randomized object keys, encryption at rest and in transit, short-lived authorized download URLs, and no public bucket/object access. Consider excluding `.doc` unless a demonstrated course requirement outweighs its attack surface.
- User decision required: yes — decide whether legacy `.doc` is necessary and which scanning capability is available for the course deployment.

## FS-08 — Proposal confidentiality has no access or retention contract

- Severity: critical
- Requirement: The brief needs a role- and lifecycle-based access matrix for confidential proposals, plus retention, deletion, export, and audit rules.
- Evidence: It says proposal visibility, authorization, retention, download auditing, and pre-/post-acceptance access are open decisions. Candidate review currently includes the proposal “subject to authorization policy.”
- Risk: The candidate-ranking flow may disclose a startup's confidential plan to multiple mentors or investors before mutual agreement. Rejected, expired, or cancelled requests may remain downloadable indefinitely. Administrator or support access could become broader than users expect, and copied links may outlive authorization changes.
- Confidence: high
- Suggested correction: Define least-privilege access by role and booking state, whether preview differs from download, whether only the selected candidate may access the file, revocation on rejection/expiry/cancellation, retention and verified deletion, administrator break-glass access, and auditable downloads. Show the team the disclosure policy and collect an explicit acknowledgement before submission.
- User decision required: yes — decide the pre-acceptance audience, post-terminal retention period, and whether download is allowed or preview-only.

## FS-09 — Meet guest permissions and generated artifacts can leak cross-team data

- Severity: high
- Requirement: Every generated event and Meet space needs an explicit security baseline for invitation, admission, host powers, recording/transcription, chat, attendance reports, and artifact ownership/retention.
- Evidence: The brief adds students, mentors, and investors as attendees but leaves admission, co-host permissions, event artifacts, and meeting ownership unresolved. All meetings are created by one organizer identity.
- Risk: Default guest settings may allow invitation forwarding or guest-list exposure. Recordings, transcripts, attendance reports, or other artifacts may accumulate under the central organizer and become accessible to administrators or the wrong participants. A compromised attendee or forwarded link can gain unintended access.
- Confidence: high
- Suggested correction: Define and test a secure event/space template: attendee ability to invite or modify, internal/external admission, host assignment, link reuse, recording/transcription defaults, artifact destination, authorized viewers, retention/deletion, and incident revocation. Disable generated artifacts in the course version unless ownership and access can be enforced.
- User decision required: yes — decide whether recording/transcription is allowed and what guest invitation and host policy the university requires.

## FS-10 — Auditability and operational recovery are too vague to verify

- Severity: high
- Requirement: Security-relevant and externally visible actions need a defined audit event model, protected retention, correlation, alerting, and operator recovery workflow.
- Evidence: Initial scope names “administrative configuration and auditability,” while specific auditing is left open for proposal downloads. No audit coverage, integrity, retention, sensitive-field policy, or reliability targets are defined.
- Risk: The university cannot reconstruct who accessed a proposal, changed availability or room configuration, accepted or cancelled a booking, changed notes, or caused a Calendar side effect. Logging full proposal URLs, Meet links, OAuth tokens, or note content could itself create a second disclosure channel. Without alerts and recovery queues, failures can remain invisible until a meeting is missed.
- Confidence: high
- Suggested correction: Specify an append-only audit schema with actor, role, action, target, timestamp, result, correlation/idempotency identifier, and safe before/after metadata. Cover authentication/authorization failures, proposal view/download/delete, admin changes, booking transitions, room reservations, note access/edits, and Google create/update/delete/reconcile attempts. Redact tokens, signed URLs, proposal content, meeting notes, and unnecessary attendee data. Add dashboards/alerts for provisioning backlog, repeated API failures, quota exhaustion, reconciliation drift, scan failures, and resource conflicts, with named operator runbooks.
- User decision required: yes — decide audit retention and which university role is authorized to investigate proposal-access and meeting incidents.

## FS-11 — Slot identity omits time-zone and pending-request version semantics

- Severity: medium
- Requirement: Every availability and booking instant needs an unambiguous time zone and immutable slot-version reference throughout matching, approval, Calendar creation, and history.
- Evidence: Slots have start/end times and effective ranges, and existing bookings must remain historically stable after template changes. The brief does not state a canonical time zone or what happens to a pending request when its future slot definition is edited or deactivated.
- Risk: Calendar events can be created at the wrong instant for users outside the campus time zone, and a pending request can be accepted against a slot whose boundaries or modality changed after selection. Comparing only a reusable slot label can also produce false mutual availability.
- Confidence: high
- Suggested correction: Store a named IANA time zone with each schedule definition and materialize booking start/end instants. Pin pending and confirmed requests to an immutable slot-version snapshot. Define whether administrators may invalidate pending requests when a future template changes and how affected users are notified.
- User decision required: yes — decide whether all users are constrained to one university time zone and whether future slot edits invalidate already-pending requests.
