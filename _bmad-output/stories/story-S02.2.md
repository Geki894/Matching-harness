# S02.2 — Project declaration và matching request draft

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E02](../epics/epic-E02.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S02.2.yaml](../../.geki/spec/stories/S02.2.yaml)

## Goal

Leader khai báo project, nhu cầu, mode và immutable Drive proposal declaration.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S01.3
- S02.1

## Requirement ownership và handoff

- Owned requirements: FR-REQ-01, FR-REQ-04..10
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S01.3 approved acceptance + source hash; S02.1 approved acceptance + source hash
- Handoff from: S01.3 approved contract/result; S02.1 approved contract/result
- Handoff to: S02.3 consumes S02.2 result; S07.5 consumes S02.2 result

## Executable acceptance scenarios

### AC1

Given active Leader context; when five-step Vietnamese request form enters project name/domain/description/target profile type/modes/Drive link then autosave; then server draft persists field-level version, reload restores exact safe draft and non-Leader/Admin/professional mutation returns FORBIDDEN.

### AC2

Given proposal URL; when validate runs; then only supported Google Drive file URL shape passes, native Google Docs/unsupported syntax returns Vietnamese export guidance, and server never fetches URL/bytes or logs secret-bearing query content.

### AC3

Given pre-dispatch confirmation; when Leader acknowledges allowed .doc/.docx/.pdf, Anyone-with-link Viewer, immutability and unverified-risk notice; then first dispatch freezes one proposal_declaration_id/link/actor/time; later edit is PROPOSAL_DECLARATION_IMMUTABLE.

### AC4

Given request before versus after final acceptance; when withdraw/recreate or proposal becomes unavailable; then pre-acceptance follows explicit reason/recreate, post-acceptance preserves meeting with proposal-problem status and cannot replace link.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S01.3, S02.1; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S02.3, S07.5.
- Không gọi Brevo/Google provider; E02 chỉ dùng room/in-app provider-neutral path.

## Architecture constraints

- PostgreSQL/RPC là nguồn sự thật cho deadline, exclusion, idempotency và concurrency.
- Room-first slice không phụ thuộc Google và không xác nhận meeting trước resource commit.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/matching
- apps/web/src/modules/scheduling
- apps/web/app
- Owned paths: `apps/web/src/modules/matching/application/s02_2/**`, `apps/web/src/modules/matching/infrastructure/s02_2/**`, `supabase/migrations/*_s02_2_*.sql`, `supabase/tests/s02_2.sql`, `apps/web/app/(app)/s02_2/**`, `apps/web/src/ui/story-s02_2/**`, `tests/e2e/s02_2.spec.ts`
- Allowed read paths: `apps/web/src/modules/matching/**`, `apps/web/src/modules/scheduling/**`, `apps/web/app/**`
- Owned schema objects: `projects`, `matching_requests`, `proposal_declarations`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S01.3, S02.1
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S02.2-AC1 [domain-ui-mutation]: run command.s02_2.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.2-AC2 [domain-ui-mutation]: run command.s02_2.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.2-AC3 [domain-ui-mutation]: run command.s02_2.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.2-AC4 [domain-ui-mutation]: run command.s02_2.ac4.v1 with the exact actor/version/clock/competing command named in AC4; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.2-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: API
- Gate/evidence: Playwright
- Gate/evidence: URL privacy/log redaction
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
