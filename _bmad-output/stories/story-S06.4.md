# S06.4 — Unified Admin queues và reliability insights

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E06](../epics/epic-E06.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S06.4.yaml](../../.geki/spec/stories/S06.4.yaml)

## Goal

operational dashboard hợp nhất queue, response/reliability và enforcement aging.

- Contract kind: `read-projection`

## Dependencies

- S06.1
- S06.3
- S06.5
- S03.6
- S03.8

## Requirement ownership và handoff

- Owned requirements: FR-ADM-02
- Shared/cross-cutting: FR-ADM-03..04 subject dashboard owner S06.1
- Upstream acceptance refs: S06.1 approved acceptance + source hash; S06.3 approved acceptance + source hash; S06.5 approved acceptance + source hash; S03.6 approved acceptance + source hash; S03.8 approved acceptance + source hash
- Handoff from: S06.1 approved contract/result; S06.3 approved contract/result; S06.5 approved contract/result; S03.6 approved contract/result; S03.8 approved contract/result
- Handoff to: S07.2 consumes S06.4 result; S07.5 consumes S06.4 result; S07.6 consumes S06.4 result

## Executable acceptance scenarios

### AC1

Given profile/import/proposal/provisioning/late-cancel/case/appeal records; when Admin queue query runs; then type, priority, age, owner and actionable deep link derive from authoritative state.

### AC2

Given candidate non-response metrics; when dashboard aggregates; then group/system attribution, denominator, fixture exclusion and small-sample warning are explicit with chart table alternative.

### AC3

Given case/subject navigation; when scoped Admin opens detail; then projection preserves permissions and never exposes report count as guilt or raw provider/private content.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S06.1, S06.3, S06.5, S03.6, S03.8; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.2, S07.5, S07.6.
- Không sửa meeting testimony/outcome để hợp thức hóa enforcement decision.

## Architecture constraints

- Report không tự là finding; sanction do Admin quyết định và domain revoke không rollback vì provider lỗi.
- External residual access luôn thành incident/audit riêng.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/enforcement
- apps/web/src/modules/administration
- apps/web/app
- Owned paths: `apps/web/src/modules/enforcement/application/s06_4/**`, `apps/web/src/modules/enforcement/infrastructure/s06_4/**`, `supabase/migrations/*_s06_4_*.sql`, `supabase/tests/s06_4.sql`, `apps/web/app/(app)/s06_4/**`, `apps/web/src/ui/story-s06_4/**`, `tests/e2e/s06_4.spec.ts`
- Allowed read paths: `apps/web/src/modules/enforcement/**`, `apps/web/src/modules/administration/**`, `apps/web/app/**`
- Owned schema objects: `admin_queue_projections`, `reliability_snapshots`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S06.1, S06.3, S06.5, S03.6, S03.8
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S06.4-AC1 [read-projection]: run command.s06_4.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S06.4-AC2 [read-projection]: run command.s06_4.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S06.4-AC3 [read-projection]: run command.s06_4.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S06.4-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: data correctness
- Gate/evidence: visual/accessibility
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
