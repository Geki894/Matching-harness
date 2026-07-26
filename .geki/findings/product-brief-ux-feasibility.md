# UX Feasibility and Security Review — Product Brief

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `5547e043b10f1d8955dd84855ef939787a28b846be426caaa7416100a9eb3b32`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `8d4216c1d2a7f66f04b21f7c11f2ffae25a1ea7070629c8912bbe2c9f2e01b4e`
- Lens: UX feasibility/security
- Scope note: This review accepts the explicit desktop/laptop-only and no-phone constraint. It does not recommend a responsive phone workflow.

## Finding UXF-01 — The viewport gate has an unresolved browser-zoom accessibility boundary

- **Severity:** Medium
- **Requirement:** Define testable behavior for the laptop gate at the CSS-width boundary, during resize, and when browser zoom reduces a target laptop's CSS viewport below 1024 pixels.
- **Evidence:** Line 33 targets `1366 x 768`, permits the application at 1024 CSS pixels and above, and replaces it with an unsupported-device screen below 1024 CSS pixels. It also correctly forbids user-agent sniffing. The brief does not state whether a user on the target laptop who increases browser zoom and crosses the CSS threshold is intentionally locked out, nor whether the gate covers the public landing page, authentication routes, and authenticated shell consistently.
- **Risk:** Browser zoom changes the reported CSS viewport. On a 1366-pixel-wide laptop, sufficiently high zoom can trigger the unsupported-device screen even though the user is on a supported laptop and may be zooming for accessibility. Separate route-level interpretations can also leave login or partial workflows reachable while the authenticated shell is gated.
- **Recommendation:** Add acceptance examples for 1023, 1024, and 1366 x 768 CSS viewports; dynamic resizing; and browser zoom on the target laptop. Define one route policy for the landing page, authentication, and authenticated application. If the hard 1024 CSS-pixel gate remains, explicitly accept the zoom consequence and make the Vietnamese gate screen keyboard/screen-reader accessible without exposing a partial workflow.
- **User decision required:** Yes — decide whether browser zoom that pushes the CSS viewport below 1024 must hard-block the workflow or whether an accessibility exception/alternate supported layout is allowed.
- **Confidence:** High

## Finding UXF-02 — “Performant,” reduced motion, and static fallback are not yet testable

- **Severity:** Medium
- **Requirement:** Convert the animated-hero direction into measurable performance and accessibility acceptance criteria.
- **Evidence:** Line 42 requires an original SVG/CSS motion scene that is “performant,” has a static fallback, and respects `prefers-reduced-motion`. It does not define a performance budget, reference browser/hardware, the conditions that select the static fallback, or whether reduced-motion/static presentations preserve the same information and calls to action.
- **Risk:** A visually compliant implementation can still consume excessive CPU/GPU, cause frame drops or input delay on the stated 1366 x 768 laptop, continue animating offscreen, or remove meaningful content for users requesting reduced motion. “Static fallback” can be implemented as an unverified code path that never activates.
- **Recommendation:** Define a representative target laptop/browser and a small measurable budget for page-load and runtime responsiveness. Require transform/opacity-oriented animation, bounded scene complexity, pause when offscreen or hidden, and no dependency on animation for understanding or navigation. Specify that `prefers-reduced-motion: reduce` renders a deliberate non-animated end state, while asset/style/runtime failure still leaves equivalent Vietnamese content and role entry points. Test both branches in automation and on the target laptop.
- **User decision required:** No — these criteria operationalize the stated intent without changing it.
- **Confidence:** High

## Finding UXF-03 — FPT recognition depends on an undefined asset-authorization decision

