# Authentication/Role Security Final Stop-Check

- Artifact: `_bmad-output/product-brief.md`
- Packet: `.geki/review/spec/product-brief.md-authentication-role-security-final.json`
- Packet verification: passed
- Result: one high-confidence authentication omission remains beyond the explicit open user decisions.

## FARS-01 — Email registration does not define subsequent sign-in or recovery

- Severity: high
- Requirement: An email-created account needs an explicit ongoing authentication and recovery method, distinct from initial mailbox verification.
- Evidence: The supported path is described as “Email registration” using an OTP or magic link “before activating the account.” The brief does not say whether later sign-in is passwordless with a new OTP/magic link, uses a password established after verification, or requires Google linking. It mentions recovery only as an event that invalidates sessions, without defining how recovery is authorized. No open question covers this choice.
- Risk: Implementers may introduce an unreviewed password and reset flow, treat an activation token as a reusable login credential, or build incompatible account-recovery behavior. The result can be account takeover, permanent lockout, or inconsistent security between Google and email-created accounts.
- Confidence: high
- Suggested correction: Add an explicit policy decision choosing passwordless email sign-in, password credentials, or mandatory provider linking after activation. For passwordless sign-in, issue fresh purpose-bound tokens for every login, invalidate prior outstanding tokens after resend or success, and apply the stated abuse controls. If passwords are chosen, define secure password storage, reset, breached-password handling, and reauthentication. Define recovery proof, administrator involvement, audit events, and global session invalidation for either path.
- User decision required: yes — choose the persistent sign-in and recovery model for email-created accounts.
