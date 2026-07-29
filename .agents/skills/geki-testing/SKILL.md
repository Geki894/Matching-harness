---
name: geki-testing
description: Batch-first testing checklist for Mentor Booking. Use to choose the smallest proportionate verification after a user-visible implementation batch; never create test loops or Geki gates.
---

## Mentor Booking delivery policy — takes priority

- Finish one coherent user-visible batch before running tests. Do not test after every patch merely because a boundary exists.
- Use one test plan per batch:
  - UI-only: typecheck/lint plus the affected Playwright journey.
  - Migration/RPC batch: apply migrations to the disposable local Supabase database once, then run the affected pgTAP files.
  - Milestone before commit/push: run the full database suite, app checks, and Playwright once.
- Do not reset a database unless the batch changed migrations or a test needs a clean fixture. Never reset repeatedly during diagnosis.
- If infrastructure fails before assertions run, diagnose the infrastructure once; do not rerun the generic suite.
- Fix all findings discovered in the same scan when they share a user journey. Do not invent hardening work outside an agreed Epic.
- Report only the failing command, the cause, and the next action. Do not emit progress checkpoints that end the task.

The test ladder below is reference material, not a mandatory per-patch workflow.

# Geki Testing

Derive tests from acceptance criteria and risk, not implementation shape. Start with the smallest failing test that proves the intended behavior, implement the slice, then expand to boundary and regression coverage.

## Test ladder

1. Static checks: formatting, lint/analyzers, typecheck, secret scan.
2. Focused unit tests for business rules and failure boundaries.
3. Integration tests against the real selected database/ORM and migrations.
4. REST contract/API tests through the application boundary, including authentication, authorization, validation, idempotency where relevant, and failure responses.
5. Real calls to explicitly configured third-party sandbox services and real test email delivery to the allowlisted `GEKI_TEST_EMAIL`; never invent credentials or recipients.
6. Playwright for critical browser journeys when UI behavior exists. Use role/label locators and API-assisted setup when it reduces UI fragility/token use without bypassing the behavior being tested.
7. Full regression, dependency/security checks, independent review, and GitHub Actions.

Mocks are acceptable for focused fault injection, but cannot replace a required real integration. Use unique run IDs for persistent fixtures and preserve database data by default. Never globally clean a shared/non-disposable target; only an exactly identified disposable database/schema owned by the run may be reset after explicit confirmation.

On failure, record a stable signature from gate, command, error class, and relevant location. Repair that signature at most three times; then stop the repair loop and request review/clarification with collected evidence.
