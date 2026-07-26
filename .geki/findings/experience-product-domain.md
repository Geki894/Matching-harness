# EXPERIENCE — Product/Domain Review

- Artifact: `_bmad-output/EXPERIENCE.md`
- Artifact SHA-256: `99090bbf1dd0c2da209a574d3826e81c9028100c07cdd6b2c48a1f7a82e18ef0`
- Packet: `.geki/review/spec/EXPERIENCE.md-product-domain.json`
- Packet hash: `8b9326997540c2eaa5feb02c7b2059986cf1531d02beaad8dac09727369e1190`
- Lens: journey, authority, deadline, domain consequence, and acceptance coverage, using only the verified artifact.

## EXP-PD-01 — Leader has cancellation authority but no cancellation journey

- Severity: High
- Confidence: High
- Requirement: Every actor-authorized meeting mutation needs an actionable journey and must expose its irreversible domain consequence before commit.
- Evidence: The authority table grants Leader group cancellation authority (line 54). The Leader meeting journey only lists status stages and explicitly says only that provisioning is not shown as confirmed (lines 129–139). By contrast, the professional journey exposes mode-change/cancel cutoff and late-cancellation action (lines 187–191).
- Risk: The implemented UX can accidentally make cancellation professional-only despite the declared authority model. The Leader also has no defined way to distinguish self-cancellation from an Admin-approved late request or understand that a late request does not itself cancel the meeting.
- Recommendation: Add Leader meeting actions for self-cancel before cutoff and late-cancellation request inside the final window. Show reason requirement, authoritative cutoff/start, pending/approved/denied/expired states, continued meeting status while pending, resource/notification consequence, and race refresh at start.
- Needs user decision: No; the artifact already grants Leader cancellation authority.

## EXP-PD-02 — Recovery journey ends before its failure and replacement consequences

- Severity: High
- Confidence: High
- Requirement: Recovery must cover both success and terminal failure for Admin and both meeting sides.
- Evidence: The Admin recovery page shows cause, attempts, a six-hour deadline, current resources, and repair actions (lines 234–239). Leader sees only generic `Cần hỗ trợ kỹ thuật`/`Đã hủy` stages (lines 129–139), and the professional journey has no recovery state. Acceptance journey 4 ends at `room conflict/recovery` without a pass condition or post-deadline result (line 305).
- Risk: At the six-hour boundary, different implementations may leave the meeting in support indefinitely, cancel it with participant fault, silently replace its resource, or create an untraceable second appointment. Participants have no specified action/status during a replacement window.
- Recommendation: Define recovery-success, deadline-won cancellation, no-fault messaging, replacement-offer/acceptance, new-versus-original meeting identity, replacement-window expiry, and `closed-failed` presentations for Leader, professional, and Admin.
- Needs user decision: Yes; the artifact does not specify the domain consequence at recovery deadline or the replacement policy.

## EXP-PD-03 — Leader-transfer journey covers only the successful claimant path

- Severity: High
- Confidence: High
- Requirement: A time-bounded authority transfer must define the initiator, claimant, expiry/cancellation, and post-terminal authority journeys.
- Evidence: L-07 shows a 48-hour claim window, pending fail-closed state, and feedback-clock pause (lines 148–152). It does not describe the new leader's claim screen, claim validation/collision states, cancellation, expiry, clock resumption, or who has authority afterward. Acceptance journey 8 covers only `pause → claim → resume` (line 309), despite the principle that every deadline shows its consequence (line 19).
- Risk: The UI can imply that the former leader automatically regains authority after timeout, leave the feedback window visually paused forever, or offer representative actions to an account that no longer owns the authority epoch.
- Recommendation: Add paired initiator/claimant journeys and a transfer state presentation for pending, claimed, cancelled, expired, superseded, and collision. State the saved feedback clock and exact next valid action for each terminal outcome.
- Needs user decision: Yes; the post-expiry/cancellation authority owner is not defined in this artifact.

## EXP-PD-04 — “Report proposal problem” has no downstream journey

- Severity: High
- Confidence: High
- Requirement: Every primary invitation action needs a visible state transition, deadline, authority owner, and terminal consequence.
- Evidence: The candidate can select `Báo vấn đề với hồ sơ dự án` (line 178), but no Leader, candidate, or Admin journey explains what happens after submission. The Admin IA has queues (lines 55–64), yet A-01 only names generic work queues and A-02–A-06 contain no proposal-problem review. The acceptance journeys omit this action entirely (lines 300–309).
- Risk: The candidate deadline may continue, pause, or reset inconsistently; the group may alter data while review is open; Admin may lack a decision surface; and unresolved review may be attributed as candidate non-response or ordinary rejection.
- Recommendation: Define submitted/reviewing/resolved/unresolved states; which invitation clock pauses; the Admin deadline and decision actions; allowed group correction; slot revalidation; resume behavior; and the explicit terminal status/attribution when no valid resume is possible.
- Needs user decision: Yes; pause, resume, and terminal attribution policy are absent from the artifact.

## EXP-PD-05 — Sanction/appeal journey omits filing eligibility and record lifecycle

