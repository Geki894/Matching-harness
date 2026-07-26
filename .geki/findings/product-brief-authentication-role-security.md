# Product Brief Review — Authentication and Role Security

- Artifact: `_bmad-output/product-brief.md`
- Packet: `.geki/review/spec/product-brief.md-authentication-role-security.json`
- Packet verification: passed
- Lens: authentication-role-security

## ARS-01 — Google identity has no stable subject or token-validation contract

- Severity: critical
- Requirement: Google Sign-In must authenticate a stable Google identity from a server-validated OpenID Connect response, not treat an email string or client-supplied profile as the account key.
- Evidence: The brief says to “use Google's verified identity result” but does not require validation of issuer, audience, signature, expiry, nonce/state, or the `email_verified` claim, and does not say that the account is keyed by the provider's immutable issuer/subject pair.
- Risk: An implementation can accept a token minted for another client, trust spoofable client data, or bind authorization to an email address that can change or be reassigned. A later email change could create a duplicate account or transfer access to history and approved roles.
- Confidence: high
- Suggested correction: Require backend OIDC validation of signature, issuer, audience, expiry, nonce/state, and `email_verified`; use `(issuer, subject)` as the Google identity key; store email as a verified, changeable attribute; and require a reviewed relinking flow when Google reports a changed email.
- User decision required: no — these are authentication invariants rather than product-policy choices.

## ARS-02 — Cross-method account linking can enable takeover or duplicate identities

- Severity: critical
- Requirement: Email-registration and Google identities need an explicit, takeover-resistant linking and unlinking policy.
- Evidence: Both authentication paths are supported for the same verified primary email, but the brief does not define what happens when an OTP-created account later uses Google Sign-In with the same address, when an already signed-in user links a provider, or when an address is reassigned.
- Risk: Automatic merge by matching email can attach a new provider subject to an existing approved account; never merging can create duplicate identities that bypass suspension or role-review history. Unsafe unlinking can leave an account without a recoverable authentication method.
- Confidence: high
- Suggested correction: Never silently link solely because email strings match. Require authentication to the existing account plus recent re-verification before adding or removing a login method; record provider subject identifiers and link/unlink audit events; define collision recovery; enforce one active account per institutional person identifier where available; and require manual recovery for reassigned-address conflicts.
- User decision required: yes — decide whether the MVP permits multiple login methods per account or keeps Google and email accounts separate pending administrator-assisted linking.

## ARS-03 — FPT-domain verification is underspecified and can outlive affiliation

- Severity: high
- Requirement: Internal-university eligibility needs exact domain-validation semantics and a lifecycle independent from one-time mailbox control.
- Evidence: A verified `@fpt.edu.vn` account may establish an internal identity, while the brief acknowledges that email verification does not prove professional identity or affiliation beyond the domain. It does not define exact domain canonicalization, use of the Google hosted-domain claim, alumni or suspended accounts, address recycling, or revalidation.
- Risk: Suffix checks can accept lookalike domains, a consumer Google account or alias can be interpreted incorrectly, and a former student or new holder of a recycled address can retain or inherit student-facing privileges and historical access.
- Confidence: high
- Suggested correction: Require an exact canonical `fpt.edu.vn` domain comparison; for Google Workspace identities validate the hosted-domain signal in addition to the verified email; treat the domain as an eligibility signal rather than durable person identity; re-evaluate eligibility on email change, account recovery, and periodic or institution-triggered status updates; and revoke internal roles when eligibility is lost. Prefer an immutable university person identifier if one is available.
- User decision required: yes — the university must define which FPT account populations qualify and how departure, suspension, alumni status, and address reuse affect access.

## ARS-04 — OTP and magic-link controls do not address brute force, mail bombing, enumeration, or prefetch

- Severity: high
- Requirement: Email verification must resist guessing, replay, automated resend abuse, account discovery, token theft, and automated link consumption.
- Evidence: The brief requires only that an OTP or magic link be short-lived and single-use.
- Risk: Attackers can brute-force short OTPs, flood a victim's mailbox, enumerate registered addresses from response differences, or consume a magic link through email-security link scanners before the user opens it. A stolen token can be replayed from another flow or browser if it is not purpose-bound.
- Confidence: high
- Suggested correction: Specify cryptographically random, server-side-hashed tokens; purpose/account/request binding; short expiry; atomic single use; capped attempts; resend cooldown; per-account, IP, and device throttles; non-enumerating responses; abuse monitoring; and invalidation of earlier tokens after resend or success. For magic links, avoid activating the account on a scanner-triggerable GET: open an interstitial and require an explicit same-flow confirmation with CSRF protection.
- User decision required: no — exact numeric limits can be tuned later, but these control classes are mandatory.

