# PRD — Product/Domain Review

- Artifact: `_bmad-output/prd.md`
- Artifact SHA-256: `a8e0476b523b89f085cc0d560d24ed7ff5713515cc964fea5ce4d031049a9d79`
- Packet: `.geki/review/spec/prd.md-product-domain.json`
- Packet hash: `7fe3afd8957f0c8974074b10a0a5ae7a4eea6b8571fe7b20feba1ddf1701331e`
- Lens: product/domain, including concrete omission, contradiction, scope, lifecycle, and acceptance traceability.

## PD-01 — Meeting state model routes an unconfirmed provisioning failure into post-meeting feedback

- Severity: High
- Confidence: High
- Requirement: Only a confirmed meeting that reaches its authoritative end may enter `awaiting-feedback`; provisioning failure must follow recovery or no-fault cancellation/replacement.
- Evidence: `FR-MTG-09`–`FR-MTG-12` require retry exhaustion to open a recovery incident, then either recover or no-fault cancel and open a 24-hour replacement window (lines 194–197). The normative meeting state expression instead reads `provisioning → confirmed | provisioning-failed → awaiting-feedback ...` (line 281), and does not represent the recovery incident or replacement chain.
- Risk: An implementation generated from the state model can allow feedback/no-show claims for a meeting that never had a usable resource, skip recovery, or treat a cancelled original meeting as the replacement. State-machine tests cannot reconcile section 6.3 with the functional requirements.
- Recommendation: Split the expression into an explicit transition table. Permit `confirmed → awaiting-feedback` only after authoritative meeting end. Route `provisioning-failed → recovery-open → recovered/confirmed` or `cancelled-system-provisioning-failure → awaiting-reschedule → replacement-created | closed-failed`, preserving distinct original and replacement meeting IDs.
- Needs user decision: No; the functional requirements already establish the intended recovery behavior.

## PD-02 — Pending leader transfer pauses feedback but has no expiry/cancellation resume contract

- Severity: High
- Confidence: High
- Requirement: Every terminal result of the 48-hour leader-claim window must define the remaining group feedback/amend clock and the actor who owns it.
- Evidence: `FR-GRP-12` defines a 48-hour claim window, `FR-GRP-13` defines only successful claim, and `FR-GRP-14` pauses the remaining feedback/amend duration (lines 126–128). `FR-FBK-08` repeats the pause and CAS inputs (line 224). No requirement defines claim expiry/cancellation, clock resumption, or group-side authority after those outcomes.
- Risk: The group feedback window may remain paused indefinitely, resume against the original seven-day cutoff without its saved remainder, or be granted to the former leader despite representative mutations being fail-closed. Concurrent expiry, claim, and feedback commits have no complete expected result.
- Recommendation: Define a transfer state table with authoritative `pending_at`/`claim_deadline`, snapshotted remaining submit and amend durations, and CAS precedence. Specify success resumption for the new leader and explicitly choose the expiry/cancellation authority outcome and resumption rule without inventing Admin-authored testimony.
- Needs user decision: Yes; the PRD must choose whether expiry/cancellation restores the former leader or leaves the group without representative authority pending a new approved roster revision.

## PD-03 — Invitation state model omits a required terminal state and the proposal-review resume path

- Severity: High
- Confidence: High
- Requirement: The invitation state model must represent every functional terminal result and the phase to which a paused proposal review resumes.
- Evidence: `FR-INV-09` requires a one-time `proposal problem` pause, a 24-hour Admin deadline, and slot revalidation on resume; `FR-INV-10` requires unresolved/no-valid-slot closure as group-caused `proposal-unavailable` (lines 180–181). The candidate-invitation state list contains `proposal-problem-review` but not `proposal-unavailable`, and provides no resume transition to the preserved offered or counter phase (lines 272–277).
- Risk: Implementations may map `proposal-unavailable` inconsistently to `withdrawn`, `expired`, or `conflict`, changing cooldown/reliability attribution. They may also restart the wrong phase or reuse invalid slots after Admin review.
- Recommendation: Add `proposal-unavailable` as an explicit terminal reason/state and define `proposal-problem-review` entry/resume transitions, preserved phase version/deadline remainder, slot revalidation, and the no-valid-slot outcome.
- Needs user decision: Yes; the PRD must decide whether a resolved review resumes the exact paused phase with remaining time or creates a new phase/version with a fresh deadline.

## PD-04 — Soft dissolution does not define group-side closure for an already-started meeting

