# S06.5 — Sanction external projection containment

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E06](../epics/epic-E06.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S06.5.yaml](../../.geki/spec/stories/S06.5.yaml)

## Goal

chiếu sanction đã commit sang email/Calendar/room và báo residual access riêng.

- Contract kind: `security-containment`

## Dependencies

- S06.2
- S03.6
- S03.8

## Requirement ownership và handoff

- Owned requirements: Architecture foundation only; no direct FR owner.
- Shared/cross-cutting: FR-ENF-06..08,16 owned by S06.2; FR-NOT-10 owned by S03.8
- Upstream acceptance refs: S06.2 approved acceptance + source hash; S03.6 approved acceptance + source hash; S03.8 approved acceptance + source hash
- Handoff from: S06.2 approved contract/result; S03.6 approved contract/result; S03.8 approved contract/result
- Handoff to: S06.4 consumes S06.5 result; S07.4 consumes S06.5 result

## Executable acceptance scenarios

### AC1

Given committed sanction version; when projection job is enqueued in same causal workflow; then atomic sanction_resource_snapshot records all future meeting/resource IDs and participant epochs at cutoff hash, while concurrent late-create is fenced by sanction epoch.

### AC2

Given snapshot item and capability branch; when cancel/update/fence executes; then per-resource state becomes contained|not-applicable|ambiguous-residual|terminal-residual with provider receipt/generation; domain sanction never rolls back.

### AC3

Given partial/ambiguous provider result; when retry or late callback occurs; then same sanction/resource idempotency key prevents duplicate work, stale generation cannot restore access, and residual incident inventory remains visible to Admin.

### AC4

Given sanction lift/supersession races retry; when worker commits; then it uses bound sanction version, never resurrects closed objects and reports aggregate complete-with-residuals until every snapshot item is terminal.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S06.2, S03.6, S03.8; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S06.4, S07.4.
- Không sửa meeting testimony/outcome để hợp thức hóa enforcement decision.

## Architecture constraints

- Report không tự là finding; sanction do Admin quyết định và domain revoke không rollback vì provider lỗi.
- External residual access luôn thành incident/audit riêng.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/enforcement
- apps/web/src/modules/administration
- apps/web/app
- Owned paths: `apps/web/src/modules/enforcement/application/s06_5/**`, `apps/web/src/modules/enforcement/infrastructure/s06_5/**`, `supabase/migrations/*_s06_5_*.sql`, `supabase/tests/s06_5.sql`, `apps/web/app/(app)/s06_5/**`, `apps/web/src/ui/story-s06_5/**`, `tests/e2e/s06_5.spec.ts`, `apps/web/src/platform/s06_5/**`, `supabase/functions/worker/handlers/s06_5/**`
- Allowed read paths: `apps/web/src/modules/enforcement/**`, `apps/web/src/modules/administration/**`, `apps/web/app/**`
- Owned schema objects: `sanction_projection_jobs`, `sanction_resource_snapshots`, `sanction_projection_incidents`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S06.2, S03.6, S03.8
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S06.5-AC1 [security-containment]: run provider.s06_5.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S06.5-AC2 [security-containment]: run provider.s06_5.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S06.5-AC3 [security-containment]: run provider.s06_5.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S06.5-AC4 [security-containment]: run provider.s06_5.ac4.v1 with the exact provider/generation/quota/clock fixture named in AC4; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S06.5-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S06.5-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: provider containment race
- Gate/evidence: partial-failure incident
- Gate/evidence: branch e2e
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
