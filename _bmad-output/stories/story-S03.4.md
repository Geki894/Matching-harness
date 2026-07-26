# S03.4 — GATE-CAL-01 exact-account Calendar capability spike

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E03](../epics/epic-E03.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S03.4.yaml](../../.geki/spec/stories/S03.4.yaml)

## Goal

đo đúng khả năng của school account và chọn capability branch mà không giả định central organizer chắc chắn hoạt động.

- Contract kind: `gate-producer`

## Dependencies

- S03.1

## Requirement ownership và handoff

- Owned requirements: FR-MTG-05..06, GATE-CAL-01
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S03.1 approved acceptance + source hash
- Handoff from: S03.1 approved contract/result
- Handoff to: S03.5 consumes S03.4 result; S07.7 consumes S03.4 result

## Executable acceptance scenarios

### AC1

Given exact school account, least scopes and cleanup-enabled test calendar; when gate run creates deterministic event/Meet then update/cancel/read-back under timeout/quota/revoke faults; then every check stores redacted evidence and cleans test resources.

### AC2

Given completed checks; when deterministic rule evaluates in precedence order; then central-supported requires every central create/update/cancel/unique-Meet/read-back/quota/revoke/cleanup check PASS; otherwise delegated-eligible requires delegated owner consent/prerequisites plus the same delegated sandbox+cleanup checks PASS; otherwise outcome is room-only with reasons. Exactly one durable outcome is written.

### AC3

Given stale OAuth/testing token or missing cleanup receipt at finalization; when rule evaluates; then affected branch cannot PASS, evidence records expiry/cleanup reason and precedence falls to the next proved branch, finally room-only.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.1; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S03.5, S07.7.
- Không tự cấp/revoke domain authority; chỉ project state đã commit bởi domain owner.

## Architecture constraints

- Durable outbox, causal generation và shared provider result contract là bắt buộc.
- Live egress fail-closed theo typed gate outcome và quota ledger.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/communications
- apps/web/src/platform
- supabase/functions/worker
- Owned paths: `apps/web/src/modules/communications/application/s03_4/**`, `apps/web/src/modules/communications/infrastructure/s03_4/**`, `supabase/migrations/*_s03_4_*.sql`, `supabase/tests/s03_4.sql`, `apps/web/src/platform/s03_4/**`, `supabase/functions/worker/handlers/s03_4/**`
- Allowed read paths: `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, `supabase/functions/worker/**`
- Owned schema objects: `calendar_capability_evidence`
- Consumed schema objects (read/write only qua owner contract): `integration_gate_results` (owner S03.1)
- Migration predecessors: S03.1
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S03.4-AC1 [gate-producer]: run gate.s03_4.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.4-AC2 [gate-producer]: run gate.s03_4.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.4-AC3 [gate-producer]: run gate.s03_4.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.4-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: produces:GATE-CAL-01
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
