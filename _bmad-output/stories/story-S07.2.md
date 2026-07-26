# S07.2 — Observability, alerts, dead-letter và runbooks

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E07](../epics/epic-E07.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S07.2.yaml](../../.geki/spec/stories/S07.2.yaml)

## Goal

operator nhìn thấy và xử lý backlog/provider/auth/cleanup failure.

- Contract kind: `operations-evidence`

## Dependencies

- S03.1
- S06.4
- S07.1

## Requirement ownership và handoff

- Owned requirements: Architecture foundation only; no direct FR owner.
- Shared/cross-cutting: NFR-06 owner S03.1; FR-ADM-02 owner S06.4
- Upstream acceptance refs: S03.1 approved acceptance + source hash; S06.4 approved acceptance + source hash; S07.1 approved acceptance + source hash
- Handoff from: S03.1 approved contract/result; S06.4 approved contract/result; S07.1 approved contract/result
- Handoff to: S07.7 consumes S07.2 result

## Executable acceptance scenarios

### AC1

Given signal catalog/backlog/provider/auth/cleanup thresholds; when synthetic fault trips/clears; then freshness/owner/severity incident and quota-aware critical alert change deterministically.

### AC2

Given user→outbox→provider→reconcile→cleanup correlation; when trace query runs; then every hop or exact missing-link failure is visible without secret payload.

### AC3

Given dead-letter item; when Admin replay/supersede/acknowledge follows runbook; then poison cannot starve queue and all operator actions are audited.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.1, S06.4, S07.1; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.7.
- Không thêm product feature mới để làm rehearsal PASS.

## Architecture constraints

- Course fixture egress disarmed mặc định và không lẫn metrics/history thật.
- Free-tier gate, cleanup, security, accessibility và deployment evidence phải tái lập được.
- Story chỉ tạo evidence/quality artifacts đã nêu; không tạo domain mutation hay schema mới.

## Affected surfaces và parallel ownership

- apps/web/src/modules/demo-operations
- docs/operations
- packages/test-fixtures
- Owned paths: `apps/web/src/modules/demo-operations/application/s07_2/**`, `apps/web/src/modules/demo-operations/infrastructure/s07_2/**`, `supabase/migrations/*_s07_2_*.sql`, `supabase/tests/s07_2.sql`, `apps/web/app/(app)/s07_2/**`, `apps/web/src/ui/story-s07_2/**`, `tests/e2e/s07_2.spec.ts`, `apps/web/src/platform/s07_2/**`, `supabase/functions/worker/handlers/s07_2/**`
- Allowed read paths: `apps/web/src/modules/demo-operations/**`, `docs/operations/**`, `packages/test-fixtures/**`
- Owned schema objects: `operational_incidents`
- Consumed schema objects (read/write only qua owner contract): `dead_letters` (owner S03.1)
- Migration predecessors: S03.1, S06.4, S07.1
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S07.2-AC1 [operations-evidence]: run evidence.s07_2.ac1.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC1; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S07.2-AC2 [operations-evidence]: run evidence.s07_2.ac2.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC2; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S07.2-AC3 [operations-evidence]: run evidence.s07_2.ac3.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC3; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S07.2-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S07.2-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: synthetic trip/clear
- Gate/evidence: trace completeness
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
