# S03.6 — Recovery, replacement và resource-failure workflow

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E03](../epics/epic-E03.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S03.6.yaml](../../.geki/spec/stories/S03.6.yaml)

## Goal

xử lý provider failure mà không tách rời hai phía hoặc xác nhận resource giả.

- Contract kind: `provider-recovery`

## Dependencies

- S03.5
- S02.6

## Requirement ownership và handoff

- Owned requirements: FR-MTG-10..12, FR-MTG-10A
- Shared/cross-cutting: FR-MTG-09 provisioning owner S03.5
- Upstream acceptance refs: S03.5 approved acceptance + source hash; S02.6 approved acceptance + source hash
- Handoff from: S03.5 approved contract/result; S02.6 approved contract/result
- Handoff to: S06.5 consumes S03.6 result; S06.4 consumes S03.6 result; S07.1 consumes S03.6 result; S07.3 consumes S03.6 result

## Executable acceptance scenarios

### AC1

Given provisioning failure; when three automatic retries exhaust; then one recovery incident opens, pairing remains, Admin sees retry/manual verified meet.google.com link/out-of-pool canonical room/new slot-mode actions.

### AC2

Given final-6h recovery; when no verified resource exists at boundary; then no-fault cancel commits once, both sides remain together in notice and replacement window=24h opens.

### AC3

Given mutual replacement acceptance; when new slot>=acceptance+12h; then new meeting/resource ID is created, old meeting never resurrects and generation/compensation handles late callback.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.5, S02.6; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S06.5, S06.4, S07.1, S07.3.
- Không tự cấp/revoke domain authority; chỉ project state đã commit bởi domain owner.

## Architecture constraints

- Durable outbox, causal generation và shared provider result contract là bắt buộc.
- Live egress fail-closed theo typed gate outcome và quota ledger.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/communications
- apps/web/src/platform
- supabase/functions/worker
- Owned paths: `apps/web/src/modules/communications/application/s03_6/**`, `apps/web/src/modules/communications/infrastructure/s03_6/**`, `supabase/migrations/*_s03_6_*.sql`, `supabase/tests/s03_6.sql`, `apps/web/app/(app)/s03_6/**`, `apps/web/src/ui/story-s03_6/**`, `tests/e2e/s03_6.spec.ts`, `apps/web/src/platform/s03_6/**`, `supabase/functions/worker/handlers/s03_6/**`
- Allowed read paths: `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, `supabase/functions/worker/**`
- Owned schema objects: `resource_recovery_incidents`, `meeting_replacements`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S03.5, S02.6
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S03.6-AC1 [provider-recovery]: run provider.s03_6.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.6-AC2 [provider-recovery]: run provider.s03_6.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.6-AC3 [provider-recovery]: run provider.s03_6.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.6-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S03.6-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: retry/generation race
- Gate/evidence: final-6h incident
- Gate/evidence: replacement e2e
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
