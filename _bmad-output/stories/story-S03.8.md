# S03.8 — Wrong-recipient containment và conference recreation

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E03](../epics/epic-E03.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S03.8.yaml](../../.geki/spec/stories/S03.8.yaml)

## Goal

chặn tiếp tục lộ logistics/resource khi membership/authority bị revoke theo capability branch.

- Contract kind: `security-containment`

## Dependencies

- S03.7
- S04.3
- S04.7

## Requirement ownership và handoff

- Owned requirements: FR-NOT-10
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S03.7 approved acceptance + source hash; S04.3 approved acceptance + source hash; S04.7 approved acceptance + source hash
- Handoff from: S03.7 approved contract/result; S04.3 approved contract/result; S04.7 approved contract/result
- Handoff to: S06.5 consumes S03.8 result; S06.4 consumes S03.8 result; S07.1 consumes S03.8 result; S07.4 consumes S03.8 result

## Executable acceptance scenarios

### AC1

Given membership/profile epoch revoke and frozen recipient/resource generation; when containment starts; then future delivery fences atomically and state becomes containing before provider calls.

### AC2

Given online event; when attendee removal returns and read-back proves target absent; then containment records proof and may retain resource; without proof it fences old generation, recreates event/conference for valid snapshot, withholds confirmed projection until usable replacement and records old-resource cleanup.

### AC3

Given room-only branch; when revoke; then no conference is created, participant/logistics/room visibility updates by epoch and terminal contained|residual state is recorded.

### AC4

Given provider ambiguity/late callback; when generation mismatch occurs; then callback is ignored or compensated with STALE_PROVIDER_GENERATION, residual exposure creates security incident, and retry is idempotent.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.7, S04.3, S04.7; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S06.5, S06.4, S07.1, S07.4.
- Không tự cấp/revoke domain authority; chỉ project state đã commit bởi domain owner.

## Architecture constraints

- Durable outbox, causal generation và shared provider result contract là bắt buộc.
- Live egress fail-closed theo typed gate outcome và quota ledger.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/communications
- apps/web/src/platform
- supabase/functions/worker
- Owned paths: `apps/web/src/modules/communications/application/s03_8/**`, `apps/web/src/modules/communications/infrastructure/s03_8/**`, `supabase/migrations/*_s03_8_*.sql`, `supabase/tests/s03_8.sql`, `apps/web/src/platform/s03_8/**`, `supabase/functions/worker/handlers/s03_8/**`
- Allowed read paths: `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, `supabase/functions/worker/**`
- Owned schema objects: `recipient_containment_incidents`
- Consumed schema objects (read/write only qua owner contract): `meeting_resources` (owner S03.5), `recipient_delivery_ledger` (owner S03.7)
- Migration predecessors: S03.7, S04.3, S04.7
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S03.8-AC1 [security-containment]: run provider.s03_8.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.8-AC2 [security-containment]: run provider.s03_8.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.8-AC3 [security-containment]: run provider.s03_8.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.8-AC4 [security-containment]: run provider.s03_8.ac4.v1 with the exact provider/generation/quota/clock fixture named in AC4; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.8-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: wrong-recipient scenario
- Gate/evidence: revoke-vs-send race
- Gate/evidence: privacy/security review
- Evidence bổ sung: database-migration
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
