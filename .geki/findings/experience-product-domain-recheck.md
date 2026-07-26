# EXPERIENCE — Product/Domain Recheck

- Artifact: `_bmad-output/EXPERIENCE.md`
- Artifact SHA-256: `c696717bec2b5bb9b2db507cb9e7827e47c0d307a37b5ae7cadbfc8946b6fa72`
- Packet: `.geki/review/spec/EXPERIENCE.md-product-domain-recheck.json`
- Packet hash: `d8e1cf90a16e1b0a79dd65f62dba50c77d002174858d3d6a3b64997849d95dd7`
- Lens: independent product/domain recheck of journey, authority, deadline, domain consequence, and acceptance coverage.

## Recheck result

The Leader cancellation, recovery/replacement, group-note ownership, and acceptance-journey coverage gaps are materially closed. Five material issues remain in the transfer, proposal-review, sanctioned historical authority, appeal, and cooldown contracts.

## EXP-PD-R01 — Cancelled transfer can pause the feedback clock beyond the stated maximum

- Severity: High
- Confidence: High
- Requirement: The paused feedback/amend clock must resume no later than the stated maximum pause, regardless of how the transfer leaves `Pending`.
- Evidence: The journey says `Pending` saves remaining time and pauses for at most 48 hours (line 208). `Expired` resumes automatically after at most 48 hours (line 211), but `Cancelled trước claim` resumes only when another valid authority grant commits (line 210). That new grant has no bounded deadline.
- Risk: Cancelling early can freeze a seven-day feedback/amend window indefinitely, while waiting the full 48 hours cannot. Two terminal outcomes of the same transfer therefore produce contradictory deadline behavior and allow a cancelled transfer to preserve testimony rights without limit.
- Recommendation: Resume the saved clock immediately when cancellation commits, while keeping representative mutations fail-closed until a new authority grant. Make cancellation/expiry/claim race against the same transfer and clock version.
- Needs user decision: No; this follows the artifact's explicit “pause tối đa 48 giờ” invariant without selecting a new product policy.

## EXP-PD-R02 — Proposal-problem review still has no Admin deadline or timeout consequence

- Severity: High
- Confidence: High
- Requirement: A paused invitation review must have an authoritative Admin deadline and an explicit outcome when that deadline wins.
- Evidence: Candidate submission pauses the invitation once and stores remaining time (lines 242–244). A-04a defines Admin actions and resume/closure behavior (lines 311–316), but neither section specifies a review deadline, countdown, overdue state, or deadline-won transition. The global deadline contract requires an absolute time and next valid action (lines 355–360).
- Risk: Admin review can suspend an invitation indefinitely and preserve stale slots forever. Candidate reliability remains protected, but neither side can know when the request returns to matching or closes.
- Recommendation: Add a server-derived review deadline to candidate, Leader, and Admin views. Define a compare-and-set timeout transition and attribution, then either close as group/proposal-caused or route to a bounded escalation without resetting the invitation clock.
- Needs user decision: Yes; the artifact must choose the timeout duration and whether timeout closes immediately or escalates for another bounded interval.

## EXP-PD-R03 — “Historical closure” remains an undefined sanctioned capability

- Severity: High
- Confidence: High
- Requirement: A sanctioned session must enumerate its allowed object-scoped historical actions and their ordinary cutoffs.
- Evidence: P-05 says the sanctioned context allows only notice, duration, appeal/status, support, logout, and `historical closure` (lines 259–263). No journey or state contract defines which historical objects/actions that phrase exposes, whether feedback amendment/dispute response/note access is included, or how the cutoff and object relationship are shown.
- Risk: One implementation may deny legitimate started-meeting feedback while another may expose proposal, private note, or unrelated meeting data in a heavily restricted session. The UI cannot produce a reliable permission state or next action for a sanctioned user.
- Recommendation: Replace the umbrella term with an allowlist of object-scoped actions, relationship snapshot, ordinary deadline, visible denial reason, and return route to the sanction notice. Explicitly deny new scheduling, proposal access, unrelated history, and non-closure mutations.
- Needs user decision: Yes; the allowed historical-action set is a product/authority policy.