- Severity: High
- Confidence: High
- Requirement: A sanctioned user must understand whether an appeal is eligible, what can be edited or withdrawn, and what each Admin state means.
- Evidence: P-05 lists notice, duration, appeal, appeal status, support, logout, and historical closure (lines 193–197). A-05 says only that an appeal older than seven days becomes overdue/high-priority and is not auto-denied (lines 241–245). The artifact gives no appeal filing cutoff, sanction-version binding, duplicate/resubmission behavior, editable versus locked state, withdrawal consequence, or decision outcomes. Acceptance journey 6 compresses the entire flow to `appeal → overdue/decision` (line 307).
- Risk: An expired or duplicate appeal may appear actionable; a user can edit evidence while Admin believes the record is locked; overdue may be misread as sanction suspension; and a sanction change can attach a decision to the wrong version.
- Recommendation: Add appellant and Admin state tables covering eligibility, submit, edit/withdraw, under-review lock, overdue escalation, decided outcomes, sanction effect while pending, and the action shown when the filing window closes.
- Needs user decision: Yes; the artifact does not establish the filing/version/edit policy.

## EXP-PD-06 — Core invitation deadlines show clocks but not their domain consequences

- Severity: Medium
- Confidence: High
- Requirement: Deadline display must state the specific result and the next valid action, not only a generic expired treatment.
- Evidence: The experience principle requires every deadline to show its consequence (line 19). Candidate invitation displays `Deadline 36 giờ` (line 171), and the Leader counter page displays a 12-hour banner (line 124), but neither journey states what expiry does to the invitation, whether original slots reopen, whose reliability/cooldown is affected, or where the user goes next. Section 8 only says a button becomes a next valid action (lines 267–272).
- Risk: UX copy can blame the wrong side, apply inconsistent cooldown/reliability explanations, or offer an invalid action after the invitation has already closed.
- Recommendation: Add deadline-expired substates for candidate response and Leader counter response with authoritative attribution, reliability/cooldown consequence, original-slot consequence, and the exact next action.
- Needs user decision: Yes; those domain consequences are not defined in this artifact.

## EXP-PD-07 — Private group note copy conflicts with group-scoped authority

- Severity: Medium
- Confidence: High
- Requirement: Labels must identify the owning product entity so transfer and audit behavior are not presented as personal data ownership.
- Evidence: Leader authority is explicitly exercised on behalf of `group_id`, including group feedback/note/report (line 54). L-06 labels private note visibility `Chỉ tôi và quản trị viên` (line 145), which communicates personal ownership by the current Leader rather than group-side ownership.
- Risk: A transferred Leader may incorrectly lose access to a group-owned note, the former Leader may expect continued personal access, and users cannot predict which product entity is the authoring side for privacy/audit.
- Recommendation: Replace the label with entity-aware copy such as `Chỉ nhóm này và quản trị viên`, show the group context beside the author actor, and specify visibility after leader transfer.
- Needs user decision: No; the authority table already establishes group-scoped action.

## EXP-PD-08 — Acceptance journeys do not cover the artifact's highest-consequence failure branches

- Severity: Medium
- Confidence: High
- Requirement: Acceptance coverage must include destructive, authority-changing, and deadline-won branches, not only success or branch entry.
- Evidence: The eight journeys cover login, a happy-path invitation, counter acceptance, entry into recovery, feedback dispute, appeal, import, and successful transfer (lines 300–309). They omit Leader cancellation/late-cancellation decision, recovery failure and replacement expiry, proposal-problem resolution/timeout, transfer expiry/cancellation, candidate/Leader invitation timeout, sanctioned historical-action denial, and note ownership after transfer.
- Risk: A walkthrough can pass while the material authority and consequence gaps above remain unimplemented or contradictory.
- Recommendation: Turn section 12 into a coverage table with actor, precondition, deadline/race, authoritative transition, visible consequence, next valid action, and required evidence. Add at least one acceptance journey for each omitted branch named above.
- Needs user decision: No; this is coverage work after the product decisions are made.

## Consolidated decisions

1. What exact state and replacement flow follows a recovery incident that loses the six-hour deadline? Recommendation: no-fault cancel the original, preserve pairing in a bounded replacement window, and never resurrect the original meeting.
2. Who owns authority after a leader-transfer claim expires or is cancelled, and how does the paused feedback clock resume? Recommendation: remain fail-closed until a new approved authority grant rather than silently restoring the former leader.
3. Does proposal-problem review pause the invitation, where does it resume, and how is unresolved/no-valid-slot closure attributed? Recommendation: pause once, resume the versioned source phase with remaining time after revalidation, and use an explicit group-caused terminal result when resume is impossible.
4. What appeal filing window and sanction-version/edit/withdraw lifecycle should the sanctioned experience enforce? Recommendation: define one version-bound record, lock edits on review, and make overdue non-suspending.
5. What reliability/cooldown consequences apply to the 36-hour candidate timeout and 12-hour Leader counter timeout? Recommendation: distinguish candidate true non-response from group-caused counter timeout in both status and copy.

## Residual risk

This review is limited to the verified EXPERIENCE packet. It does not claim full UX, accessibility, feasibility, security, or provider-screen coverage; those require their own review after the domain decisions above are incorporated.
