# S01.3 — Landing, provider-neutral OTP và context selector

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E01](../epics/epic-E01.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S01.3.yaml](../../.geki/spec/stories/S01.3.yaml)

## Goal

landing hoàn chỉnh và Leader/Professional đăng nhập OTP qua server/Auth Hook reservation với local fake/Mailpit adapter.

- Contract kind: `domain-ui-mutation`

## Dependencies

- S01.2

## Requirement ownership và handoff

- Owned requirements: FR-AUTH-01..03
- Shared/cross-cutting: NFR-02; NFR-09
- Upstream acceptance refs: S01.2 approved acceptance + source hash
- Handoff from: S01.2 approved contract/result
- Handoff to: S01.4 consumes S01.3 result; S01.5 consumes S01.3 result; S02.2 consumes S01.3 result; S03.2 consumes S01.3 result; S04.4 consumes S01.3 result; S07.5 consumes S01.3 result; S07.6 consumes S01.3 result

## Executable acceptance scenarios

### AC1

Given anonymous visitor; when landing loads with normal, reduced-motion and animation-failure fixtures; then Vietnamese hero/story/CTA remain visible, static fallback appears and no auth state is enumerated.

### AC2

Given syntactically valid email; when request/resend/verify OTP through signed server/Auth-Hook reservation fake adapter; then exact-email ORDINARY_LOGIN reservation and verified proof each TTL=10m, max verify=5, resend>=60s, max issue=5/rolling60m, newest invalidates old and direct bypass sends zero mail.

### AC3

Given verified account with 0/1/n ordinary contexts; when login completes; then 0 shows safe no-context state, 1 receives an opaque session and enters it, n requires explicit selector before opaque-session issue atomically consumes the exact verified proof; replay, expiry, another account/context and Administrator context are denied; route/back navigation reauthorizes and expired session preserves only safe local draft.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S01.2; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S01.4, S01.5, S02.2, S03.2, S04.4, S07.5, S07.6.

## Architecture constraints

- Server-only identity-proof adapter chỉ chứng minh identity; opaque app session và authority epoch quyết định context. Fake/Mailpit proof is HttpOnly, single-use and limited to the course demo.
- Browser không được mang Supabase secret hoặc đọc domain table trực tiếp.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/app
- apps/web/src/modules/identity
- apps/web/src/ui
- supabase
- Owned paths: `apps/web/src/modules/identity/application/s01_3/**`, `apps/web/src/modules/identity/infrastructure/s01_3/**`, `supabase/migrations/*_s01_3_*.sql`, `supabase/tests/s01_3.sql`, `apps/web/app/(app)/s01_3/**`, `apps/web/src/ui/story-s01_3/**`, `tests/e2e/s01_3.spec.ts`
- Allowed read paths: `apps/web/app/**`, `apps/web/src/modules/identity/**`, `apps/web/src/ui/**`, `supabase/**`
- Owned schema objects: `auth_pending_flows`
- Consumed schema objects (read/write only qua owner contract): `verified_login_proofs` via S01.2 public RPC
- Migration predecessors: S01.2
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S01.3-AC1 [domain-ui-mutation]: run command.s01_3.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.3-AC2 [domain-ui-mutation]: run command.s01_3.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.3-AC3 [domain-ui-mutation]: run command.s01_3.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.3-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: fake adapter security contract
- Gate/evidence: Playwright
- Gate/evidence: NVDA/keyboard
- Gate/evidence: Lighthouse; không yêu cầu live provider evidence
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