## EXP-PD-R04 — Appeal “request more information” conflicts with one-time decision semantics

- Severity: High
- Confidence: High
- Requirement: A request for additional information must be either a non-terminal review transition or a terminal appeal outcome, with one unambiguous state effect.
- Evidence: The sanctioned journey lists `Yêu cầu bổ sung` alongside final appeal results (line 265). The Admin journey says the decision commits once on the exact sanction version and afterward only correction/supersession audit is possible (line 324). If `Yêu cầu bổ sung` consumes that one decision, no path remains to record the eventual substantive result; if it does not, it is not a result/decision as currently labelled.
- Risk: An appeal can become permanently decided without uphold/shorten/lift effect, or Admin can commit multiple records that violate the declared single-decision behavior. The appellant cannot know whether the filing window, edit lock, or sanction effect changed.
- Recommendation: Model `Yêu cầu bổ sung` as a non-terminal `under-review/awaiting-appellant-information` transition with a bounded response deadline and append-only response path. Reserve the one-time final decision for explicit sanction dispositions.
- Needs user decision: Yes; choose whether additional-information handling is non-terminal or a true terminal disposition.

## EXP-PD-R05 — Expired-candidate retry copy contradicts the cooldown presentation

- Severity: Medium
- Confidence: High
- Requirement: After candidate non-response, candidate visibility and actionability must agree with the cooldown rule.
- Evidence: L-03a says a candidate under cooldown/opt-out is non-actionable (line 156). The immediately following invitation-expiry rule says the same expired candidate may reappear when the request returns to selection so the group can avoid **or choose** them with different slots (line 157). P-02 confirms a true 36-hour non-response is recorded for reliability (line 240), but no condition says the candidate is selectable only after cooldown ends.
- Risk: The group may bypass cooldown by changing slots, or see a selectable-looking card whose action is denied at commit. Ranking and reliability behavior will differ between implementations.
- Recommendation: State one deterministic rule: hide/disable the candidate until the same-pair cooldown ends, then define whether the same request may surface them again or only a new request may do so. Reflect the remaining cooldown and next eligible action without exposing private reasons.
- Needs user decision: Yes; same-request retry eligibility after true non-response is not resolved in the artifact.

## Closure status of prior areas

- Leader self-cancel and late-cancellation consequence: closed by lines 182–189 and acceptance journey 9.
- Recovery failure, replacement identity, and 24-hour closure: closed by lines 188–189, 302–309, and acceptance journey 10.
- Leader-transfer claimant/success/expiry presentation: substantially closed by lines 198–212, with cancellation clock inconsistency retained as R01.
- Proposal-problem submission/Admin/resume path: substantially closed by lines 159–160, 242–244, and 311–316, with missing review deadline retained as R02.
- Appeal eligibility/version/edit/overdue presentation: substantially closed by lines 259–265 and 318–324, with the additional-information state contradiction retained as R04.
- Invitation/counter expiry attribution: closed by lines 153–168 and 240, except cooldown retry inconsistency R05.
- Group-note ownership after transfer: closed by line 195 and acceptance journey 18.
- Acceptance coverage: expanded materially by journeys 9–18 (lines 400–409); remaining uncovered behavior corresponds to R01–R04.

## Consolidated decisions

1. What bounded deadline and timeout outcome applies to proposal-problem Admin review? Recommendation: use one server deadline and a group/proposal-caused terminal closure when it wins.
2. Which exact historical actions remain available in a sanctioned session? Recommendation: allow only started-meeting feedback/amend/dispute-response/outcome visibility within ordinary cutoffs.
3. Is `Yêu cầu bổ sung` a non-terminal appeal state or a terminal decision? Recommendation: make it non-terminal and reserve the single decision for sanction disposition.
4. Can a true non-response candidate reappear in the same request after cooldown, or only in a new request? Recommendation: keep them non-actionable through cooldown and require a new request for another attempt.

## Residual risk

This recheck is limited to the verified EXPERIENCE artifact. It does not claim full architecture, security, feasibility, accessibility, or provider-screen readiness; those remain separate review responsibilities.
