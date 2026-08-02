---
name: geki-status
description: Legacy-disabled Geki status workflow for Mentor Booking. Report Git and implemented product scope only.
---

## Project override — legacy disabled

Do not inspect Geki execution state or gates. Report current branch, latest commit, implemented user flows, known blockers, and proportionate test evidence. The instructions below are historical and must not be followed.

# Geki Status

Read planning state, execution state, current delivery slice, finding registry, events, lock, architecture, handoff, Git, and available GitHub status. Do not change them.

Report:

- Delivery profile, planning stage, artifact status, review round, pending decisions, and next action.
- Current delivery slice, open findings by severity, execution phase, and run status.
- Selected Epic/Story scope and current gate.
- Current branch and whether the worktree is clean.
- Passed, failed, and missing evidence.
- Repair attempts grouped by failure signature.
- Pull request and GitHub Actions state when `gh` is available.
- Pending clarification or external blocker.

Distinguish `unknown` from `failed`. Never turn absent evidence into success.
