# S03.5 — Selected Calendar capability adapter và online resource swap

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E03](../epics/epic-E03.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S03.5.yaml](../../.geki/spec/stories/S03.5.yaml)

## Goal

hiện thực đúng branch do GATE-CAL-01 chọn và swap phòng/online an toàn.

- Contract kind: `provider-projection`

## Dependencies

- S03.4
- S02.6

## Requirement ownership và handoff

- Owned requirements: FR-MTG-09, FR-MTG-16
- Shared/cross-cutting: FR-MTG-02..04,15 domain owner S02.6; FR-MTG-05..06 gate owner S03.4
- Upstream acceptance refs: S03.4 approved acceptance + source hash; S02.6 approved acceptance + source hash
- Handoff from: S03.4 approved contract/result; S02.6 approved contract/result
- Handoff to: S03.6 consumes S03.5 result; S03.7 consumes S03.5 result; S07.8 consumes S03.5 result

## Executable acceptance scenarios

### AC1

Given GATE-CAL typed branch and S02.6 provisioning meeting; when selected adapter provisions deterministic external ID; then central/delegated creates usable event+conference or room-only marks online unavailable without fake link.

### AC2

Given room↔online mode change before cutoff; when replacement provision succeeds; then generation swap commits and old resource cleans; on failure old usable resource remains and meeting state is unchanged.

### AC3

Given timeout/duplicate/late provider result; when retry <=3 and read-after-write reconcile; then one resource generation wins, compensation removes loser and shared quota/cleanup evidence is recorded.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.4, S02.6; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S03.6, S03.7, S07.8.
- Không tự cấp/revoke domain authority; chỉ project state đã commit bởi domain owner.

## Architecture constraints

- Durable outbox, causal generation và shared provider result contract là bắt buộc.
- Live egress fail-closed theo typed gate outcome và quota ledger.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/communications
- apps/web/src/platform
- supabase/functions/worker
- Owned paths: `apps/web/src/modules/communications/application/s03_5/**`, `apps/web/src/modules/communications/infrastructure/s03_5/**`, `supabase/migrations/*_s03_5_*.sql`, `supabase/tests/s03_5.sql`, `apps/web/app/(app)/s03_5/**`, `apps/web/src/ui/story-s03_5/**`, `tests/e2e/s03_5.spec.ts`, `apps/web/src/platform/s03_5/**`, `supabase/functions/worker/handlers/s03_5/**`
- Allowed read paths: `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, `supabase/functions/worker/**`
- Owned schema objects: `meeting_resources`, `external_event_projections`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S03.4, S02.6
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S03.5-AC1 [provider-projection]: run provider.s03_5.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.5-AC2 [provider-projection]: run provider.s03_5.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.5-AC3 [provider-projection]: run provider.s03_5.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.5-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S03.5-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: provider fake/live contract
- Gate/evidence: swap race
- Gate/evidence: capability-branch e2e
- Gate/evidence: một trong ba typed outcomes của GATE-CAL-01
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
