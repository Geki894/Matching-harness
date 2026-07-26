# S02.5 — Invitation, counter và proposal-problem state machine

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E02](../epics/epic-E02.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S02.5.yaml](../../.geki/spec/stories/S02.5.yaml)

## Goal

dispatch một candidate, xử lý accept/reject/counter/report/expiry đúng deadline.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S02.4
- S01.8

## Requirement ownership và handoff

- Owned requirements: FR-MAT-06, FR-MAT-10, FR-INV-01..12
- Shared/cross-cutting: FR-REQ-09..10 request/proposal owner S02.2
- Upstream acceptance refs: S02.4 approved acceptance + source hash; S01.8 approved acceptance + source hash
- Handoff from: S02.4 approved contract/result; S01.8 approved contract/result
- Handoff to: S02.6 consumes S02.5 result; S03.3 consumes S02.5 result; S07.3 consumes S02.5 result; S07.5 consumes S02.5 result

## Executable acceptance scenarios

### AC1

Given request ở pending-selection, candidate relevant chưa thử và không cooldown/opt-out; when Leader dispatch với expected request/evaluation version; then transaction tạo đúng một active invitation ở pending-delivery và outbox/audit cùng commit nhưng chưa có candidate deadline/liability; duplicate trả cùng invitation, concurrent loser nhận ACTIVE_INVITATION_EXISTS.

### AC2

Given pending-delivery invitation; when S03.3 fake/live adapter calls public record_dispatch_accepted(invitation_id,provider_receipt,accepted_at) owned by S02.5; then one CAS sets phase=offered and deadline=accepted_at+36h; ambiguous has no deadline, bounce/terminal-unsent closes system-failure without cooldown, duplicate/late receipt cannot restart clock.

### AC3

Given offered invitation và candidate authority/sanction/slot hash còn hợp lệ; when candidate atomically accept slot+mode hoặc submit counter at DB time T with every counter slot>=T+24h; then counter phase deadline=T+12h exactly, old offered expiry invalidates and no meeting exists; invalid intersection/stale version trả SLOT_OR_MODE_INVALID không partial lock.

### AC4

Given counter phase anchored at submission T; when Leader accept/reject before T+12h or expiry worker runs at now>=T+12h; then exact-boundary expiry wins, accept handoff immutable slot/mode cho S02.6, reject/timeout closes with group attribution and cooldown 7d.

### AC5

Given proposal problem lần đầu của declaration-candidate; when report; then source phase/remaining duration/version được snapshot, review deadline=24h; resolve resume đúng source với slot revalidation, unresolved/no-slot thành proposal-unavailable; second pause bị PROPOSAL_REVIEW_ALREADY_USED.

### AC6

Given invitation/request transition retry hoặc accept/reject/expiry race; when cùng idempotency key/version; then một winner, loser nhận stable terminal result, audit chứa correlation/actor/attribution và không duplicate cooldown/outbox.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S02.4, S01.8; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S02.6, S03.3, S07.3, S07.5.
- Không gọi Brevo/Google provider; E02 chỉ dùng room/in-app provider-neutral path.

## Architecture constraints

- PostgreSQL/RPC là nguồn sự thật cho deadline, exclusion, idempotency và concurrency.
- Room-first slice không phụ thuộc Google và không xác nhận meeting trước resource commit.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/matching
- apps/web/src/modules/scheduling
- apps/web/app
- Owned paths: `apps/web/src/modules/matching/application/s02_5/**`, `apps/web/src/modules/matching/infrastructure/s02_5/**`, `supabase/migrations/*_s02_5_*.sql`, `supabase/tests/s02_5.sql`, `apps/web/app/(app)/s02_5/**`, `apps/web/src/ui/story-s02_5/**`, `tests/e2e/s02_5.spec.ts`
- Allowed read paths: `apps/web/src/modules/matching/**`, `apps/web/src/modules/scheduling/**`, `apps/web/app/**`
- Owned schema objects: `invitations`, `invitation_phase_versions`, `candidate_cooldowns`, `proposal_problem_reviews`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S02.4, S01.8
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S02.5-AC1 [domain-ui-mutation]: run command.s02_5.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.5-AC2 [domain-ui-mutation]: run command.s02_5.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.5-AC3 [domain-ui-mutation]: run command.s02_5.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.5-AC4 [domain-ui-mutation]: run command.s02_5.ac4.v1 with the exact actor/version/clock/competing command named in AC4; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.5-AC5 [domain-ui-mutation]: run command.s02_5.ac5.v1 with the exact actor/version/clock/competing command named in AC5; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.5-AC6 [domain-ui-mutation]: run command.s02_5.ac6.v1 with the exact actor/version/clock/competing command named in AC6; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S02.5-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: state-machine/concurrency/fake-clock
- Gate/evidence: Playwright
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
