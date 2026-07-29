---
name: geki-frontend
description: Demo-first frontend checklist for Mentor Booking. Use for Vietnamese desktop web flows, practical UI polish, and one critical journey test per completed batch.
---

## Mentor Booking delivery policy — takes priority

- Build the complete interaction a user can see and operate before polishing hidden architecture.
- Keep all UI and notices in Vietnamese; prioritize desktop/laptop use and realistic safe demo data.
- Reuse the existing visual language. Use Taste/Impeccable guidance only for design judgment, never as a process gate.
- Implement loading, empty, error, permission, and success feedback only when they apply to the active flow; do not manufacture states to satisfy a checklist.
- After a UI batch, run typecheck and the affected Playwright journey. Run the whole browser suite only at a commit/push milestone.
- Do not create worktrees, Geki artifacts, or review loops from frontend work.

The guidance below is reference material, not a mandatory Geki workflow.

# Geki Frontend

Read Architecture, UX/UI artifacts, design tokens, and the Story Contract. Preserve the repository framework and visual language. Do not silently replace an established component system.

## Route by surface

- Landing page or portfolio: apply the curated Taste route for strong visual direction and deliberate composition.
- Dashboard, application, or product UI: apply the curated Impeccable route for information hierarchy, interaction audit, and polish.
- React/Next.js work: apply the pinned Vercel engineering overlay for composition, rendering, accessibility, and performance.
- Mixed surface: choose per route/component and document the split; do not blend incompatible visual systems accidentally.

Pinned upstream inspirations and reviewed versions live in `.geki/distribution/third-party-lock.json`. Geki's wrapper remains authoritative when upstream advice conflicts with approved Architecture or Story scope.

## Definition of done

Implement loading, empty, error, success, validation, permission, and responsive states that apply. Verify keyboard use, labels, focus, contrast, semantic structure, layout stability, and realistic data. Run lint/typecheck/build/unit or component tests, then Playwright for critical user-visible behavior. Prefer stable role/label locators and assert user-observable outcomes; screenshots alone are not proof.

Do not add a new state library, design system, component abstraction, or rendering strategy without demonstrated need and Architecture approval.
