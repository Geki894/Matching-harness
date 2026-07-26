# Independent Spec Review: Drive Decisions Stop-Check

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `d9555f45232e4d65bfaa768def3545799916970cdd464aa63f2873f5c1b44a15`
- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Lens: `product-domain`
- Packet verification at intake: passed on 2026-07-26
- Review scope: paused `proposal-link-problem` with administrator discretion/leader responsibility, and warned optional Drive evidence links with append-only history

## Finding 1: `proposal-problem-review` is absent from the authoritative invitation lifecycle

- Severity: High
- Requirement: Represent the paused proposal-review phase in the invitation state/phase model and define its transition precedence.
- Evidence: Line 388 moves the current invitation into `proposal-problem-review`, freezes its remaining deadline, and allows administrator resume or group-caused closure. Lines 532–540 list the complete proposed `CandidateInvitation` states but omit `proposal-problem-review`. Lines 433–435 define compare-and-set expiry/response behavior only for `pending` and `counter-proposed` phases and do not include problem report, pause, resume, or close transitions.
- Risk: Implementations may model the pause as an untracked flag, leave the expiry worker active, accept a candidate response while review is pending, or produce different winners when report submission races with expiry/acceptance.
- Confidence: High
- Recommendation: Add `proposal-problem-review` as an explicit invitation phase or a formally defined substate of `pending`. Problem submission must compare-and-set the current phase/version before the deadline; pause increments the phase version and invalidates the old expiry intent; resume restores the snapshotted remaining duration under a new version; admin closure records `proposal-unavailable` with group-caused provenance. Define deterministic race precedence at the exact deadline.
- Needs user decision: No — this is required to implement the approved paused-invitation behavior consistently.

## Finding 2: Freezing the invitation deadline removes the only bound on administrator review

- Severity: High
- Requirement: Give `proposal-problem-review` a server-authoritative review deadline and terminal timeout behavior.
- Evidence: Line 388 freezes the remaining candidate deadline and gives the administrator broad discretion to resume or close. Line 441 later says “if the link is not restored before expiry” the invitation closes as `proposal-unavailable`, but the candidate expiry cannot occur while its remaining time is frozen. No separate problem-review deadline, reminder, escalation, or automatic closure is defined.
- Risk: An invitation can remain paused indefinitely, blocking the matching request's single active-invitation slot and preventing the group from selecting another candidate. The stated expiry outcome is unreachable without an administrator action.
- Confidence: High
- Recommendation: Add a bounded `problem_review_deadline` independent of the frozen candidate clock. On timeout, close as group-caused `proposal-unavailable`, preserve candidate reliability exclusion, notify both sides, and release the matching request for another candidate. Administrator resume or closure must compare-and-set the live review version/deadline.
- Needs user decision: Yes — choose the administrator review window and whether timeout auto-closes or escalates once before closure.

## Review Summary

- Findings: 2
- High severity: 2
- Needs user decision: 1
- Evidence-link decision: no material contradiction found within this stop-check. The current brief makes report text authoritative, permits arbitrary warned Drive references only in the course environment, preserves append-only replacement/status history through triage and pre-finding review, and isolates post-decision evidence from the appealed finding.
- Residual risk: This narrow stop-check does not establish zero product risk and did not reassess external Drive behavior, evidence retention policy, security controls, or unrelated invitation/enforcement rules.
