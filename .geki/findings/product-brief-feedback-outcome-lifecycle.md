## FOL-01 — Post-meeting submission authority is not stable under role changes

- **Severity:** High
- **Requirement:** Define the exact actor authorized to submit each side's feedback after the meeting, including the authority snapshot time and the effect of representative transfer, account suspension, or mentor/investor role revocation.
- **Evidence:** Lines 49 and 73 make the *currently* authorized representative the team's actor; line 80 leaves the effect of role revocation on confirmed meetings undecided; line 368 says the leader and accepted mentor/investor submit feedback after the scheduled end. The brief does not say whether feedback authority is evaluated from the meeting snapshot, current role state, or a successor appointment.
- **Risk:** A legitimate attendee can be locked out after an administrative role change, while a successor who did not attend may be allowed to attest to attendance and outcomes. Different implementations could also produce different authoritative records for the same meeting.
- **Confidence:** High
- **Suggested correction:** Add an authority rule for demand- and supply-side submissions. Specify the meeting-bound actor identity, permitted successor/admin recovery path, current-account safety checks, and audit requirements without allowing a replacement actor to silently impersonate the attendee's attestation.
- **Needs user decision:** Yes — choose snapshot authority, current authority, or an explicit delegated/recovery model.

## FOL-02 — `awaiting-feedback` has no complete transition or expiry contract

- **Severity:** High
- **Requirement:** Define the full post-scheduled-end transition table, including the transition trigger, guards, deadlines, and terminal destination when feedback is missing.
- **Evidence:** Line 368 says a confirmed meeting enters `awaiting-feedback` after its scheduled end. Lines 350–359 provide no feedback-expired or unresolved terminal state, line 381 leaves one-sided finalization open, and line 391 defers transition guards and side effects to the PRD.
- **Risk:** Meetings can remain open indefinitely, or implementations can inconsistently mark them `completed`, `no-show`, or another terminal state based on scheduler timing rather than an agreed product rule. Cancellation, rescheduling, and delayed provisioning near or after the end time are also not ordered against the automatic transition.
- **Confidence:** High
- **Suggested correction:** Specify a server-authoritative transition matrix covering scheduled-end plus grace period, cancelled/rescheduled meetings, each submission combination, feedback deadline expiry, late submissions, reopening, and the terminal state used when the record remains incomplete.
- **Needs user decision:** Yes — select the grace period, feedback deadline, late-submission policy, and unresolved terminal state.

## FOL-03 — One-sided and two-sided feedback do not have deterministic finalization semantics

- **Severity:** High
- **Requirement:** Define how each combination of demand-side and supply-side declarations produces a meeting state and outcome summary.
- **Evidence:** Lines 368–379 establish two separate authorized records and several attested fields. Line 381 and open question 49 explicitly leave undecided whether one record can finalize the meeting.
- **Risk:** One-sided silence can be interpreted as agreement, prevent closure forever, or unfairly determine completion/no-show. Even with two records, compatible attendance answers but different outcome categories have no specified aggregation rule.
- **Confidence:** High
- **Suggested correction:** Add a decision table for zero, one, and two submissions, separately covering occurrence, lateness/no-show, ratings, and outcome categories. State which fields require agreement, which remain independent per side, when the summary becomes final, and whether silence is ever evidence.
- **Needs user decision:** Yes — decide whether and when one-sided feedback may close the workflow.

## FOL-04 — The no-show dispute boundary and resolution path are incomplete

- **Severity:** High
- **Requirement:** Define the conflict matrix for attendance declarations and the authorized, auditable path from `outcome-disputed` to a final state.
- **Evidence:** Line 379 requires conflicting declarations to remain visible and enter `outcome-disputed`, but it does not define which combinations conflict—for example, `occurred` plus “other side significantly late,” mutual no-show claims, or one no-show claim with the other side silent. Line 381 and open question 51 leave resolution authority, evidence, and disposition undecided.
- **Risk:** Equivalent facts may be classified differently, accusations may be treated as established no-shows before review, and a dispute may have no valid exit. This also contaminates no-show and completion metrics.
- **Confidence:** High
- **Suggested correction:** Define the attendance-claim truth table, provisional display rules, resolution actors and scoped evidence, permitted dispositions, appeal/reopen policy, immutable claim history, and transitions from `outcome-disputed` to `completed`, `no-show`, or an explicit unresolved terminal state.
- **Needs user decision:** Yes — choose resolver scope, admissible evidence, and final dispositions.

