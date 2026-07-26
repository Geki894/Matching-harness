# Group Roster CSV Rerun

- Packet: `.geki/review/spec/product-brief.md-group-roster-csv-rerun.json`
- Verification: passed
- Result: Three high-confidence omissions remain beyond the explicit open decisions.

## GRR-01 — Role activation does not require an `active` representative grant

- Severity: High
- Requirement: Representative authorization must require both an approved active leader row and an active application-authority grant.
- Evidence: The activation rule grants authority when a verified account matches the active `leader` row. The revised roster model separately allows that leader to be `unclaimed`, `active`, or `blocked`, but the activation rule does not test this grant state.
- Risk: A person whose leader assignment is intentionally `blocked` can satisfy the documented email/leader-row condition and receive representative authority; an `unclaimed` row can also bypass the intended claim transition.
- Confidence: High
- Suggested correction: Define the authorization predicate explicitly as active account + approved current roster revision + active member row + `leader` role + bound immutable account ID + representative grant state `active`. `unclaimed` and `blocked` must never authorize privileged actions.
- Needs user decision: No — this is required for the introduced grant states to have enforceable meaning.

## GRR-02 — A same-person leader email correction is incorrectly treated as a transfer

- Severity: High
- Requirement: Leadership transfer must be based on a change of representative identity, not every change of the representative's email attribute.
- Evidence: The brief classifies “changing the active leader email” as a representative transfer, while assignments bind to an immutable internal account ID and primary-email changes follow a separate re-verification policy.
- Risk: Correcting a roster typo or updating the same leader's verified email can revoke and reactivate authority as if a new person took over, create misleading transfer history, collide with the existing account binding, and trigger the wrong proposal/meeting continuity behavior.
- Confidence: High
- Suggested correction: Compare immutable member/account identity first. If the leader identity is unchanged, process the change as an audited, re-verified contact update and apply the separately decided Calendar reconciliation policy. Use the transfer workflow only when the roster leader resolves to a different person/account.
- Needs user decision: No — the exact Calendar treatment is already open, but identity change versus attribute correction must not be conflated.

## GRR-03 — Member email and student-ID uniqueness scope remains undefined

- Severity: High
- Requirement: Conflict detection must specify where a member identity may appear more than once and when repetition is an error.
- Evidence: The brief says `member_student_id` and `member_email` require explicit uniqueness/conflict rules. The open decision about group scope addresses whether groups span course offerings, but it does not decide whether one member may belong to multiple groups or offerings, whether one person may lead multiple groups, or whether uniqueness applies only within a roster revision. The identity-binding question still refers to the removed field name `representative_student_id`.
- Risk: Valid multi-course membership can be rejected, or the same verified email can become leader of multiple groups despite the one-assigned-group authority rule. Historical rows may also collide with new active assignments.
- Confidence: High
- Suggested correction: Define separate scopes for row uniqueness, active group membership, active leader assignment, and historical identity reuse. At minimum, enforce one active leader group per representative account if that is the product rule, permit the same person across distinct course offerings only by explicit policy, and update the identity-binding question to `member_student_id` for the active leader row.
- Needs user decision: Yes — add an explicit decision for cross-group and cross-offering member/leader membership.

## Rerun Disposition

Roster-source precedence, submitter sponsorship, unclaimed-leader transition, canonical versus adapted school-sheet import, group/course scope, external-email trust, and post-confirmation attendee reconciliation are already explicit open decisions and are not duplicated here. No other qualifying omission was found in the revised focused areas; implementation and unresolved policy risk remain.
