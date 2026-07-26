# S04.6 — People invitation và live-delivery integration

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E04](../epics/epic-E04.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S04.6.yaml](../../.geki/spec/stories/S04.6.yaml)

## Goal

nối claimant/member/professional lifecycle với unified mail/Calendar ledger, không tạo đường gửi riêng.

- Contract kind: `provider-projection`

## Dependencies

- S04.3
- S04.4
- S04.7
- S03.3
- S03.7

## Requirement ownership và handoff

- Owned requirements: FR-NOT-09
- Shared/cross-cutting: FR-NOT-01,03,05,06 owned by S03.3/S03.7
- Upstream acceptance refs: S04.3 approved acceptance + source hash; S04.4 approved acceptance + source hash; S04.7 approved acceptance + source hash; S03.3 approved acceptance + source hash; S03.7 approved acceptance + source hash
- Handoff from: S04.3 approved contract/result; S04.4 approved contract/result; S04.7 approved contract/result; S03.3 approved contract/result; S03.7 approved contract/result
- Handoff to: S07.8 consumes S04.6 result

## Executable acceptance scenarios

### AC1

Given approved claimant/member/professional lifecycle event; when invitation/logistics dispatches; then S03.1/S03.3 outbox/quota/receipt contract is used and authority is never granted merely by accepted email.

### AC2

Given bounce/ambiguous member delivery; when reconcile; then meeting confirmation is not blocked, one actionable Leader notice identifies recipient/error, and Admin is not notified until explicit Leader/professional escalation.

### AC3

Given roster revision; when participant recipient set is built; then new meetings use active roster, existing meeting keeps locked snapshot, first non-account message includes minimal privacy/correction path and live egress requires mail-pass.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S04.3, S04.4, S04.7, S03.3, S03.7; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.8.

## Architecture constraints

- Group/profile ID bất biến; import dùng bounded preview và atomic conflict components.
- Authority đổi bằng versioned transaction; không authorize từ mutable Auth metadata.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/groups
- apps/web/src/modules/professionals
- apps/web/src/modules/administration
- Owned paths: `apps/web/src/modules/groups/application/s04_6/**`, `apps/web/src/modules/groups/infrastructure/s04_6/**`, `supabase/migrations/*_s04_6_*.sql`, `supabase/tests/s04_6.sql`, `apps/web/app/(app)/s04_6/**`, `apps/web/src/ui/story-s04_6/**`, `tests/e2e/s04_6.spec.ts`, `apps/web/src/platform/s04_6/**`, `supabase/functions/worker/handlers/s04_6/**`
- Allowed read paths: `apps/web/src/modules/groups/**`, `apps/web/src/modules/professionals/**`, `apps/web/src/modules/administration/**`
- Owned schema objects: `person_invitations`
- Consumed schema objects (read/write only qua owner contract): `recipient_delivery_ledger` (owner S03.7)
- Migration predecessors: S04.3, S04.4, S04.7, S03.3, S03.7
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S04.6-AC1 [provider-projection]: run provider.s04_6.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S04.6-AC2 [provider-projection]: run provider.s04_6.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S04.6-AC3 [provider-projection]: run provider.s04_6.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S04.6-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S04.6-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: claimant race
- Gate/evidence: bounced invite
- Gate/evidence: roster snapshot e2e
- Evidence bổ sung: database-migration
- Evidence bổ sung: playwright
- Evidence bổ sung: sandbox-api
- Evidence bổ sung: email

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
