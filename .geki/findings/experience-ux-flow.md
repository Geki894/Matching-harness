# EXPERIENCE review — UX flow

- Packet: `.geki/review/spec/EXPERIENCE.md-ux-flow.json`
- Artifact: `_bmad-output/EXPERIENCE.md`
- Lens: `ux-flow`
- Packet verified before and after review: valid
- Review basis: artifact content referenced by the packet only

## EXP-01 — Admin authentication, activation, and factor recovery are absent from the journey specification

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Privileged users need complete screens and recovery paths for first activation, ordinary sign-in, step-up, lost factors, recovery codes, and bounded sole-Owner recovery.
- **Evidence:** Section 2 lists `/quan-tri/dang-nhap`; Section 3 only specifies the ordinary email/OTP journey; A-06 names security operations but gives no journey. There is no UX contract for password + TOTP entry, first TOTP enrollment, recovery-code acknowledgement/download, invalid/expired invite, step-up return, lost TOTP, forgotten password, or one-time Owner re-enrollment.
- **Risk:** The highest-assurance role can be implemented as a collection of dead ends or unsafe generic forms. Users may lose entered Admin work during step-up, mishandle recovery codes, or misunderstand whether recovery restored a factor versus granted authority.
- **Recommendation:** Add Admin/Owner journeys covering activation and each recovery branch. Specify screen sequence, proof requested, generic error behavior, remaining-safe attempts without disclosing secrets, one-time recovery-code presentation/acknowledgement, post-recovery session revocation notice, and exact return behavior after successful step-up.

## EXP-02 — Ordinary OTP UX does not cover resend, expiry, attempt exhaustion, or replacement-code behavior

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The OTP flow must explain all user-visible timer and throttling states without enabling account enumeration.
- **Evidence:** L-01 says only “nhập email roster và nhận OTP”; Section 3.2 starts after successful OTP. There is no state for delivery pending, resend cooldown, code expiry, invalid code, attempt exhaustion, issue throttling, or a newly issued code invalidating the old one.
- **Risk:** Users may repeatedly request codes, submit a superseded code, or encounter an unexplained lockout. Different entry intents may accidentally reveal different account/role states through copy or timing.
- **Recommendation:** Define one shared non-enumerating OTP component: masked destination acknowledgement, resend countdown/action, expiry time, invalid/superseded-code copy, attempt exhaustion, throttle recovery time, paste/autofill behavior, and safe return to email entry.

## EXP-03 — Matching exception journeys are named in navigation/state contracts but not operable

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Waitlist, cooldown/opt-out, proposal-problem review, invitation expiry, withdrawal, and “no candidate” outcomes need actor-specific screens and next actions.
- **Evidence:** L-03 stops at selecting one candidate. P-02 includes “Báo vấn đề với hồ sơ dự án,” but does not describe the paused state or what either party sees next. There is no journey for a request entering waitlist, reappearing for selection, expiring, encountering cooldown/opt-out, or being closed as proposal unavailable. Section 7 lists generic state categories only.
- **Risk:** These are normal branches, not rare technical failures. Users may think a request disappeared, blame a non-responsive candidate during an Admin pause, or retry an ineligible pair without understanding the available action.
- **Recommendation:** Add a matching-exception journey per actor. Show attribution-safe reason, current deadline/remaining-time preservation, affected invitation/request, actions available now, notification on resume/closure, slot revalidation outcome, and copy/revise/resubmit behavior after terminal states.

## EXP-04 — Cancellation and mode-change UX is specified only for the professional side

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Both parties need the actions that their authority permits, while making unilateral professional mode choice and Admin-only late handling unambiguous.
- **Evidence:** P-04 describes professional mode change and late-cancellation support. L-05 only lists meeting stages and gives the leader no cancel, late-cancel request, reason, consequence preview, or mode-change visibility flow.
- **Risk:** The leader can be unable to exercise an authorized cancellation, may assume the group can approve a professional mode change, or may not understand why logistics changed. Boundary behavior at 12 and 6 hours is not testable from the group journey.
- **Recommendation:** Add leader and professional subflows for self-cancel, late-cancel request, unilateral mode change, Admin incident change, replacement failure, and final-six-hour immutability. For each, show actor, cutoff, required reason, notification, resource cleanup consequence, and next state.

