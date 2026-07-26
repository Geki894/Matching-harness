# BRD — Product/Domain Stop-Check

- Artifact: `_bmad-output/brd.md`
- Artifact SHA-256: `e2f196e3e7b553c6269eef6ca6885464febd8ca96d93b760eaa22c27906a7d82`
- Packet: `.geki/review/spec/brd.md-product-domain.json`
- Packet hash: `5db745fd45bf2fb4011380a56d393c59b60f1598fdac46be61d188a36abd0162`
- Scope: feedback `7d + amend 24h`, historical authority, appeal `active + 30d / Admin 7d`, ordinary session `24h / 7d / 3`, cleanup/retention matrix, and directly related lifecycle behavior.

## Finding PD-SC-01 — The seven-day Admin appeal target is not a testable deadline or SLO

- Severity: Medium
- Confidence: High
- Requirement: The BRD must give implementers and acceptance tests an unambiguous meaning for the stated seven-day Admin appeal target.
- Evidence: The appeal contract says an authorized Admin “target quyết định trong bảy ngày” (line 336), and the time-rule table repeats “Admin target xử lý appeal | 7 ngày” (line 362). It does not say whether this is a hard state-machine deadline or an operational SLO, and it defines no overdue transition, escalation, or measurable SLO threshold.
- Risk: Different implementations can treat day seven as a required transition, a dashboard warning, or a non-binding aspiration. There is no deterministic acceptance result at `submitted_at + 7 days`.
- Recommendation: Choose one explicit contract. For a hard deadline, define authoritative time/boundary, overdue state or escalation, and confirm the sanction remains active. For an operational SLO, state that it does not change appeal/sanction state and define cohort, clock, target percentage, and overdue queue behavior.
- Needs user decision: Yes — hard deadline versus operational SLO is a product-policy choice.

## Stop-check result

No other material contradiction or non-testable gap was found in the requested scope:

- Feedback submission ends at the seven-day cutoff; amendment is limited to the first 24 hours and never crosses that cutoff (line 302; time rules at lines 357–358).
- Historical group authority belongs to the active leader; the accepted professional retains object-scoped authority through revoke/sanction until cutoff, while account disablement still blocks login (line 302).
- Appeal filing is allowed while the sanction is active and for 30 days after end/lift; appeal does not suspend the sanction (lines 334–338).
- Ordinary sessions define idle 24 hours, absolute seven days, and at most three concurrent sessions per account; authority/access changes revoke affected authority and win at commit (lines 123–124).
- Sanction cascade preserves started historical work and releases Calendar/room/time-hold/proposal resources for future work (lines 321–330).
- The cleanup/retention matrix covers external resources, fixtures, proposal/evidence URLs, meeting notes, audit, and test-account identifiers, and requires idempotent/audited cleanup that preserves open-case/appeal deadlines (lines 432–443).

## Residual risk

This is a narrow stop-check of the specified policy changes, not a claim that the full BRD is globally risk-free. Remaining implementation detail should be resolved in Architecture/Story acceptance criteria without weakening these packet contracts.
