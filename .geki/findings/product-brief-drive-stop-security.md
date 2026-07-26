# Independent Spec Review: Drive Stop-Check Security

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `d9555f45232e4d65bfaa768def3545799916970cdd464aa63f2873f5c1b44a15`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `b40b9a55d0c01dfaebddbf364aba16c5311063f8798d63dc403d229526ae3d5a`
- Scope: bounded stop-check after accepting arbitrary warned course evidence links and pausing proposal-problem invitations
- Result: 2 concrete findings (1 high, 1 medium)

## F-01 — `proposal-problem-review` is absent from the invitation state and concurrency contract

- Severity: High
- Requirement: Pausing an invitation for a proposal problem must be a first-class versioned phase that serializes with candidate response, group response, and expiry.
- Evidence: Line 388 places the invitation in `proposal-problem-review`, snapshots remaining time, and later resumes or closes it. The proposed `CandidateInvitation` states at lines 532–540 do not include that state/phase. The compare-and-set rule at line 437 covers response, rejection, counter-proposal, acceptance, and expiry, but does not define proposal-problem entry, dismissal/resume, or group-caused closure.
- Risk: A proposal-problem report can race with acceptance or the deadline worker, allowing one transaction to pause while another accepts/expires the same invitation. The old expiry intent may fire during review, or an acceptance can create a meeting after the problem pause. A resume can also restore an obsolete phase or deadline.
- Recommendation: Add `proposal-problem-review` to the invitation phase/state model. Entry must compare-and-set an actionable source phase/version before its deadline, increment `phase_version`, snapshot remaining duration, and invalidate the old expiry intent. Resume must compare-and-set the exact live review/version and create a new server deadline from the stored remaining duration. Closure must be terminal and idempotent. Losing response/expiry/report attempts must have deterministic no-op/conflict outcomes.
- User decision required: No — this is required to make the approved pause behavior race-safe.
- Confidence: High

## F-02 — Repeated problem reports can suspend the invitation indefinitely

- Severity: Medium
- Requirement: Proposal-problem pauses need a bounded abuse rule while still allowing one legitimate report and administrator review.
- Evidence: Line 388 lets the candidate report, freezes the remaining deadline, exempts candidate reliability, and lets an administrator dismiss and resume. It does not limit active reports, total paused time, or immediate resubmission after dismissal. The proposal link is immutable for the request, so the candidate can repeatedly report the same declared item without a new link/version event.
- Risk: A candidate can avoid the 36-hour response deadline indefinitely by filing the same problem after each resume, blocking the group's single active invitation without accepting, rejecting, or incurring non-response provenance.
- Recommendation: Permit only one active report per invitation and idempotency key, and impose a bounded cumulative review duration. After an administrator dismisses a report, a repeat for the same reason requires an administrator reopen or a recorded new condition such as a restored link becoming inaccessible again. At the review deadline, an unresolved case should close as group-caused proposal failure rather than resume or penalize candidate reliability.
- User decision required: Yes — choose the cumulative pause/review deadline; it should not exceed the original invitation response window without explicit administrator extension.
- Confidence: High

## Bounded stop conclusion

The current artifact explicitly accepts arbitrary warned Drive evidence links in the course environment and disables them for production; this review does not reopen that decision. The declaration-only proposal copy, canonical URL parsing, browser-opening protections, access-bearing URL redaction, and decision-time evidence-link provenance contain no further material contradiction in this bounded scope.