## FOL-05 — Feedback visibility and edit timing can expose one side to retaliation

- **Severity:** High
- **Requirement:** Define field-level audiences and reveal timing for occurrence claims, ratings, outcome categories, and notes, together with a bounded edit/versioning policy.
- **Evidence:** Lines 370–377 combine ratings, outcomes, and optional notes in each feedback record. Line 381 and open question 50 leave visibility and the edit window open. Line 389 protects detailed outcomes and sensitive investor feedback only from non-account roster members, not from the opposing account holder.
- **Risk:** Showing the first submission before the second can influence or retaliate against the first reviewer; editing after reveal can rewrite evidence used in a dispute. Notes may disclose confidential business, personal, or reputational information to an unintended audience.
- **Confidence:** High
- **Suggested correction:** Classify every feedback field as counterpart-visible, private-to-submitter/admin, or aggregate-only; use blind submission until both sides submit or the deadline passes; define edit cutoff and reveal behavior; preserve immutable revisions and access audit; define retention and redaction rules for free-text notes.
- **Needs user decision:** Yes — select the visibility model, blind period, edit window, and notes retention policy.

## FOL-06 — Moderation can change neither records nor lifecycle under the current contract

- **Severity:** High
- **Requirement:** Define moderation authority, allowed actions, evidence handling, and the lifecycle/metric effects of moderation.
- **Evidence:** Line 381 lists moderation as an open decision. The audit boundary in lines 428–441 covers outcome transitions and note access/edits but does not define feedback moderation events, immutable originals, redaction versus invalidation, notification, or appeal.
- **Risk:** Administrators may overwrite participant testimony, hide abusive notes without preserving evidence, or resolve outcomes without traceability. Moderated ratings and disputes may continue to affect user-facing summaries and metrics inconsistently.
- **Confidence:** High
- **Suggested correction:** Add scoped moderator capabilities and explicit actions such as hide/redact, invalidate, resolve, and restore; retain immutable originals; record reason/evidence and actor; notify affected parties; define appeal/reopen rules; and specify the resulting meeting state and metric eligibility.
- **Needs user decision:** Yes — determine moderator scope, appeal policy, and which actions alter the official outcome.

## FOL-07 — Reminder and feedback-expiry behavior is absent

- **Severity:** Medium
- **Requirement:** Define reminder scheduling, delivery recipients, idempotency, stop conditions, fallback channels, and expiry processing for outstanding feedback.
- **Evidence:** Lines 368–381 introduce a post-meeting feedback obligation but no reminder or expiry behavior. The general delivery rule in line 88 covers transactional delivery failure, while open question 11 leaves channels undecided; neither establishes feedback-specific cadence or stopping rules.
- **Risk:** Participants may never know feedback is due, duplicate jobs may spam them, reminders may continue after submission or dispute closure, and delivery failure may cause silent expiry. Deadline-dependent finalization cannot be implemented consistently.
- **Confidence:** High
- **Suggested correction:** Specify reminder offsets from the authoritative meeting end/deadline, recipient eligibility on each run, per-reminder idempotency keys, in-app/email fallback, delivery status, suppression after submission/cancellation/closure, and the single expiry job that invokes the defined terminal transition.
- **Needs user decision:** Yes — choose cadence, channel requirements, and deadline.

## FOL-08 — Outcome metrics lack counting and dispute semantics

- **Severity:** Medium
- **Requirement:** Define a metric contract for feedback coverage, two-sided completion, dispute-free completion, expiry, and no-show rates.
- **Evidence:** Lines 443–455 list initial signals but provide neither targets nor numerators, denominators, observation windows, cohort dates, or treatment of pending, one-sided, disputed, resolved, moderated, reopened, and late feedback. “Completed without an outcome dispute” is ambiguous for a dispute later resolved to `completed`.
- **Risk:** Dashboards and acceptance tests can report materially different results from identical data, and operational pressure may incentivize premature completion or suppression of disputes.
- **Confidence:** High
- **Suggested correction:** For each metric, define cohort timestamp, numerator, denominator, excluded states, as-of/late-arrival policy, deduplication unit, and whether resolved disputes and moderated/invalidation records count. Keep participant-submitted claims distinct from adjudicated outcomes in no-show reporting.
- **Needs user decision:** Yes — decide whether resolved disputes count as dispute-free and how one-sided/expired cases enter denominators.
