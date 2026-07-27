# S01.2 — Identity schema, opaque app sessions và protected RPC boundary

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E01](../epics/epic-E01.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S01.2.yaml](../../.geki/spec/stories/S01.2.yaml)

## Goal

có account/context/session/epoch model và database-authorized read/write contract.

- Contract kind: `authorization-invariant`

## Dependencies

- S01.1

## Requirement ownership và handoff

- Owned requirements: FR-AUTH-04..08
- Shared/cross-cutting: NFR-05 owner S01.8; NFR-07 owner S07.4
- Upstream acceptance refs: S01.1 approved acceptance + source hash
- Handoff from: S01.1 approved contract/result
- Handoff to: S01.3 consumes S01.2 result; S01.4 consumes S01.2 result; S01.7 consumes S01.2 result; S01.8 consumes S01.2 result; S04.3 consumes S01.2 result

## Executable acceptance scenarios

### AC1

Given a server-verified, exact-email ordinary-login proof and selected ordinary account/context; when create_app_session runs; then proof consumption and opaque-session issue commit atomically, only opaque session hash, idle/absolute expiry, authority epoch and context are stored; fourth ordinary session atomically revokes oldest by server issuance time.

### AC2

Given two accounts/contexts and protected query/command fixtures; when same-account valid context calls RPC then authorized projection returns; cross-account/context, ordinary-to-Admin and stale-epoch calls return FORBIDDEN with zero rows/mutations and safe audit.

### AC3

Given concurrent epoch increment and domain mutation; when transactions race; then epoch revocation wins or mutation proves earlier committed authority version; stale session cannot commit afterward.

### AC4

Given service-role/server adapter attempts raw domain-table read outside approved RPC; when policy test executes; then access is blocked/test-failed and audit records the denied entry point without secret data.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S01.1; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S01.3, S01.4, S01.7, S01.8, S04.3.

## Architecture constraints

- Server-only identity-proof adapter chỉ chứng minh identity; opaque app session và authority epoch quyết định context. Browser không gọi direct RPC hoặc nhận server credential.
- Browser không được mang Supabase secret hoặc đọc domain table trực tiếp.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/app
- apps/web/src/modules/identity
- apps/web/src/ui
- supabase
- Owned paths: `apps/web/src/modules/identity/application/s01_2/**`, `apps/web/src/modules/identity/infrastructure/s01_2/**`, `supabase/migrations/*_s01_2_*.sql`, `supabase/tests/s01_2.sql`
- Allowed read paths: `apps/web/app/**`, `apps/web/src/modules/identity/**`, `apps/web/src/ui/**`, `supabase/**`
- Owned schema objects: `accounts`, `app_sessions`, `role_assignments`, `active_contexts`, `authority_epochs`, `verified_login_proofs`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S01.1
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S01.2-AC1 [authorization-invariant]: run the exact RPC/policy/concurrency fixture named in AC1; assert allowed result, forbidden/stale result, zero unauthorized rows/side effects and safe audit evidence.
- S01.2-AC2 [authorization-invariant]: run the exact RPC/policy/concurrency fixture named in AC2; assert allowed result, forbidden/stale result, zero unauthorized rows/side effects and safe audit evidence.
- S01.2-AC3 [authorization-invariant]: run the exact RPC/policy/concurrency fixture named in AC3; assert allowed result, forbidden/stale result, zero unauthorized rows/side effects and safe audit evidence.
- S01.2-AC4 [authorization-invariant]: run the exact RPC/policy/concurrency fixture named in AC4; assert allowed result, forbidden/stale result, zero unauthorized rows/side effects and safe audit evidence.
- Gate/evidence: pgTAP
- Gate/evidence: concurrency
- Gate/evidence: security review
- Evidence bổ sung: database-migration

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
