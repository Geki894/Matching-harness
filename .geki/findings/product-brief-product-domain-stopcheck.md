# Product Brief — Product/Domain Stop-Check

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `b53555c27d6cf70c2129694d104f67ee5029a2b439715050e8e165bc3d9b3f53`
- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Packet hash: `437616215b7f8384b86c7535f769f98854c49f7ab29a32b9d40b0b4c449c85fe`
- Scope: feedback `7d + amend 24h`, historical authority, appeal `active + 30d / Admin 7d`, ordinary session `24h / 7d / 3`, cleanup/retention matrix, and directly related lifecycle behavior.

## Finding PD-SC-01 — The seven-day Admin appeal target is not a testable deadline or SLO

- Severity: Medium
- Confidence: High
- Requirement: Appeal handling must give implementers and acceptance tests an unambiguous meaning for the stated seven-calendar-day Admin target.
- Evidence: The artifact says an authorized administrator “targets a reasoned decision within seven calendar days,” while separately allowing an appeal to become “overdue” and only requiring its age to remain visible (line 899). It does not define whether seven days is a state-machine deadline or an operational SLO, nor the required result when that point is crossed.
- Risk: Implementations can all satisfy the prose while producing materially different behavior: a hard deadline, an indefinitely pending appeal with only a badge, or an escalation workflow. A test cannot determine pass/fail at `submitted_at + 7 days`, and operational reporting has no denominator or success threshold if the statement is intended as an SLO.
- Recommendation: Choose one explicit contract. If it is a hard service deadline, define the authoritative instant and boundary, required overdue transition/escalation, and confirm that the sanction remains in force. If it is an operational SLO, label it non-state-changing and define the measured cohort, clock, target percentage, and overdue queue behavior.
- Needs user decision: Yes — hard deadline versus operational SLO is a product-policy choice.

## Stop-check result

No other material contradiction or non-testable gap was found in the requested scope:

- Feedback submission ends at `meeting_end + 7 calendar days`; amendment is limited to 24 hours from first submission and may not exceed the same seven-day cutoff (line 682).
- Group-side historical authority moves to the currently active leader; the accepted professional retains only object-scoped historical capability through revoke/sanction until the cutoff, with account disablement still blocking authentication (line 682).
- Appeal filing remains open while a sanction is active and through 30 calendar days after end/lift; a pending or overdue appeal does not suspend the sanction (line 899).
- Ordinary sessions define a 24-hour inactivity timeout, immutable seven-day absolute lifetime, and a maximum of three concurrent sessions, with authority changes winning concurrent mutations (line 139).
- The course cleanup/retention matrix states deterministic boundaries for external demo resources, fixture content, proposal/evidence URLs, notes, audit, and test-account identifiers, plus idempotency and open-case/appeal protection (lines 799–806).

## Residual risk

This is a narrow stop-check of the specified policy changes, not a claim that the full Product Brief is globally risk-free. Remaining implementation detail should be resolved in Architecture/Story acceptance criteria without weakening these packet contracts.