- **Severity:** Medium
- **Requirement:** Establish the allowed FPT asset and brand-provenance set before visual implementation.
- **Evidence:** Line 40 requires immediate FPT recognition and contemporary campus/startup imagery, but permits official FPT marks only “if an authorized asset is supplied.” The brief does not identify an authorized source, approver, usage constraints, or a confirmed no-logo fallback. The zero-cost requirement in line 27 also rules out assuming a paid stock-asset license.
- **Risk:** The design can be blocked late waiting for a logo or photography, use an unofficial/downloaded mark with unclear rights, or imitate official branding closely enough to imply institutional endorsement. Different implementers can also make incompatible judgments about what “authorized” means.
- **Recommendation:** Before UX/Architecture readiness, record a small asset manifest containing source, owner/approver, license or permission, allowed transformations, and repository location. Make the binary decision explicit: either use the supplied authorized official mark under its rules, or use no official mark and rely on original geometry, licensed/original imagery, the specified palette, and a clear course-demo affiliation statement.
- **User decision required:** Yes — confirm whether an authorized official FPT mark/brand kit will be supplied; otherwise approve the no-official-logo fallback.
- **Confidence:** High

## Finding UXF-04 — The Vietnamese-only rule lacks an ownership boundary for provider and browser surfaces

- **Severity:** High
- **Requirement:** Define which user-visible surfaces must be Vietnamese and how unavoidable third-party/provider text is handled.
- **Evidence:** Line 39 says every user-facing label, message, notification, empty state, validation error, heading, and help text is Vietnamese and that English implementation terms never leak. The product also relies on transactional email, Google Calendar/Meet, browser form behavior, and provider/API failures (lines 28–31 and 43). The brief does not distinguish application-owned copy from Google/provider-owned UI or specify locale, date/time, validation, and error-message handling.
- **Risk:** The absolute requirement is infeasible if it includes Google-owned pages or provider-generated messages, while an unspecified exception can leak raw English API errors, browser-native validation text, status enums, email subjects, or English date/time formatting into the application and demo.
- **Recommendation:** Define an explicit copy boundary. Require all application-owned web UI, email templates, Calendar event fields authored by the application, validation, empty/loading/error states, and support text to use reviewed Vietnamese with `vi-VN` formatting. Map provider errors to stable Vietnamese product messages and log only safe technical details. Avoid relying on browser-native validation copy. Identify unavoidable third-party-owned surfaces by name and either configure their supported Vietnamese locale or approve them as external exceptions. Add a release scan for visible internal keys/status values and an end-to-end Vietnamese-copy checklist.
- **User decision required:** Yes — approve whether Google/provider-owned surfaces are outside the Vietnamese-only guarantee or are a blocking localization requirement.
- **Confidence:** High

## Finding UXF-05 — Real-account demo egress is not safely connected to suppressed seeded fixtures

- **Severity:** High
- **Requirement:** Define a fail-closed demo egress policy that allows the required live authentication/email/Calendar proof only for explicitly controlled accounts.
- **Evidence:** Line 43 requires real authentication and real application actions through controlled test accounts. Line 754 requires controlled real inboxes and a live end-to-end flow. Line 756 says seeded demo records suppress real email, Calendar, room, and storage effects by default. The brief does not specify how selected demo records are safely armed for real email/Calendar effects without enabling all fixture side effects, nor does it require an exact recipient allowlist or an emergency disarm control.
- **Risk:** An implementation may either keep effects suppressed and fail the live-demo acceptance path, or broadly enable fixture outboxes and send OTPs, notifications, or Calendar invitations to unintended addresses. Rehearsal retries can create duplicate external events and messages, and use of the personal university organizer can leave residual demo artifacts unless the activation boundary and cleanup are explicit.
- **Recommendation:** Require a deployment-level demo egress mode that defaults to deny, permits only exact pre-approved test inboxes and the configured organizer, rejects any non-allowlisted recipient before provider submission, and records each outbound attempt. Make fixture side effects opt-in per approved live-demo cohort rather than globally enabled. Add a pre-demo dry run, one-step disarm, idempotent event/message behavior, post-demo token/session revocation where applicable, and deterministic cleanup verification for external events and application data.
- **User decision required:** No — this is a safety control for the already approved controlled-account demonstration.
- **Confidence:** High

## Review conclusion

The requested UX direction is feasible within the stated desktop/laptop-only, zero-cost course scope if the five gaps above are resolved before implementation readiness. The SVG/CSS hero and no-logo fallback are technically achievable without paid runtime services. The highest residual risks are the impossible-to-verify absolute Vietnamese guarantee across third-party surfaces and the missing fail-closed bridge between suppressed fixtures and the intentionally live email/Calendar demonstration.
