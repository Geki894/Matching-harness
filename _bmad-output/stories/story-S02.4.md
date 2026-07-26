# S02.4 — Eligibility, ranking và candidate evaluation

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E02](../epics/epic-E02.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S02.4.yaml](../../.geki/spec/stories/S02.4.yaml)

## Goal

trả ranked Mentor/Investor cards có fit explanation và relevance coverage.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S02.3

## Requirement ownership và handoff

- Owned requirements: FR-MAT-01..05, FR-MAT-07..09, FR-PRO-09
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S02.3 approved acceptance + source hash
- Handoff from: S02.3 approved contract/result
- Handoff to: S02.5 consumes S02.4 result; S07.5 consumes S02.4 result

## Executable acceptance scenarios

### AC1

Given active request and profile pool; when eligibility runs; then requested role/context, active/accepting, taxonomy, sanction, self-match, cooldown7d and opt-out30d filters are deterministic and private exclusion reasons are not leaked.

### AC2

Given eligible profiles; when rank query runs repeatedly; then stable tie-break and fit explanation are identical; reliability is supporting only and relevance/evaluation/explanation coverage denominators are recorded.

### AC3

Given Leader select/skip; when evaluate candidate; then select records relevant, skip requires not-relevant reason/optional note, tried candidate excludes this request, exhausted pool creates 14d waitlist and expiry returns pending-selection without auto-dispatch.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S02.3; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S02.5, S07.5.
- Không gọi Brevo/Google provider; E02 chỉ dùng room/in-app provider-neutral path.

## Architecture constraints

- PostgreSQL/RPC là nguồn sự thật cho deadline, exclusion, idempotency và concurrency.
- Room-first slice không phụ thuộc Google và không xác nhận meeting trước resource commit.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/matching
- apps/web/src/modules/scheduling
- apps/web/app
- Owned paths: `apps/web/src/modules/matching/application/s02_4/**`, `apps/web/src/modules/matching/infrastructure/s02_4/**`, `supabase/migrations/*_s02_4_*.sql`, `supabase/tests/s02_4.sql`, `apps/web/app/(app)/s02_4/**`, `apps/web/src/ui/story-s02_4/**`, `tests/e2e/s02_4.spec.ts`
- Allowed read paths: `apps/web/src/modules/matching/**`, `apps/web/src/modules/scheduling/**`, `apps/web/app/**`
- Owned schema objects: `candidate_evaluations`, `matching_suggestions`, `matching_waitlists`, `candidate_opt_outs`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S02.3
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S02.4-AC1 [domain-ui-mutation]: run command.s02_4.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.4-AC2 [domain-ui-mutation]: run command.s02_4.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.4-AC3 [domain-ui-mutation]: run command.s02_4.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.4-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: deterministic unit/property
- Gate/evidence: permission
- Gate/evidence: UI evidence
- Evidence bổ sung: database-migration
- Evidence bổ sung: playwright

## Source artifact hashes

- `_bmad-output/product-brief.md`: `5914de30db7399972178a74c86f9ef2f1707be45627d16f8081c49e29a9ca15d`
- `_bmad-output/brd.md`: `438ffd23a1de5d7658ab0aeed693f34442eeffee1c3d21a2e9cd71556103c95a`
- `_bmad-output/prd.md`: `86e3bd64a2b97fcf698a21c41c809245220d35afd91e61ec47db83813b07ebe5`
- `_bmad-output/EXPERIENCE.md`: `d24dda877a0f4c7769db30eea7182f9c9b83de97491b9781763b80caf54d31df`
- `_bmad-output/DESIGN.md`: `468b403758e0b8236fc4671de07f28a27509b121ef254b73309d0a7d0b57343e`
- `_bmad-output/architecture.md`: `1122cd1a4908a97738a2ef6b18524b3b5874a114b6c3e29769495bc0249ba75d`
- `_bmad-output/epics/index.md`: `e373d721175f1799c377f1b3e94657bc55edfd3714d3986c8e37d2a14e24fae3`
- `.geki/architecture.json`: `2ecb23f1550a41f7bd26ebae39cec6149c2d7d137ef70c90a66205558dc85114`

## Open questions

Không có câu hỏi chặn ở cấp Story. Live provider behavior tuân typed integration-gate evidence, không được suy đoán.
