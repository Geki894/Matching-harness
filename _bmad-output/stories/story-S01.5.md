# S01.5 — Privileged recovery và session governance

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E01](../epics/epic-E01.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S01.5.yaml](../../.geki/spec/stories/S01.5.yaml)

## Goal

khôi phục factor/password mà không hạ trust level hoặc giữ session cũ.

- Contract kind: `domain-mutation`

## Dependencies

- S01.3
- S01.4

## Requirement ownership và handoff

- Owned requirements: FR-AUTH-14..16
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S01.3 approved acceptance + source hash; S01.4 approved acceptance + source hash
- Handoff from: S01.3 approved contract/result; S01.4 approved contract/result
- Handoff to: S01.6 consumes S01.5 result; S03.2 consumes S01.5 result

## Executable acceptance scenarios

### AC1

Given unused recovery code or mailbox OTP plus required remaining factor; when privileged recovery executes; then factor/code set rotates atomically, recovery epoch increments and all prior sessions/capabilities revoke.

### AC2

Given lost TOTP with current password+unused code or forgot password with mailbox OTP+TOTP/code; when proof combination is incomplete/replayed; then generic denial returns and no factor changes.

### AC3

Given Admin-assisted lost-factor request; when fresh step-up approver executes bounded ceremony; then target/recovery epoch/execution ID/expiry/reason audit bind re-enrollment only, self-approval and stale mutation fail.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S01.3, S01.4; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S01.6, S03.2.

## Architecture constraints

- Supabase Auth chỉ chứng minh identity; opaque app session và authority epoch quyết định context.
- Browser không được mang Supabase secret hoặc đọc domain table trực tiếp.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/app
- apps/web/src/modules/identity
- apps/web/src/ui
- supabase
- Owned paths: `apps/web/src/modules/identity/application/s01_5/**`, `apps/web/src/modules/identity/infrastructure/s01_5/**`, `supabase/migrations/*_s01_5_*.sql`, `supabase/tests/s01_5.sql`
- Allowed read paths: `apps/web/app/**`, `apps/web/src/modules/identity/**`, `apps/web/src/ui/**`, `supabase/**`
- Owned schema objects: `recovery_code_hashes`, `operator_recovery_executions`
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S01.3, S01.4
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S01.5-AC1 [domain-mutation]: run command.s01_5.ac1.v1 with the exact actor/version/clock/competing command named in AC1; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.5-AC2 [domain-mutation]: run command.s01_5.ac2.v1 with the exact actor/version/clock/competing command named in AC2; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- S01.5-AC3 [domain-mutation]: run command.s01_5.ac3.v1 with the exact actor/version/clock/competing command named in AC3; assert target state, stable loser/error, no partial side effect, idempotent replay and audit/projection evidence.
- Gate/evidence: recovery threat tests
- Gate/evidence: mailbox fake contract
- Gate/evidence: revoke-vs-mutation race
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
