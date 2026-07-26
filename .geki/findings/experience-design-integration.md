# EXPERIENCE/DESIGN review integration

- Integrated artifacts: `_bmad-output/EXPERIENCE.md`, `_bmad-output/DESIGN.md`
- Source findings:
  - `.geki/findings/experience-product-domain.md`
  - `.geki/findings/experience-ux-flow.md`
  - `.geki/findings/design-ux-visual.md`
  - `.geki/findings/design-feasibility-accessibility.md`

## Integrated EXPERIENCE changes

- Added complete ordinary OTP and Admin/Owner activation, login, step-up and recovery journeys.
- Added deterministic draft-preservation rules.
- Added actor-specific matching exceptions, proposal review, invitation/counter expiry and withdrawal.
- Added Leader cancellation, late-cancellation, professional mode-change visibility, recovery terminal and replacement-chain journeys.
- Added complete Leader-transfer terminal states and feedback-clock consequences.
- Added appeal eligibility/version/lock/overdue/decision lifecycle.
- Split participant and Admin history projections to prevent audit leakage.
- Defined logistics-only roster-member communication.
- Expanded acceptance journeys across authority, deadline, recovery, accessibility and privacy boundaries.

## Integrated DESIGN changes

- Replaced unsafe standalone semantic colors with tested foreground/background pairs while retaining FPT orange as a decorative brand accent.
- Added interaction-state tokens and canonical status mappings.
- Added 200% zoom reflow behavior without introducing a phone-layout commitment.
- Added measurable hero budgets and test branches.
- Reworded slot states so enabled proposal slots cannot be mistaken for professional availability.
- Added accessible-grid, assistive-technology and virtualization contracts.
- Added chart semantics and data-table alternatives.
- Added consequence-dialog overflow, step-up, stale-preview and idempotency states.
- Added safe external-URL inspection and asset provenance/license gates.

## Decisions

No new user decision was introduced. All changes preserve previously approved product rules in the PRD/product brief:

- recovery loses at six hours, no-fault cancels and opens a 24-hour replacement chain;
- expired Leader transfer remains fail-closed and never silently restores the former Leader;
- proposal review pauses remaining invitation time and resumes the same phase after revalidation;
- appeal is one record per sanction version within the approved eligibility window;
- invitation/counter timeout attribution distinguishes candidate non-response from group-caused timeout;
- system font is the safe fallback unless a self-hosted font passes the free-license gate.
