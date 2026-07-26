# UX Direction Review — Integrator Classification

- Artifact: `_bmad-output/product-brief.md`
- Inputs:
  - `.geki/findings/product-brief-ux-direction.md`
  - `.geki/findings/product-brief-ux-feasibility.md`

## Accepted and applied

- Define role-specific public landing entry points and authentication destinations.
- Make hero motion decorative, pausable, reduced-motion aware, failure-safe, and measurable on the target laptop.
- Add accessible FPT-inspired color, focus, chart, and imagery rules.
- Distinguish live main-flow actions from visibly seeded exception-state demonstrations.
- Add fail-closed allowlisted demo egress for real email and Calendar effects.

## Needs user decision

Resolved by the user:

1. Browser zoom remains unrestricted. There is no viewport gate or compact/mobile implementation; QA targets laptop/desktop sizes only.
2. All application-authored copy is Vietnamese, with explicit exceptions for product/proper names, provider-owned surfaces, technical values, and user/imported content.
3. No official FPT logo or mark is used; recognition comes from original color, geometry, typography, imagery, and the course context.

## Deferred

- Exact design tokens, component specifications, and asset manifest are finalized in `DESIGN.md`.

## Rejected

- Reintroducing phone support; the user explicitly forbids it for this phase.

## Residual risk

Phone layouts remain untested and unsupported by explicit scope, while zoom behavior depends on the browser's handling of the desktop canvas.
