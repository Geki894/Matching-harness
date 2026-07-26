# S04.3 — Leader roster self-service và transfer

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E04](../epics/epic-E04.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S04.3.yaml](../../.geki/spec/stories/S04.3.yaml)

## Goal

Leader xem/sửa proposal roster và chuyển quyền có claim 48h.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S04.2
- S01.2

## Requirement ownership và handoff

- Owned requirements: FR-GRP-11..15, FR-GRP-18
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S04.2 approved acceptance + source hash; S01.2 approved acceptance + source hash
- Handoff from: S04.2 approved contract/result; S01.2 approved contract/result
- Handoff to: S03.7 consumes S04.3 result; S03.8 consumes S04.3 result; S04.6 consumes S04.3 result; S05.4 consumes S04.3 result; S06.2 consumes S04.3 result; S07.4 consumes S04.3 result; S07.5 consumes S04.3 result

## Executable acceptance scenarios

### AC1

Given active Leader; when roster add/update/deactivate proposal submits; then domain snapshot validates min-two/one-Leader, waits Admin approval and does not change active roster early.

### AC2

Given approved transfer target email and 48h claim capability; when target OTP claims; then one CAS atomically changes Leader, epochs and login authority while group_id/work history remain; cancel/expiry leaves no representative until new approved action.

### AC3

Given transfer pending; when representative mutation/feedback occurs; then fail-closed and feedback remaining time pauses max48h; meeting attendee snapshots already confirmed stay unchanged while new meetings use new roster.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S04.2, S01.2; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S03.7, S03.8, S04.6, S05.4, S06.2, S07.4, S07.5.

## Architecture constraints

- Group/profile ID bất biến; import dùng bounded preview và atomic conflict components.
- Authority đổi bằng versioned transaction; không authorize từ mutable Auth metadata.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/groups
- apps/web/src/modules/professionals
- apps/web/src/modules/administration
- Owned paths: `apps/web/src/modules/groups/application/s04_3/**`, `apps/web/src/modules/groups/infrastructure/s04_3/**`, `supabase/migrations/*_s04_3_*.sql`, `supabase/tests/s04_3.sql`, `apps/web/app/(app)/s04_3/**`, `apps/web/src/ui/story-s04_3/**`, `tests/e2e/s04_3.spec.ts`
- Allowed read paths: `apps/web/src/modules/groups/**`, `apps/web/src/modules/professionals/**`, `apps/web/src/modules/administration/**`
- Owned schema objects: `leader_transfers`
- Consumed schema objects (read/write only qua owner contract): `roster_revisions` (owner S04.2), `authority_epochs` (owner S01.2)
- Migration predecessors: S04.2, S01.2
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S04.3-AC1 [domain-ui-mutation]: run command.s04_3.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.3-AC2 [domain-ui-mutation]: run command.s04_3.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.3-AC3 [domain-ui-mutation]: run command.s04_3.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.3-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: authority concurrency
- Gate/evidence: projection/UX states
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