## EXP-05 — “Timeline/audit-safe history” on every object lacks a relationship-scoped visibility contract

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** History views must be projections tailored to actor, active context, relationship, and object state; they must not be a generic view of internal audit events.
- **Evidence:** Section 7 requires every object detail to show “Timeline/audit-safe history.” Sections 5.5 and 6.5 involve sanctions, reports, appeals, provider incidents, and Admin findings, but the specification does not say which event fields each actor can see or how private feedback/evidence/provider details are removed.
- **Risk:** A generic timeline component can leak report authorship, private evidence, Admin reasoning, provider errors, other-context data, or sensitive authority/session events.
- **Recommendation:** Define separate participant-history and Admin-history projections. For each object/state, list visible event categories and safe fields; redact internal IDs, private content, unrelated context, provider secrets, and denial details. Empty/hidden history must not confirm that a protected event exists.

## EXP-06 — Session expiry and step-up do not define safe preservation for multi-step forms

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Long forms must have a deterministic preservation policy across expiry and re-authentication.
- **Evidence:** Section 3.3 says draft text “có thể” be kept locally when it has no secret/access-bearing URL. L-02 contains a five-step request with a Drive URL, A-02 has a multi-stage import, A-03/A-05 contain reason/evidence fields, and A-06 requires exact-change step-up. The artifact does not specify which fields persist, whether files are retained, or where the user returns.
- **Risk:** Users can lose substantial work without warning, or a client may persist access-bearing URLs/evidence locally contrary to the stated condition. Replaying a stale confirmation after re-authentication can also mutate the wrong object revision.
- **Recommendation:** Add a per-form preservation table. Persist only explicitly safe fields, never file handles/secret-bearing URLs/sensitive evidence; show what cannot be restored; return to a fresh server-authorized review step; revalidate object version and consequences before commit.

## EXP-07 — Roster recipients have no defined logistics communication experience

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Non-authoritative roster members need a precise email/Calendar information contract and failure/update behavior even though they have no application authority.
- **Evidence:** The information architecture and journeys contain no roster-member route or communication view. Section 9 only says member delivery problems create one notice for the leader; L-07 shows delivery state but does not define the member-facing invitation/update/cancel content or whether a member must log in.
- **Risk:** Implementations may accidentally include proposal/private data, send an unusable app deep link, omit changed-room/Meet details, or imply that a roster member can accept/cancel the meeting.
- **Recommendation:** Specify that roster recipients need no product login and receive logistics-only messages. Define exact minimum fields, calendar update/cancel semantics, immutable attendee snapshot wording, no-authority wording, safe fallback when Calendar/email fails, and the leader-facing remediation action.

## EXP-08 — Acceptance journeys omit explicit permission, expiry, and accessibility boundary evidence

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Acceptance journeys must exercise the UX principles that are easiest to regress: wrong-context denial, deadline boundary replacement, async focus announcements, zoom, and keyboard operation.
- **Evidence:** Section 12 lists eight happy/exception business journeys, but none explicitly covers zero-context login, wrong-context/back navigation, session expiry with a draft, a button changing at `now >= deadline`, or keyboard/screen-reader/200%-zoom completion of the slot matrix and Admin table flow.
- **Risk:** A walkthrough can pass all listed journeys while the stated permission, deadline, and WCAG contracts remain unverified.
- **Recommendation:** Add acceptance journeys for context denial/back navigation, session expiry and safe draft restoration, exact deadline boundary/race, and keyboard-only + 200% zoom completion of the longest Leader and Admin flows with focus/live-region assertions.
