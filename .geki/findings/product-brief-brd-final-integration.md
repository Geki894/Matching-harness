# Product Brief + BRD Final Recheck — Integrator Classification

## Inputs

- `.geki/findings/product-brief-product-domain-final-recheck.md`
- `.geki/findings/brd-product-domain-final-recheck.md`
- `.geki/findings/product-brief-feasibility-security-final-recheck.md`
- `.geki/findings/brd-feasibility-security-final-recheck.md`

## Accepted and applied

- Remove the stale participant-local-timezone statement and keep UTC instants plus `Asia/Ho_Chi_Minh` display/projection.
- Add group-supported meeting modes to request creation and revalidation.
- Add Owner, Admin, Deployment Operator and course evaluator boundaries; the course developer bootstraps the first Owner and the university must designate custodians at handoff.
- Add a global production/no-real-institutional-data promotion gate.
- Clarify live-core versus Deployment-Operator-seeded exception coverage without deleting planned scope.
- Correct sanction cascade for group versus mentor/investor subjects.
- Add professional-role lifecycle and bulk-preapproval semantics already present upstream.
- Add matching relevance/explanation metrics and checkpoint traceability.
- Add administrator recovery-code issuance/acknowledgement.
- Add scoped `sanctioned-session`.
- Add untrusted CSV/XLSX parsing boundary.
- Restrict fixture creation to Deployment Operator and isolate fixture enforcement history while preserving real domain logic.
- Add the already-resolved appeal decision set and provenance contract.

## Resolved by prior user decision

- Conditional delegated mentor/investor Calendar OAuth remains the fallback after central organizer failure; if neither contract passes, Online is unavailable and room-only scheduling remains valid.
- Arbitrary warned Google Drive links remain accepted for the course. Synthetic-only evidence is rejected as a repeated question; production remains blocked on a restricted channel.
- Full scope remains planned. Scope is sequenced into live core, implemented/seeded exception coverage and later polish rather than silently cut.

## User decisions resolved and applied

1. Feedback submission closes seven days after meeting end; amendment lasts 24 hours without exceeding the same cutoff. Remaining group authority follows the active leader, and the accepted professional retains only narrow historical authority.
2. Appeal is available while a sanction is active and for 30 days afterward; Admin targets seven days and pending appeal does not suspend the sanction.
3. Ordinary sessions use 24-hour idle, seven-day absolute, and maximum three concurrent sessions with current/all-device logout and epoch revocation.
4. External resources clean within 24 hours, fixtures within seven days after evaluation, proposal/evidence URLs follow their 30-day rules, and notes/audit retain for 180 days before deletion/anonymization.

## Stop-check refinements applied

- Pending leader transfer pauses the group's remaining feedback/amend window for at most the 48-hour claim period; epoch/version/cutoff checks resolve races.
- Seven-day appeal handling is an operational SLO with overdue alert/reassignment, never automatic denial; one appeal record is allowed per sanction version.
- A fourth ordinary login atomically evicts the oldest active session under the account session epoch.
- Evidence cleanup waits for the final appeal-eligibility window and terminal appeals; feedback, report, sanction, appeal and ordinary domain content use the 180-day terminal retention boundary.

## Deferred

- University audit/investigator retention, legal hold and inter-project data contracts remain production-handoff gates.
