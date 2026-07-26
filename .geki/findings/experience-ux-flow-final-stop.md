# EXPERIENCE final stop — UX flow

- Packet: `.geki/review/spec/EXPERIENCE.md-ux-flow-final-stop.json`
- Artifact: `_bmad-output/EXPERIENCE.md`
- Lens: `ux-flow-final-stop`
- Packet verified before and after review: valid
- Result: **REVISE — 2 material findings remain**

## EXP-FS-01 — Forgot-password journey still has no explicit proof or screen sequence

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The privileged recovery experience must specify exactly what an Admin proves, in what order, and what safe path remains when a required factor is unavailable.
- **Evidence:** Section 3.5 gives explicit sequences for activation, sign-in, step-up, lost TOTP, and sole-Owner recovery. “Quên password” only says to use “quy trình khôi phục đã cấu hình,” then mentions session revocation. No mailbox screen, second-factor/recovery-code screen, new-password screen, invalid/expired/throttled states, or all-factor-loss route is defined.
- **Risk:** Separate Stories can implement incompatible or circular recovery flows, or leave an Admin at a dead end after mailbox verification when TOTP is also unavailable.
- **Recommendation:** Replace the indirect reference with an explicit journey: mailbox proof → current TOTP or unused recovery code → new password → confirmation/session revocation → Admin login. Define invalid/expired/throttled states and route total factor loss to the bounded support/sole-Owner operator recovery path without granting authority.

## EXP-FS-02 — Appeal remains available after sanction expiry, but its access path exists only in the sanctioned context

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The appeal action must remain discoverable and authorized for the full stated eligibility window.
- **Evidence:** P-05 places the notice, appeal, appeal status, and history inside `Sanctioned context`, while the same section permits filing until 30 days after the sanction ends or is lifted. Once the sanction ends, the artifact does not state where the restored normal context exposes sanction history or the still-eligible appeal CTA. Acceptance journey 14 does not identify that destination.
- **Risk:** The UI can remove the only appeal entry point while the user is still eligible, making the 30-day post-sanction right unusable.
- **Recommendation:** Add a `Lịch sử xử lý và kháng nghị` destination to the restored normal context for the full eligibility period. Show the exact sanction version, filing deadline, current appeal state, and CTA only when eligible; after cutoff retain read-only history/support without the CTA.

## Closed areas

The prior material UX findings concerning ordinary OTP states, matching exceptions/cooldown, cancellation and mode-change symmetry, timeline visibility, draft preservation, roster-recipient communications, deadline/accessibility acceptance journeys, leader-transfer clock behavior, proposal-review deadline, sanctioned historical closure, and terminal appeal outcomes are closed in this revision.
