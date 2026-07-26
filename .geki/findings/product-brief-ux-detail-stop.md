# Independent Spec Review: UX Detail Stop-Check

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `c03048be052a89cf9278d0e1d4c6489dd99023ffb58b28f7df511487e3224c4e`
- Review packet: `.geki/review/spec/product-brief.md-ux.json`
- Packet verification at intake: valid
- Scope: only the revised shell, landing, dashboard, visualization, and in-app motion decisions

## UX-DETAIL-01 — The generic sign-in CTA has no defined destination

- Severity: High
- Requirement: Every prominent landing-page sign-in action must route deterministically without collapsing the deliberately separate ordinary-user and administrator authentication paths.
- Evidence: The landing page defines three distinct entry points: group representatives and mentor/investors route through the ordinary email-OTP portal, while administrators route only through the separate password-plus-TOTP entry point (lines 45–49). A generic primary `Đăng nhập` CTA is then required at the top-right and in the final section, but its destination or selection behavior is not defined (line 61). The resolution ledger repeats the CTA placement without resolving its route (line 1050).
- Risk: Implementers may send the generic CTA directly to the ordinary portal and make administrator sign-in hard to discover, send it to the administrator portal and confuse ordinary users, or create an unapproved universal login that contradicts the separated authentication boundary.
- Recommendation: Make both generic CTA instances scroll/focus the same three-entry chooser (recommended), or explicitly define a neutral sign-in selection route that preserves the three existing destinations. Require identical behavior for both CTA placements and a safe return path back to the intended landing section.
- Needs user decision: Yes — choose the generic CTA destination/selection behavior.
- Confidence: High (0.98)

## Closed Decisions

No other direct material contradiction remains in the requested scope:

- The fixed sidebar, top context/notification bar, and light-only theme are consistent between Experience Direction, Initial Scope, and the resolution ledger (lines 71, 886, and 1048–1049).
- The landing section order and explicit absence of a statistics section are consistent (lines 53–61, 884, and 1050).
- Role-dashboard priorities are explicitly assigned to leaders, mentor/investors, and administrators (lines 73–77 and 1051).
- Weekly scheduling matrix, administrator tables, dashboard cards/charts, and non-color interpretation support are aligned (line 79, lines 887–889, and 1052).
- Large promotional motion remains landing-only; authenticated motion is limited to subtle functional transitions with reduced-motion support (line 71 and 1053).

## Review Summary

- Direct material findings: 1
- Needs user decision: 1
- Residual risk: this was a deliberately narrow stop-check and does not re-assess other UX flows or downstream design implementation.