- Severity: Medium
- Confidence: High
- Requirement: Dissolution must state whether and how a dissolved group can complete feedback/outcome work for a meeting that already started.
- Evidence: `FR-GRP-15` revokes group authority, closes pending work, cancels future meetings, and preserves history (line 129). `FR-FBK-02` grants group feedback only to the leader (line 218), while `FR-FBK-09` preserves narrow historical authority only for an accepted professional (line 225). `FR-ENF-07` explicitly preserves started-meeting historical closure for sanctions (line 239), but no equivalent dissolution rule exists.
- Risk: Dissolving a group after meeting start but before feedback cutoff can either erase the group-side testimony opportunity or accidentally leave broad leader authority alive. Admin implementations may fabricate group feedback to close the record.
- Recommendation: Add a dissolution rule for started meetings: identify whether a former leader receives a narrow object-scoped closure capability, closure becomes one-sided only, or exceptional correction routes to support. Preserve provenance and never let Admin author testimony for the group.
- Needs user decision: Yes; this is a product-policy choice about post-dissolution historical authority.

## PD-05 — Retention groups content classes without defining their terminal boundaries

- Severity: Medium
- Confidence: High
- Requirement: Each retention class needs an authoritative start/terminal trigger so deletion is deterministic and acceptance-testable.
- Evidence: `FR-NOTE-03` says corrections last until “retention 180 ngày” (line 228), and the time table compresses note edit/content to `7 ngày / 180 ngày` (line 314). The retention matrix groups note, feedback, report, sanction, appeal, and all ordinary domain content as `Active + 180 ngày sau terminal` without defining `terminal` per class (line 382); general/security audit and test identifiers have `180 ngày` with no anchor (line 383).
- Risk: Teams can count from meeting end, note creation, case close, sanction end, appeal decision, account disablement, final evaluation, or audit-event creation. That changes user-visible access and deletion dates and can delete enforcement content before a related lifecycle truly closes.
- Recommendation: Split the row into class-specific triggers: for example meeting end for notes, final outcome for feedback, case plus appeal closure for enforcement content, entity-specific terminal transition for ordinary records, and event/issuance timestamp or course boundary for audit/test identifiers. Define CAS precedence for a lifecycle reopened before cleanup commits.
- Needs user decision: Yes; retention anchors are policy decisions.

## PD-06 — Success gates and source decisions are not traceable to acceptance evidence

- Severity: Medium
- Confidence: High
- Requirement: Every release gate must map to stable FR/NFR IDs and a deterministic acceptance scenario/evidence source.
- Evidence: The demo and complete-course gates are prose statements (lines 35–48), while requirements have stable IDs (sections 5 and 9). The source-decision section references entire upstream artifacts and decision collections only (lines 403–407). There is no gate-to-requirement matrix, acceptance criterion, or required evidence mapping. For example, “ít nhất một resource path thật hoạt động” (line 40), “có logic thật” for multiple exceptional flows (line 45), and “đạt yêu cầu UX” (line 47) do not identify the FR/NFR set or pass evidence that closes each gate.
- Risk: Epic/Story planning cannot prove that all release gates are covered, and readiness may mark a gate complete based on a happy-path demonstration while concurrency, authorization, cleanup, or required failure behavior remains untested.
- Recommendation: Add a compact trace matrix: release gate → FR/NFR IDs → lifecycle/state requirement → acceptance scenario → automated/manual evidence → external gate. Include boundary/race cases for requirements whose prose explicitly requires CAS, idempotency, deadlines, or fail-closed authorization.
- Needs user decision: No; this adds traceability without changing product intent.

## Consolidated decisions

1. On leader-transfer claim expiry/cancellation, should the former leader regain authority, or should the group remain without a representative until a new approved roster revision? Recommendation: remain fail-closed without representative authority and resume only clock accounting, not actor authority.
2. After a proposal problem is resolved, should the invitation resume the exact paused phase with remaining time, or start a new version with a fresh deadline? Recommendation: resume a versioned paused phase with snapshotted remaining time after slot revalidation.
3. After soft dissolution, should an already-started meeting retain narrow group-side historical closure authority? Recommendation: preserve an object-scoped closure capability for the snapshotted leader until the ordinary cutoff, while denying all new work.
4. What authoritative trigger applies to each 180-day retention class? Recommendation: define it per class rather than using a shared undefined `terminal` boundary.

## Residual risk

This review is limited to the verified PRD packet. It does not establish global feasibility or security readiness; Architecture and Story review must still validate implementation-specific concurrency, provider, security, and test-detail risks after these product/domain contracts are resolved.
