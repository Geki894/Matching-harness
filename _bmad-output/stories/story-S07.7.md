# S07.7 — GATE-BOM-01 và full rehearsal

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E07](../epics/epic-E07.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S07.7.yaml](../../.geki/spec/stories/S07.7.yaml)

## Goal

chứng minh workload nằm trong free quota với 30% reserve và mọi core gate tương thích.

- Contract kind: `gate-producer`

## Dependencies

- S03.2
- S03.4
- S07.1
- S07.2
- S07.3
- S07.4
- S07.5
- S07.6

## Requirement ownership và handoff

- Owned requirements: NFR-01, NFR-11, GATE-BOM-01
- Shared/cross-cutting: GATE-MAIL-01 and GATE-CAL-01 inputs
- Upstream acceptance refs: S03.2 approved acceptance + source hash; S03.4 approved acceptance + source hash; S07.1 approved acceptance + source hash; S07.2 approved acceptance + source hash; S07.3 approved acceptance + source hash; S07.4 approved acceptance + source hash; S07.5 approved acceptance + source hash; S07.6 approved acceptance + source hash
- Handoff from: S03.2 approved contract/result; S03.4 approved contract/result; S07.1 approved contract/result; S07.2 approved contract/result; S07.3 approved contract/result; S07.4 approved contract/result; S07.5 approved contract/result; S07.6 approved contract/result
- Handoff to: S07.8 consumes S07.7 result

## Executable acceptance scenarios

### AC1

Given dated free-tier plans, exact owners, allowlists, quota ledgers and cleanup engine; when two rehearsals separated >=2h run within 20 mailboxes/8 meetings/day; then retry/ambiguous/bounce and 30% reserve are reconciled to provider/local evidence.

### AC2

Given gate inputs; when final rule evaluates in precedence order; then bom-blocked wins for missing/stale mandatory evidence, incomplete two rehearsals, quota/reserve overflow, paid/card requirement, security failure or cleanup failure; else bom-degraded applies only when all safe fake/room rehearsals pass but GATE-MAIL=mail-failed-degraded; else bom-pass requires GATE-MAIL=mail-pass plus one proved Calendar capability branch (including room-only), 30% reserve and cleanup PASS.

### AC3

Given Supabase pause/OAuth expiry/provider degradation; when fault injected; then prepared-session/fake or room-only behavior is explicit, no paid auto-upgrade/card is used and every resource is scheduled for cleanup.

### AC4

Given run evidence; when finalize; then durable integration_gate_result is exactly bom-pass|bom-degraded|bom-blocked with mandatory check matrix, reasons, timestamps and redacted evidence hashes.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.2, S03.4, S07.1, S07.2, S07.3, S07.4, S07.5, S07.6; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.8.
- Không thêm product feature mới để làm rehearsal PASS.

## Architecture constraints

- Course fixture egress disarmed mặc định và không lẫn metrics/history thật.
- Free-tier gate, cleanup, security, accessibility và deployment evidence phải tái lập được.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/demo-operations
- docs/operations
- packages/test-fixtures
- Owned paths: `apps/web/src/modules/demo-operations/application/s07_7/**`, `apps/web/src/modules/demo-operations/infrastructure/s07_7/**`, `supabase/migrations/*_s07_7_*.sql`, `supabase/tests/s07_7.sql`, `apps/web/app/(app)/s07_7/**`, `apps/web/src/ui/story-s07_7/**`, `tests/e2e/s07_7.spec.ts`, `apps/web/src/platform/s07_7/**`, `supabase/functions/worker/handlers/s07_7/**`
- Allowed read paths: `apps/web/src/modules/demo-operations/**`, `docs/operations/**`, `packages/test-fixtures/**`
- Owned schema objects: `rehearsal_runs`
- Consumed schema objects (read/write only qua owner contract): `integration_gate_results` (owner S03.1)
- Migration predecessors: S03.2, S03.4, S07.1, S07.2, S07.3, S07.4, S07.5, S07.6
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S07.7-AC1 [gate-producer]: run gate.s07_7.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S07.7-AC2 [gate-producer]: run gate.s07_7.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S07.7-AC3 [gate-producer]: run gate.s07_7.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S07.7-AC4 [gate-producer]: run gate.s07_7.ac4.v1 with the exact provider/generation/quota/clock fixture named in AC4; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S07.7-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S07.7-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: produces:GATE-BOM-01
- Evidence bổ sung: database-migration
- Evidence bổ sung: playwright
- Evidence bổ sung: sandbox-api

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
