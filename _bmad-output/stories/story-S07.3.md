# S07.3 — Course fixture operator và exceptional-state demos

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E07](../epics/epic-E07.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S07.3.yaml](../../.geki/spec/stories/S07.3.yaml)

## Goal

seed meeting-end/dispute/sanction/appeal/recovery states nhưng dùng logic thật.

- Contract kind: `domain-mutation`

## Dependencies

- S02.5
- S02.6
- S03.6
- S05.2
- S06.2
- S06.3
- S07.1

## Requirement ownership và handoff

- Owned requirements: Architecture foundation only; no direct FR owner.
- Shared/cross-cutting: FR-DEMO-01..04 owner S01.9
- Upstream acceptance refs: S02.5 approved acceptance + source hash; S02.6 approved acceptance + source hash; S03.6 approved acceptance + source hash; S05.2 approved acceptance + source hash; S06.2 approved acceptance + source hash; S06.3 approved acceptance + source hash; S07.1 approved acceptance + source hash
- Handoff from: S02.5 approved contract/result; S02.6 approved contract/result; S03.6 approved contract/result; S05.2 approved contract/result; S06.2 approved contract/result; S06.3 approved contract/result; S07.1 approved contract/result
- Handoff to: S07.7 consumes S07.3 result

## Executable acceptance scenarios

### AC1

Given immutable demo cohort and Operator; when seed exceptional meeting/dispute/sanction/appeal/recovery state; then real domain commands create it, fixture badge shows and ordinary metrics/history exclude it.

### AC2

Given egress disarmed/armed exact allowlist; when fixture flows run; then fake by default, live only exact recipients/providers, audit records arm window and disarm always wins.

### AC3

Given reset retry; when deterministic reset executes; then fixture baseline returns without touching non-fixture data or hiding previous operator audit.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S02.5, S02.6, S03.6, S05.2, S06.2, S06.3, S07.1; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.7.
- Không thêm product feature mới để làm rehearsal PASS.

## Architecture constraints

- Course fixture egress disarmed mặc định và không lẫn metrics/history thật.
- Free-tier gate, cleanup, security, accessibility và deployment evidence phải tái lập được.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/demo-operations
- docs/operations
- packages/test-fixtures
- Owned paths: `apps/web/src/modules/demo-operations/application/s07_3/**`, `apps/web/src/modules/demo-operations/infrastructure/s07_3/**`
- Allowed read paths: `apps/web/src/modules/demo-operations/**`, `docs/operations/**`, `packages/test-fixtures/**`
- Owned schema objects: none
- Consumed schema objects (read/write only qua owner contract): `fixture_cohorts` (owner S01.9), `fixture_executions` (owner S01.9)
- Migration predecessors: S02.5, S02.6, S03.6, S05.2, S06.2, S06.3, S07.1
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S07.3-AC1 [domain-mutation]: run command.s07_3.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S07.3-AC2 [domain-mutation]: run command.s07_3.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S07.3-AC3 [domain-mutation]: run command.s07_3.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- Gate/evidence: fixture containment
- Gate/evidence: egress negative test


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
