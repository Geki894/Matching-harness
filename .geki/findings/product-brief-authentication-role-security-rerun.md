# Authentication/Role Security Rerun

- Artifact: `_bmad-output/product-brief.md`
- Packet: `.geki/review/spec/product-brief.md-authentication-role-security-rerun.json`
- Packet verification: passed
- Result: five high-confidence omissions remain beyond the explicitly listed policy decisions.

## RARS-01 — Account-link collisions have no supported resolution path

- Severity: critical
- Requirement: The system needs a deterministic, takeover-resistant outcome when Google Sign-In and email registration refer to the same verified address.
- Evidence: The brief forbids silently merging identities by email, but it does not say whether users may link methods, how they prove control of the existing account, or how support resolves a collision or reassigned address. This is not an open question.
- Risk: Rejecting collisions without recovery can lock out legitimate users; ad hoc support merging can transfer approved roles and history to the wrong Google subject; separate accounts can evade suspension and role-review history.
- Confidence: high
- Suggested correction: Add an explicit account-linking policy: require authentication and recent re-verification of the existing account before adding/removing a provider, audit every link change, prohibit email-only support merges, and define manual recovery for reassigned-address conflicts. Add whether multiple login methods are allowed to the policy decisions.
- User decision required: yes — choose whether the MVP supports linked login methods or administrator-assisted collision recovery only.

## RARS-02 — Loss of FPT eligibility is required but not detectable as specified

- Severity: high
- Requirement: A defined authoritative signal and cadence must trigger revocation when an FPT user leaves, is suspended, becomes alumni, or loses eligible status.
- Evidence: The brief says loss of eligibility must revoke the internal role, while domain ownership is only an eligibility signal. It specifies neither a university directory/status integration nor periodic revalidation and has no open decision for eligible populations or departure handling.
- Risk: A still-functioning `@fpt.edu.vn` mailbox can retain student-facing authorization indefinitely after the person is no longer eligible; address recycling can expose the former holder's team and meeting history.
- Confidence: high
- Suggested correction: Add a policy decision naming eligible FPT populations and an architecture requirement for the authoritative status source, revalidation cadence/event, grace period, and reassigned-address recovery. If the MVP has no directory integration, explicitly time-bound the internal role and require administrator renewal.
- User decision required: yes — the university must define eligibility populations and the status source available to the MVP.

## RARS-03 — Magic-link single use can be consumed by email-security scanners

- Severity: high
- Requirement: A passive HTTP fetch must not activate an account or consume the only verification token.
- Evidence: Tokens are short-lived, purpose-bound, and atomically single-use, but redemption semantics are not defined. Automated mail-security systems commonly prefetch links before the recipient opens them.
- Risk: A scanner-triggered GET can consume the token, causing denial of verification; if the GET also authenticates a browser, link preview infrastructure may activate the flow outside the user's intended session.
- Confidence: high
- Suggested correction: Require the link GET to display a non-mutating interstitial and complete verification only after an explicit, CSRF-protected confirmation. Bind completion to the intended flow where practical, invalidate older tokens after resend or success, and provide a safe retry path.
- User decision required: no — this is an implementation-independent security invariant.

## RARS-04 — Primary-email change does not define effects on existing grants and invitations

- Severity: high
- Requirement: Changing the verified primary email must consistently update or revoke every authorization and external projection that depends on the old address.
- Evidence: The brief requires re-verification and session invalidation on email change, but future Candidate Invitations, proposal grants, Calendar attendees, pending notifications, and confirmed meetings may already reference the old address. No transition behavior is specified or listed as a decision.
- Risk: The old mailbox can continue receiving proposal or Meet access after the account changes email, while the new mailbox misses operational messages. A recycled old address can inherit future invitations.
- Confidence: high
- Suggested correction: Define an email-change transition that revokes outstanding address-bound file grants and verification tokens, updates pending invitations/notifications, and reconciles future Calendar attendees or blocks the change until affected meetings are handled. Preserve the prior address only in redacted audit history.
- User decision required: yes — decide whether email changes automatically reconcile future meetings or require administrator review when active work exists.

## RARS-05 — Mentor/investor approval authority and self-approval remain undefined

- Severity: high
- Requirement: Privileged-role activation needs an approver scope, evidence standard, and separation rule in addition to assignment states.
- Evidence: The brief defines role states and requires administrator approval, but it does not identify which scoped administrators may approve, what evidence they evaluate, whether one approver is sufficient, whether approvals expire, or whether an administrator may approve their own mentor/investor role. These choices are absent from the open questions.
- Risk: Any administrator may grant proposal access and invitation authority without evidence, approve their own supply-side role, or leave stale approvals active indefinitely.
- Confidence: high
- Suggested correction: Add a policy decision for approver eligibility, required evidence, one- versus two-person approval, self-approval prohibition, approval expiry/review, and emergency revocation. Enforce the chosen scope as a relationship-aware administrative permission and audit both requester and approver.
- User decision required: yes — the university must select the approval authority and separation policy.
