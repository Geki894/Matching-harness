# S05.4 — Feedback authority qua transfer/dissolution và retention

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E05](../epics/epic-E05.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S05.4.yaml](../../.geki/spec/stories/S05.4.yaml)

## Goal

giữ narrow historical closure đúng cutoff khi authority thay đổi.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S05.1
- S05.3
- S04.3
- S04.7

## Requirement ownership và handoff

- Owned requirements: FR-FBK-08..09, FR-GRP-16..17
- Shared/cross-cutting: FR-GRP-14..15 transfer owner S04.3; FR-NOTE-02..04 note owner S05.3
- Upstream acceptance refs: S05.1 approved acceptance + source hash; S05.3 approved acceptance + source hash; S04.3 approved acceptance + source hash; S04.7 approved acceptance + source hash
- Handoff from: S05.1 approved contract/result; S05.3 approved contract/result; S04.3 approved contract/result; S04.7 approved contract/result
- Handoff to: S06.2 consumes S05.4 result; S07.1 consumes S05.4 result

## Executable acceptance scenarios

### AC1

Given pending Leader transfer and feedback clock with saved remaining duration; when transfer opens; then CAS pauses group submit/amend for max 48h; claim/cancel/expiry resumes exactly saved duration, former Leader denied, and no authority is silently restored without approved transfer/revision.

### AC2

Given meeting started before dissolution; when group dissolves; then snapshotted Leader keeps object-only outcome/feedback submit until 7d and amend until min(submit+24h,7d), cannot create new work, and Admin cannot author group testimony.

### AC3

Given S04.7 typed revoke snapshot for accepted professional after meeting start; when feedback/amend/note visibility command runs; then same object-scoped ordinary cutoffs apply; post-cutoff returns HISTORICAL_AUTHORITY_EXPIRED, while disabled account returns internal ACCOUNT_DISABLED with non-enumerating external copy and distinct audit reason.

### AC4

Given current Leader and note versions; when ownership is projected; then current Leader controls group private note while immutable shared versions remain visible per S05.3; roster members never gain note authority.

### AC5

Given feedback/note/outcome lifecycle changes; when retention metadata updates; then S05.4 only writes class-specific anchor and versioned hold/reopen state, emitting typed cleanup eligibility to S07.1; it never selects due rows, deletes data, writes tombstones or runs cleanup retries.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S05.1, S05.3, S04.3, S04.7; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S06.2, S07.1.
- Không tự tạo enforcement finding/sanction hoặc thay testimony của participant.

## Architecture constraints

- Outcome/note giữ provenance, immutable shared versions và object-scoped historical authority.
- Mọi cutoff dùng DB clock và cleanup CAS.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/feedback
- apps/web/app
- Owned paths: `apps/web/src/modules/feedback/application/s05_4/**`, `apps/web/src/modules/feedback/infrastructure/s05_4/**`, `supabase/migrations/*_s05_4_*.sql`, `supabase/tests/s05_4.sql`, `apps/web/app/(app)/s05_4/**`, `apps/web/src/ui/story-s05_4/**`, `tests/e2e/s05_4.spec.ts`
- Allowed read paths: `apps/web/src/modules/feedback/**`, `apps/web/app/**`
- Owned schema objects: `feedback_authority_snapshots`, `feedback_clocks`, `retention_holds`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S05.1, S05.3, S04.3, S04.7
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S05.4-AC1 [domain-ui-mutation]: run command.s05_4.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.4-AC2 [domain-ui-mutation]: run command.s05_4.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.4-AC3 [domain-ui-mutation]: run command.s05_4.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.4-AC4 [domain-ui-mutation]: run command.s05_4.ac4.v1 with the exact actor/version/clock/competing command named in AC4; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.4-AC5 [domain-ui-mutation]: run command.s05_4.ac5.v1 with the exact actor/version/clock/competing command named in AC5; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S05.4-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: transfer/dissolution/revoke race
- Gate/evidence: cleanup CAS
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
