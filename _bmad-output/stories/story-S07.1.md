# S07.1 — Retention, cleanup và legal-hold engine

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E07](../epics/epic-E07.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S07.1.yaml](../../.geki/spec/stories/S07.1.yaml)

## Goal

dọn dữ liệu/provider resource đúng anchor mà vẫn giữ audit và hold cần thiết.

- Contract kind: `domain-mutation`

## Dependencies

- S03.6
- S03.7
- S03.8
- S04.2
- S05.4
- S06.3

## Requirement ownership và handoff

- Owned requirements: Architecture foundation only; no direct FR owner.
- Shared/cross-cutting: NFR-08 audit owner S01.7; NFR-11 cleanup evidence owner S07.7
- Upstream acceptance refs: S03.6 approved acceptance + source hash; S03.7 approved acceptance + source hash; S03.8 approved acceptance + source hash; S04.2 approved acceptance + source hash; S05.4 approved acceptance + source hash; S06.3 approved acceptance + source hash
- Handoff from: S03.6 approved contract/result; S03.7 approved contract/result; S03.8 approved contract/result; S04.2 approved contract/result; S05.4 approved contract/result; S06.3 approved contract/result
- Handoff to: S07.2 consumes S07.1 result; S07.3 consumes S07.1 result; S07.7 consumes S07.1 result

## Executable acceptance scenarios

### AC1

Given retention class anchor/hold version from domain owner; when fake-clock due selection runs; then bounded cleanup job selects only unheld due rows and dry-run lists exact DB/provider effects.

### AC2

Given cleanup versus hold/reopen race; when CAS commits; then one winner, held evidence remains, completed deletion writes safe tombstone/audit and retry is idempotent.

### AC3

Given provider partial cleanup; when adapter returns ambiguous/failure; then local evidence is not erased prematurely, residual incident/retry state records receipt and bounded terminal outcome.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.6, S03.7, S03.8, S04.2, S05.4, S06.3; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.2, S07.3, S07.7.
- Không thêm product feature mới để làm rehearsal PASS.

## Architecture constraints

- Course fixture egress disarmed mặc định và không lẫn metrics/history thật.
- Free-tier gate, cleanup, security, accessibility và deployment evidence phải tái lập được.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/demo-operations
- docs/operations
- packages/test-fixtures
- Owned paths: `apps/web/src/modules/demo-operations/application/s07_1/**`, `apps/web/src/modules/demo-operations/infrastructure/s07_1/**`, `supabase/migrations/*_s07_1_*.sql`, `supabase/tests/s07_1.sql`
- Allowed read paths: `apps/web/src/modules/demo-operations/**`, `docs/operations/**`, `packages/test-fixtures/**`
- Owned schema objects: `cleanup_jobs`, `cleanup_tombstones`
- Consumed schema objects (read/write only qua owner contract): `retention_holds` (owner S05.4)
- Migration predecessors: S03.6, S03.7, S03.8, S04.2, S05.4, S06.3
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S07.1-AC1 [domain-mutation]: run command.s07_1.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S07.1-AC2 [domain-mutation]: run command.s07_1.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S07.1-AC3 [domain-mutation]: run command.s07_1.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- Gate/evidence: retention boundary
- Gate/evidence: hold race
- Gate/evidence: provider partial cleanup
- Evidence bổ sung: database-migration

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
