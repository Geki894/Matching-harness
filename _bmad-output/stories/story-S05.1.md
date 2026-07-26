# S05.1 — Meeting completion và one-sided feedback

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E05](../epics/epic-E05.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S05.1.yaml](../../.geki/spec/stories/S05.1.yaml)

## Goal

meeting end chuyển awaiting-feedback và một phía có thể ghi outcome.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S02.6

## Requirement ownership và handoff

- Owned requirements: FR-FBK-01..03, FR-FBK-06..07
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S02.6 approved acceptance + source hash
- Handoff from: S02.6 approved contract/result
- Handoff to: S05.2 consumes S05.1 result; S05.3 consumes S05.1 result; S05.4 consumes S05.1 result; S06.1 consumes S05.1 result; S07.5 consumes S05.1 result

## Executable acceptance scenarios

### AC1

Given meeting end DB time; when lifecycle worker runs; then meeting→awaiting-feedback once and only snapshotted Leader/accepted professional authority can submit.

### AC2

Given authorized one-sided feedback within 7d; when submit completed|no-show with rating/private comment; then reported outcome/provenance commits without auto-guilt and counterparty sees only safe status.

### AC3

Given amendment within 24h and before 7d cutoff; when expected version updates; then immutable prior provenance remains; stale/post-cutoff/unauthorized gets stable denial.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S02.6; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S05.2, S05.3, S05.4, S06.1, S07.5.
- Không tự tạo enforcement finding/sanction hoặc thay testimony của participant.

## Architecture constraints

- Outcome/note giữ provenance, immutable shared versions và object-scoped historical authority.
- Mọi cutoff dùng DB clock và cleanup CAS.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/feedback
- apps/web/app
- Owned paths: `apps/web/src/modules/feedback/application/s05_1/**`, `apps/web/src/modules/feedback/infrastructure/s05_1/**`, `supabase/migrations/*_s05_1_*.sql`, `supabase/tests/s05_1.sql`, `apps/web/app/(app)/s05_1/**`, `apps/web/src/ui/story-s05_1/**`, `tests/e2e/s05_1.spec.ts`
- Allowed read paths: `apps/web/src/modules/feedback/**`, `apps/web/app/**`
- Owned schema objects: `feedback_submissions`, `meeting_outcomes`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S02.6
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S05.1-AC1 [domain-ui-mutation]: run command.s05_1.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.1-AC2 [domain-ui-mutation]: run command.s05_1.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.1-AC3 [domain-ui-mutation]: run command.s05_1.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.1-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: clock/authority
- Gate/evidence: e2e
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
