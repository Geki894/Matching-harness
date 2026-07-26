# Epic/Story dependency final stop

## Verification

- Review packet: `.geki/review/spec/index.md-dependency-final-stop.json`
- Artifact: `_bmad-output/epics/index.md`
- Packet status before report: valid and current.
- Automated dependency check: 47 Story IDs, 47 unique IDs, 0 unknown references, 0 cycles, and 0 missing dependency declarations.

## Decision

**PASS — the Epic/Story index is ready to proceed to individual Story Contracts.**

The review was intentionally limited to the three previously identified blockers and the automated unknown-reference/cycle check.

## Prior issue closure

### 1. Room-only meeting branch

**PASS — closed.**

- S03.7 now distinguishes delivery behavior by meeting branch: online meetings own Calendar event/conference reconciliation, while room-only meetings mark Calendar as not applicable and use in-app/email delivery plus room reconciliation.
- S03.8 now distinguishes rescheduling by branch: online meetings remove, fence, or recreate the Calendar conference projection; room-only meetings do not create or recreate a conference and instead update the participant projection and room logistics.

The former implicit requirement that every confirmed meeting must own a Google Calendar/Meet projection is no longer present.

### 2. S04.4 sizing and ownership

**PASS — closed.**

- S04.4 is now bounded to professional registration, mailbox claim, profile/context capture, invitation/draft/requested lifecycle, and duplicate/collision handling.
- S04.7 owns administrator review, bulk import, activation/rejection/revocation, historical authority, and revoke-race behavior.
- S04.6 declares dependencies on S04.3, S04.4, S04.7, S03.3, and S03.7, preserving the required delivery path without expanding S04.4 again.

The original oversized professional-onboarding story has been split into independently contractible responsibilities.

### 3. S06.2 sizing and external containment

**PASS — closed.**

- S06.2 is now bounded to the domain sanction decision and cascade: warning, temporary or indefinite sanction, impact preview, future-work cancellation, sanctioned-session epoch handling, and non-resurrection.
- S06.5 owns external projection containment across email, Google Calendar/Meet, and room reservations, including branch-specific behavior, residual incidents, retry, and late callbacks.
- S06.4 depends on S06.5, so appeal restoration follows completion of the external containment responsibility.

The original sanction story no longer combines the domain decision with all external side-effect reconciliation.

## Residual implementation notes

These are downstream contract concerns, not blockers to Story Contract authoring:

- Individual Story Contracts should preserve the typed online-versus-room-only branch guards and their branch-specific acceptance gates.
- Split stories that touch shared contracts or migrations should honor their declared predecessor relationships, owned paths, and forbidden-overlap rules.
