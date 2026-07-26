# EXPERIENCE closure stop — UX flow

- Packet: `.geki/review/spec/EXPERIENCE.md-ux-flow-closure-stop.json`
- Artifact: `_bmad-output/EXPERIENCE.md`
- Lens: `ux-flow-closure-stop`
- Packet verified before and after review: valid
- Result: **PASS**

## Closure verification

### Forgot-password proof and sequence

Closed. Section 3.5 now defines:

- Admin email entry and non-enumerating mailbox OTP;
- current TOTP or one unused recovery code as the additional proof;
- new-password entry;
- revocation of all prior sessions;
- return to Admin login;
- invalid, expired, replaced, and throttled states with safe next actions;
- controlled support for non-Owner total-factor loss;
- bounded Deployment Operator recovery for a sole Owner;
- an explicit rule that recovery does not grant authority without the required proof.

This is a testable user-visible sequence and no longer delegates the core journey to an unspecified configuration.

### Post-sanction appeal entry

Closed. Sections 2.2, 2.3, and P-05 now provide:

- a normal-context `Lịch sử xử lý và kháng nghị` destination for group and professional contexts;
- exact sanction version, effective/end/lift time, filing deadline, appeal state, and eligibility-bound CTA;
- a dashboard/context notice until filing or window closure;
- read-only history/support after the 30-day filing cutoff;
- acceptance journey 14 explicitly verifying that the CTA remains available after sanction expiry and disappears only after the deadline.

The stated post-sanction appeal right now has a discoverable and testable access path.

## Regression scan

No material regression was found in the surrounding authentication, context authorization, sanction-session closure, appeal-state, navigation, deadline, accessibility, or content contracts.

## Residual risk

- Recovery non-enumeration, factor rotation, session revocation, and all-factor-loss routing must still be verified with server-side authorization and boundary tests; screen copy alone is not sufficient.
- Post-sanction appeal visibility must be tested at the exact end/lift and 30-day boundaries, including accounts with multiple contexts and group leader transfer.

These are downstream verification risks, not unresolved EXPERIENCE findings.
