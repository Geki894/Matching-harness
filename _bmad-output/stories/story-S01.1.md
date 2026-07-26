# S01.1 — Scaffold modular monolith và design foundation

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E01](../epics/epic-E01.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S01.1.yaml](../../.geki/spec/stories/S01.1.yaml)

## Goal

tạo repository runtime, Next.js app shell, Supabase local, migrations, test/toolchain và local design tokens.

- Contract kind: `scaffold-quality`

## Dependencies

- Không có.

## Requirement ownership và handoff

- Owned requirements: Architecture foundation only; no direct FR owner.
- Shared/cross-cutting: NFR-02..04 foundation
- Upstream acceptance refs: none
- Handoff from: none
- Handoff to: S01.2 consumes S01.1 result

## Executable acceptance scenarios

### AC1

Given clean checkout with pinned Node/Supabase CLI/Deno versions; when install, format, lint, typecheck, unit and production build run from lockfiles; then modular-monolith folders compile reproducibly and CI emits exact command/commit evidence.

### AC2

Given landing/app shell at 1366×768 and 200% zoom; when keyboard/reduced-motion/static-hero-failure fixtures run; then CTA, landmarks, focus order and token contrast remain usable with no horizontal page trap.

### AC3

Given production client bundles; when secret/bundle scan runs; then no Supabase service key, provider secret or server Auth SDK is present and forbidden import test fails the build.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: none; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S01.2.

## Architecture constraints

- Supabase Auth chỉ chứng minh identity; opaque app session và authority epoch quyết định context.
- Browser không được mang Supabase secret hoặc đọc domain table trực tiếp.
- Story chỉ tạo evidence/quality artifacts đã nêu; không tạo domain mutation hay schema mới.

## Affected surfaces và parallel ownership

- apps/web/app
- apps/web/src/modules/identity
- apps/web/src/ui
- supabase
- Owned paths: `package.json`, `package-lock.json`, `tsconfig.json`, `apps/web/package.json`, `apps/web/next.config.*`, `apps/web/app/(public)/**`, `apps/web/app/(app)/layout.*`, `apps/web/src/ui/foundation/**`, `supabase/config.toml`, `.github/workflows/**`, `tests/architecture/client-secret-scan.*`, `tests/e2e/s01_1.spec.ts`
- Allowed read paths: `apps/web/app/**`, `apps/web/src/modules/identity/**`, `apps/web/src/ui/**`, `supabase/**`
- Owned schema objects: none
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: none
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S01.1-AC1 [scaffold-quality]: run evidence.s01_1.ac1.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC1; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S01.1-AC2 [scaffold-quality]: run evidence.s01_1.ac2.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC2; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S01.1-AC3 [scaffold-quality]: run evidence.s01_1.ac3.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC3; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S01.1-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: unit
- Gate/evidence: typecheck
- Gate/evidence: build
- Gate/evidence: accessibility smoke
- Gate/evidence: bundle-secret scan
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