## ARS-05 — Privileged-role approval has no enforceable state and revocation semantics

- Severity: critical
- Requirement: Mentor and investor activation must use an explicit role lifecycle whose state is checked on every privileged action, with deterministic effects for rejection, suspension, expiry, and revocation.
- Evidence: Administrator approval is required before publishing availability, proposal access, or invitation acceptance, and role changes are auditable. The brief does not define role states, who may approve whom, whether approvals expire, or what happens to active availability, pending invitations, proposal sessions, meetings, and downloaded access when a role or account is revoked.
- Risk: A revoked mentor can remain matchable, accept an already-issued invitation, reuse a proposal link, or continue through an existing session. Concurrent approval/revocation can race, and an administrator may be able to approve their own supply-side role without review.
- Confidence: high
- Suggested correction: Define role-assignment states such as `requested`, `active`, `rejected`, `suspended`, `revoked`, and optional `expired`, with actor/guard rules and optimistic concurrency or equivalent. Authorization must read current role and account state at request time, not only session claims. Revocation must immediately remove candidate eligibility, block new proposal access and invitation actions, revoke active file grants, and define handling for pending invitations and already-confirmed meetings. Prohibit self-approval unless explicitly accepted and audited.
- User decision required: yes — decide approver eligibility, evidence required, approval duration, self-approval policy, and the disposition of pending or confirmed work after revocation.

## ARS-06 — Administrator identities have no protected bootstrap or stronger authentication boundary

- Severity: critical
- Requirement: Administrator access must not be obtainable through ordinary role request or a single mailbox-verification factor; bootstrap, assignment, recovery, and high-risk actions need a dedicated control boundary.
- Evidence: Administrators can approve mentor/investor roles, manage the organizer, rooms, taxonomies, and audit-relevant configuration, but the brief defines only general Google or email verification and says merely that self-asserted privileged roles cannot activate without required approval. It does not state how the first administrator is created or protected.
- Risk: Compromise of one email account can grant control over privileged-role approvals, proposal access pathways, organizer configuration, and audit investigation. An undefined first-admin flow commonly becomes a hard-coded account, open registration flag, or self-approval path.
- Confidence: high
- Suggested correction: Require administrators to be provisioned from trusted configuration or an institution-managed directory, never by public self-registration. Require MFA or equivalent strong Google Workspace authentication, recent reauthentication/step-up for role approval, organizer credential changes, audit access, and account recovery; define break-glass custody; and audit all administrator assignment and recovery actions.
- User decision required: yes — the university must name the trusted admin source, initial administrators, MFA policy, and break-glass owner.

## ARS-07 — Role activation is not a substitute for resource-level authorization

- Severity: critical
- Requirement: Every protected operation needs server-side, deny-by-default authorization over both role and resource relationship/state.
- Evidence: The brief defines role activation gates and separately leaves team representative permissions, proposal visibility, and note visibility open. It does not require an authorization matrix for ownership, team membership, selected-candidate relationship, invitation state, meeting participation, or administrator scope.
- Risk: An active mentor could access another candidate's proposal by changing an object identifier; a student could operate on another team's request; a removed team member could retain access; or any administrator could read confidential content even when only configuration authority was intended. UI hiding or role-only checks would not prevent these cases.
- Confidence: high
- Suggested correction: Require a PRD authorization matrix for every action and object, including account state, active role, team membership, invitation/meeting relationship, lifecycle state, and scoped administrator capability. Enforce it server-side on every request and file grant; use opaque identifiers without treating them as authorization; re-check permission when issuing or redeeming signed file access; and add negative cross-tenant/cross-team authorization tests.
- User decision required: yes — team delegation and administrator sub-role boundaries require policy, although deny-by-default relationship checks do not.

## ARS-08 — Verification and role changes are not propagated to active sessions

- Severity: high
- Requirement: Email changes, passwordless recovery, account suspension, and role revocation must invalidate or constrain existing sessions promptly.
- Evidence: The brief makes verified email and active role prerequisites and says suspension/revocation are auditable, but it does not define session lifetime, token refresh, session inventory, global logout, or reauthentication after sensitive identity changes.
- Risk: A user whose account or mentor/investor role was revoked can continue using a previously issued session or cached role claim. Changing the primary email can leave the old address usable for recovery or Calendar invitations, while a stolen session remains active.
- Confidence: high
- Suggested correction: Add account and session versioning or equivalent revocation checks; short-lived access tokens with server-checked refresh; global session invalidation on suspension, recovery, primary-email change, or privileged-role revocation; a user-visible session list; and recent reauthentication for linking identities or changing the primary email. Mark a changed email unverified until the new address is verified.
- User decision required: no — session revocation is required to enforce the stated lifecycle; exact time limits may be set in architecture.
