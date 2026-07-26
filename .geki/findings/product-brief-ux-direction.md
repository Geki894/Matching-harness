# Independent Spec Review: New UX Direction

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `5547e043b10f1d8955dd84855ef939787a28b846be426caaa7416100a9eb3b32`
- Review packet: `.geki/review/spec/product-brief.md-ux.json`
- Lens: UX
- Scope: Vietnamese UI, FPT-recognizable identity, animated public landing, laptop-only target, unsupported-phone gate, and real-account demonstration

## UX-01 — The viewport gate contradicts the device claim and can block supported laptop users

- Severity: High
- Requirement: The laptop-only boundary must admit the supported laptop experience and reject only the deliberately unsupported experience without creating an accessibility dead end.
- Evidence: The course build forbids phone-browser workflow support (line 25), but the actual gate is based solely on a `< 1024` CSS-pixel viewport and labels the result an unsupported device (line 33). Browser zoom, OS scaling, split-screen, or a narrow desktop window can reduce a laptop's CSS viewport below 1024; conversely, viewport width does not establish that the device is a phone. The same paragraph declares 1366 × 768 the primary target while leaving the admitted 1024–1365 range without explicit usability acceptance (line 33).
- Risk: A supported laptop user—especially a low-vision user who zooms—can lose the entire application behind a false device classification. Dynamic resize can also hide an in-progress form, authentication callback, or error without any defined preservation/recovery behavior.
- Recommendation: Describe this as an unsupported viewport, not an unsupported phone/device. Define an acceptance matrix for 1024–1365 and larger widths, browser zoom/OS scaling, initial load, deep links, authentication callbacks, and resize in both directions. Require the gate itself to be keyboard/screen-reader usable, preserve authenticated and unsaved state while masked, explain the minimum window requirement in Vietnamese, and restore the exact prior route/state when the viewport becomes supported. Explicitly decide whether blocking high-zoom laptop use is an accepted course limitation or whether an accessible compact exception is required.
- Needs user decision: Yes — accessibility at high zoom versus the strict no-compact-layout boundary.
- Confidence: High (0.98)

## UX-02 — “Every user-facing string is Vietnamese” has no executable exception model

- Severity: High
- Requirement: The Vietnamese-language rule must identify exactly which visible strings the product controls and which visible values are permitted exceptions.
- Evidence: The displayed product name is the English proper name `Mentor Booking` (line 38), while every user-facing label, status, message, instruction, notification, empty state, validation error, heading, and help text must be Vietnamese (line 39), and the resolution summary calls the entire user-facing interface Vietnamese (lines 1001–1002). The UI also necessarily displays user-authored/imported project names and professional biographies (lines 161 and 381) and third-party proper names such as Google Calendar/Meet (lines 28 and 497). The brief does not distinguish product-authored copy from proper names, user data, imported data, email addresses, or third-party content.
- Risk: “100% Vietnamese” cannot be tested consistently. Teams may translate the fixed product name, reject legitimate user data, leak raw English enum keys, or claim compliance while leaving product-authored English strings in low-frequency error, email, and empty states.
- Recommendation: Define the rule as “all product-authored user-facing copy is Vietnamese” and enumerate allowed visible exceptions: the exact product name, approved organization/product proper names, email/URL values, and user-authored/imported content. Require Vietnamese surrounding context, Vietnamese display labels for every internal status/reason code, a complete string inventory covering web UI and transactional notifications, and tests that reject raw internal keys.
- Needs user decision: Yes — confirm the exact proper-name and user-content exceptions.
- Confidence: High (0.97)

## UX-03 — Public role entry points are not mapped to the materially different eligibility flows

- Severity: High
- Requirement: Every pre-login role entry point must state who it is for, where it routes, and what happens for eligible, ineligible, pending, rejected, and existing multi-role accounts.
- Evidence: The landing page promises clear role-aware entry points before login (line 41). A leader can activate only by claiming an approved roster row (line 158); mentor/investor users may self-register but remain in profile completion and administrator review (lines 160–161); multi-role users require an explicit context selector while administrator authority uses a separate entry point (line 162); and the OTP surface must remain non-enumerating and include delivery/support states (line 178). No landing CTA-to-flow mapping or role-specific eligibility copy is specified.
- Risk: A generic “sign up as…” treatment can promise authority a user cannot obtain, expose a public administrator route as an ordinary role choice, strand existing accounts in the wrong flow, or leak account/roster existence through differing pre-auth messages.
- Recommendation: Add an acceptance table for each landing CTA: Vietnamese label and explanation, destination, eligible actor, existing-account behavior, pending/rejected/revoked state, no-roster/no-invitation state, OTP failure/support state, and return path. Keep the administrator entry visually separate and preserve the uniform non-enumerating authentication response.
- Needs user decision: No — the domain rules already determine the routing.
- Confidence: High (0.96)

