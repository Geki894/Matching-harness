# S02.6 — Room-first meeting confirmation và in-app lifecycle

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E02](../epics/epic-E02.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S02.6.yaml](../../.geki/spec/stories/S02.6.yaml)

## Goal

final acceptance tạo participant lock + room resource và chỉ sau đó confirmed.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S02.5
- S02.1

## Requirement ownership và handoff

- Owned requirements: FR-MTG-01..04, FR-MTG-07..08, FR-MTG-13..15
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S02.5 approved acceptance + source hash; S02.1 approved acceptance + source hash
- Handoff from: S02.5 approved contract/result; S02.1 approved contract/result
- Handoff to: S03.5 consumes S02.6 result; S03.6 consumes S02.6 result; S05.1 consumes S02.6 result; S07.3 consumes S02.6 result; S07.5 consumes S02.6 result

## Executable acceptance scenarios

### AC1

Given S02.5 final-acceptance handoff, active group/candidate epochs, frozen slot/mode and room capability; when confirm_room_meeting(expected versions,idempotency key); then one transaction locks group/candidate interval, capacity and room, snapshots roster, creates provisioning/resource reservation; any guard failure rolls back all rows with MEETING_CONFLICT_OR_STALE.

### AC2

Given usable room reservation committed; when projection completes; then meeting alone moves provisioning→confirmed, request becomes fulfilled and logistics snapshot/in-app event commit causally; retry returns same meeting/resource.

### AC3

Given confirmed meeting and authorized side at DB now <= start-12h; when cancel with non-empty reason; then cancel/resource cleanup/outbox commit once and pattern enters Admin insight; after cutoff command returns LATE_CANCELLATION_REQUIRED.

### AC4

Given confirmed meeting within 12h and before start; when either side submits reason; then at most one active late request per side/version, meeting remains confirmed and Admin queue records submitter/provenance; duplicate is idempotent.

### AC5

Given one or two side-specific pending late requests; when Admin approves one before start or denial/expiry races at now>=start; then one meeting-version CAS winner: approval cancels and atomically marks every other active request superseded-by-cancellation with linked terminal result, denial closes only selected request, expiry closes all pending without retroactive cancel; cleanup/participant-safe notices/audit deduplicate.

### AC6

Given final six hours; when mode/resource mutation attempted; then FINAL_WINDOW_IMMUTABLE and no provider/domain side effect.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S02.5, S02.1; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S03.5, S03.6, S05.1, S07.3, S07.5.
- Không gọi Brevo/Google provider; E02 chỉ dùng room/in-app provider-neutral path.

## Architecture constraints

- PostgreSQL/RPC là nguồn sự thật cho deadline, exclusion, idempotency và concurrency.
- Room-first slice không phụ thuộc Google và không xác nhận meeting trước resource commit.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/matching
- apps/web/src/modules/scheduling
- apps/web/app
- Owned paths: `apps/web/src/modules/matching/application/s02_6/**`, `apps/web/src/modules/matching/infrastructure/s02_6/**`, `supabase/migrations/*_s02_6_*.sql`, `supabase/tests/s02_6.sql`, `apps/web/app/(app)/s02_6/**`, `apps/web/src/ui/story-s02_6/**`, `tests/e2e/s02_6.spec.ts`
- Allowed read paths: `apps/web/src/modules/matching/**`, `apps/web/src/modules/scheduling/**`, `apps/web/app/**`
- Owned schema objects: `meetings`, `meeting_participants`, `resource_reservations`, `room_reservations`, `late_cancellation_requests`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S02.5, S02.1
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S02.6-AC1 [domain-ui-mutation]: run command.s02_6.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.6-AC2 [domain-ui-mutation]: run command.s02_6.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.6-AC3 [domain-ui-mutation]: run command.s02_6.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.6-AC4 [domain-ui-mutation]: run command.s02_6.ac4.v1 with the exact actor/version/clock/competing command named in AC4; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.6-AC5 [domain-ui-mutation]: run command.s02_6.ac5.v1 with the exact actor/version/clock/competing command named in AC5; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.6-AC6 [domain-ui-mutation]: run command.s02_6.ac6.v1 with the exact actor/version/clock/competing command named in AC6; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.6-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: exclusion/race/idempotency
- Gate/evidence: end-to-end room journey
- Evidence bổ sung: database-migration
- Evidence bổ sung: playwright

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
