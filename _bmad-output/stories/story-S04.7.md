# S04.7 — Professional Admin review, bulk import và revoke

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E04](../epics/epic-E04.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S04.7.yaml](../../.geki/spec/stories/S04.7.yaml)

## Goal

Admin tạo/duyệt/thu hồi từng professional profile qua canonical import/review boundary.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S04.1
- S04.2
- S04.4

## Requirement ownership và handoff

- Owned requirements: FR-PRO-05..07
- Shared/cross-cutting: FR-PRO-03,08 profile/context owner S04.4; FR-FBK-09 revoke snapshot handoff; authority owner S05.4
- Upstream acceptance refs: S04.1 approved acceptance + source hash; S04.2 approved acceptance + source hash; S04.4 approved acceptance + source hash
- Handoff from: S04.1 approved contract/result; S04.2 approved contract/result; S04.4 approved contract/result
- Handoff to: S03.8 consumes S04.7 result; S04.6 consumes S04.7 result; S05.4 consumes S04.7 result; S06.1 consumes S04.7 result; S07.4 consumes S04.7 result

## Executable acceptance scenarios

### AC1

Given S04.1 preview and S04.2 component ledger bound to schema/base/hash; when Admin commits professional-preapproval components; then only professional adapter fields/claim invitation are written atomically per component, partial result preserves exact row/component errors and retry ledger; parser/import internals are not duplicated.

### AC2

Given requested profile at expected revision and Admin with fresh step-up; when approve/reject(reason); then requested→active|rejected once, self-approval and role-context tamper return FORBIDDEN, active matching visibility changes only after commit+epoch/audit.

### AC3

Given rejected/revoked profile; when Admin reopen(reason,expected revision); then one profile-completion path is enabled without activating another context; stale/duplicate returns recorded result.

### AC4

Given active profile and revoke(reason); when commit; then profile revision/epoch blocks all new matching/invitation work and emits a typed revoke snapshot containing profile/version/effective_at/started-meeting IDs to S05.4; S04.7 does not decide feedback/note cutoff or historical testimony.

### AC5

Given dual Mentor/Investor contexts; when review/revoke one context; then other context is unchanged unless separately decided and every transition is audited with target profile/version.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S04.1, S04.2, S04.4; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S03.8, S04.6, S05.4, S06.1, S07.4.

## Architecture constraints

- Group/profile ID bất biến; import dùng bounded preview và atomic conflict components.
- Authority đổi bằng versioned transaction; không authorize từ mutable Auth metadata.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/groups
- apps/web/src/modules/professionals
- apps/web/src/modules/administration
- Owned paths: `apps/web/src/modules/professionals/application/s04_7/**`, `apps/web/src/modules/professionals/infrastructure/s04_7/**`, `supabase/migrations/*_s04_7_*.sql`, `supabase/tests/s04_7.sql`, `apps/web/app/(app)/s04_7/**`, `apps/web/src/ui/story-s04_7/**`, `tests/e2e/s04_7.spec.ts`
- Allowed read paths: `apps/web/src/modules/groups/**`, `apps/web/src/modules/professionals/**`, `apps/web/src/modules/administration/**`
- Owned schema objects: `professional_review_decisions`, `profile_reopen_grants`
- Consumed schema objects (read/write only qua owner contract): `professional_profiles` (owner S04.4)
- Migration predecessors: S04.1, S04.2, S04.4
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S04.7-AC1 [domain-ui-mutation]: run command.s04_7.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.7-AC2 [domain-ui-mutation]: run command.s04_7.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.7-AC3 [domain-ui-mutation]: run command.s04_7.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.7-AC4 [domain-ui-mutation]: run command.s04_7.ac4.v1 with the exact actor/version/clock/competing command named in AC4; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.7-AC5 [domain-ui-mutation]: run command.s04_7.ac5.v1 with the exact actor/version/clock/competing command named in AC5; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S04.7-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: import/review concurrency
- Gate/evidence: authority/privacy/security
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
