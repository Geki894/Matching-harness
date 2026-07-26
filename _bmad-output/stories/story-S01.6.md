# S01.6 — Owner/Admin trust-root lifecycle và bootstrap

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E01](../epics/epic-E01.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S01.6.yaml](../../.geki/spec/stories/S01.6.yaml)

## Goal

cấp capability privileged và chuyển authority nguyên tử mà không mất Owner cuối cùng.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S01.4
- S01.5

## Requirement ownership và handoff

- Owned requirements: FR-AUTH-10, FR-AUTH-11, FR-AUTH-13
- Shared/cross-cutting: FR-AUTH-16 recovery ceremony owner S01.5
- Upstream acceptance refs: S01.4 approved acceptance + source hash; S01.5 approved acceptance + source hash
- Handoff from: S01.4 approved contract/result; S01.5 approved contract/result
- Handoff to: S07.4 consumes S01.6 result

## Executable acceptance scenarios

### AC1

Given exact bootstrap target and unused deployment execution; when root bootstrap executes once; then one Owner role/epoch/audit commit; replay/concurrent loser returns BOOTSTRAP_CONSUMED and no second Owner grant.

### AC2

Given Owner with fresh password+TOTP step-up and target role/version; when issue/cancel/resend invitation; then global trust-root lock serializes capability generation, old token becomes stale, self-invite/role tamper is denied and audited.

### AC3

Given valid claim proof from S01.4; when activate; then pending invitation→active authority and role/epoch/session consequences commit atomically; expired/replayed/wrong-target capability returns stable denial.

### AC4

Given grant/transfer/revoke/sole-Owner replacement races; when commit; then last-Owner invariant has one winner, losing mutation sees TRUST_ROOT_VERSION_CONFLICT, all affected sessions/epochs revoke and audit correlation is complete.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S01.4, S01.5; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.4.

## Architecture constraints

- Supabase Auth chỉ chứng minh identity; opaque app session và authority epoch quyết định context.
- Browser không được mang Supabase secret hoặc đọc domain table trực tiếp.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/app
- apps/web/src/modules/identity
- apps/web/src/ui
- supabase
- Owned paths: `apps/web/src/modules/identity/application/s01_6/**`, `apps/web/src/modules/identity/infrastructure/s01_6/**`, `supabase/migrations/*_s01_6_*.sql`, `supabase/tests/s01_6.sql`, `apps/web/app/(app)/s01_6/**`, `apps/web/src/ui/story-s01_6/**`, `tests/e2e/s01_6.spec.ts`
- Allowed read paths: `apps/web/app/**`, `apps/web/src/modules/identity/**`, `apps/web/src/ui/**`, `supabase/**`
- Owned schema objects: `admin_invitations`, `owner_transfers`
- Consumed schema objects (read/write only qua owner contract): `role_assignments` (owner S01.2), `authority_epochs` (owner S01.2)
- Migration predecessors: S01.4, S01.5
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S01.6-AC1 [domain-ui-mutation]: run command.s01_6.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.6-AC2 [domain-ui-mutation]: run command.s01_6.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.6-AC3 [domain-ui-mutation]: run command.s01_6.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.6-AC4 [domain-ui-mutation]: run command.s01_6.ac4.v1 with the exact actor/version/clock/competing command named in AC4; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.6-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: trust-root concurrency
- Gate/evidence: authority negative tests
- Gate/evidence: independent security review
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