## UX-04 — The animated hero has reduced-motion intent but incomplete motion and fallback acceptance

- Severity: High
- Requirement: The animated landing hero must remain understandable, operable, safe, and performant with motion enabled, reduced, paused, unavailable, or failed.
- Evidence: The brief requires a high-impact SVG/CSS motion scene, qualitative laptop performance, a static fallback, and `prefers-reduced-motion` support (line 42). It does not define when the fallback appears, whether animation loops or can be paused, flash/flicker limits, whether the animation is decorative to assistive technology, how its story is conveyed without motion, or a measurable performance/interaction threshold.
- Risk: A looping hero can distract or trigger motion sensitivity even when the user has not configured an OS preference; SVG nodes may create noisy screen-reader output or keyboard stops; failure can obscure the product purpose; and “performant” cannot be accepted objectively on the target laptop.
- Recommendation: Require equivalent Vietnamese text outside the animation, decorative SVG semantics (`aria-hidden`/non-focusable) unless a fully described semantic graphic is chosen, no essential information conveyed only by motion, no disallowed flashing, and either a short self-terminating sequence or a visible Vietnamese pause control. Define the static triggers (`prefers-reduced-motion`, animation/JS failure, and explicit pause), make role CTAs interactive immediately, and set a target-device payload/render/main-thread acceptance budget.
- Needs user decision: No — these rules preserve the stated visual direction.
- Confidence: High (0.95)

## UX-05 — FPT recognition is subjective and lacks brand-safety and color-accessibility acceptance

- Severity: High
- Requirement: “FPT-recognizable” must be testable without fabricating affiliation, and the mandated palette/data visualization must remain perceivable without relying on color alone.
- Evidence: The direction requires immediate FPT recognition through orange, blue, green, white, energetic geometry, imagery, and polished data visualization, while allowing official marks only when an authorized asset is supplied (line 40). No approved visual reference, asset provenance rule beyond the logo sentence, color tokens, contrast requirements, non-color chart encoding, focus-state treatment, or image alternative-text/decorative rules are provided. Visual polish is nevertheless a first-class acceptance surface (line 32).
- Risk: Implementers can produce mutually inconsistent “FPT-like” designs, accidentally create a logo-like lockup that implies official endorsement, or meet the palette direction with unreadable orange/green text, color-only status signals, and inaccessible charts.
- Recommendation: Provide an approved reference board and asset-provenance record; define what may evoke FPT and what must not imitate an official mark or endorsement. Specify accessible color tokens and contrast states, visible keyboard focus, non-color status/chart cues, and alt/decorative treatment for campus imagery. Treat authorization of any official asset as an explicit gate rather than a design assumption.
- Needs user decision: Yes — authorized assets and the acceptable boundary of FPT affiliation require a named reference/owner.
- Confidence: High (0.94)

## UX-06 — The “all demonstrations are real workflows” rule conflicts with permitted seeded demonstrations

- Severity: High
- Requirement: Demo acceptance must distinguish live product actions from fixture-backed starting states so neither is presented as the other.
- Evidence: All demonstrations are required to use real authentication, authorization, data submission, matching, invitation, scheduling, and administration actions, with no bypass or fake navigation (line 43). The accepted demonstration path separately starts feedback from a seeded `awaiting-feedback` meeting (line 751), permits complex branches to be demonstrated from explicitly seeded lifecycle states (line 754), and states that those fixtures are created by an operator command with real external side effects suppressed (line 756).
- Risk: The absolute rule makes a compliant seeded exception demo simultaneously noncompliant, or encourages a fixture-backed transition to be narrated as a live product action. That undermines demo credibility and leaves reviewers without a testable boundary for “real account,” “real workflow,” and “synthetic state.”
- Recommendation: Limit the all-real requirement to the enumerated live main-flow steps. For exception branches, require real account authentication/authorization into an implemented screen, a persistent Vietnamese demo/fixture badge, disclosure of the seeded starting state and suppressed integrations, and no claim that skipped predecessor actions ran live. Add an acceptance checklist naming which steps must execute live and which may begin from fixtures.
- Needs user decision: No — lines 751, 754, and 756 already establish the intended exception.
- Confidence: High (0.99)

## Review Summary

- Material findings: 6
- Needs user decision: 3
- Residual risk: This review is intentionally limited to the newly introduced UX direction and does not re-review the full workflow or domain model.
