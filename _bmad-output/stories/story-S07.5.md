# S07.5 — Accessibility và visual closure

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E07](../epics/epic-E07.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S07.5.yaml](../../.geki/spec/stories/S07.5.yaml)

## Goal

áp full EXPERIENCE/DESIGN contract cho core và exception journeys.

- Contract kind: `ux-evidence`

## Dependencies

- S01.3
- S02.2
- S02.3
- S02.4
- S02.5
- S02.6
- S04.3
- S04.4
- S04.5
- S05.1
- S05.2
- S05.3
- S06.4

## Requirement ownership và handoff

- Owned requirements: NFR-02, NFR-04, NFR-09..10
- Shared/cross-cutting: NFR-05/NFR-07/NFR-08 apply only where criterion mutates, secures or retains data
- Upstream acceptance refs: S01.3 approved acceptance + source hash; S02.2 approved acceptance + source hash; S02.3 approved acceptance + source hash; S02.4 approved acceptance + source hash; S02.5 approved acceptance + source hash; S02.6 approved acceptance + source hash; S04.3 approved acceptance + source hash; S04.4 approved acceptance + source hash; S04.5 approved acceptance + source hash; S05.1 approved acceptance + source hash; S05.2 approved acceptance + source hash; S05.3 approved acceptance + source hash; S06.4 approved acceptance + source hash
- Handoff from: S01.3 approved contract/result; S02.2 approved contract/result; S02.3 approved contract/result; S02.4 approved contract/result; S02.5 approved contract/result; S02.6 approved contract/result; S04.3 approved contract/result; S04.4 approved contract/result; S04.5 approved contract/result; S05.1 approved contract/result; S05.2 approved contract/result; S05.3 approved contract/result; S06.4 approved contract/result
- Handoff to: S07.7 consumes S07.5 result

## Executable acceptance scenarios

### AC1

Given all core/exception screens; when 1366×768, 200%, keyboard, NVDA and reduced-motion journeys run; then focus/order/labels/errors/dialog/table/matrix/chart alternatives satisfy DESIGN/EXPERIENCE.

### AC2

Given long Vietnamese plus loading/empty/error/permission/expired/degraded data; when visual regression runs; then copy does not clip critical action and no state relies only on color.

### AC3

Given landing animation failure; when asset/runtime fails; then static FPT-inspired fallback and CTA remain usable without official logo.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S01.3, S02.2, S02.3, S02.4, S02.5, S02.6, S04.3, S04.4, S04.5, S05.1, S05.2, S05.3, S06.4; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.7.
- Không thêm product feature mới để làm rehearsal PASS.

## Architecture constraints

- Course fixture egress disarmed mặc định và không lẫn metrics/history thật.
- Free-tier gate, cleanup, security, accessibility và deployment evidence phải tái lập được.
- Story chỉ tạo evidence/quality artifacts đã nêu; không tạo domain mutation hay schema mới.

## Affected surfaces và parallel ownership

- apps/web/src/modules/demo-operations
- docs/operations
- packages/test-fixtures
- Owned paths: `apps/web/src/modules/demo-operations/application/s07_5/**`, `apps/web/src/modules/demo-operations/infrastructure/s07_5/**`, `apps/web/app/(app)/s07_5/**`, `apps/web/src/ui/story-s07_5/**`, `tests/e2e/s07_5.spec.ts`
- Allowed read paths: `apps/web/src/modules/demo-operations/**`, `docs/operations/**`, `packages/test-fixtures/**`
- Owned schema objects: none
- Consumed schema objects (read/write only qua owner contract): none
- Migration predecessors: S01.3, S02.2, S02.3, S02.4, S02.5, S02.6, S04.3, S04.4, S04.5, S05.1, S05.2, S05.3, S06.4
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S07.5-AC1 [ux-evidence]: run evidence.s07_5.ac1.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC1; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S07.5-AC2 [ux-evidence]: run evidence.s07_5.ac2.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC2; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S07.5-AC3 [ux-evidence]: run evidence.s07_5.ac3.v1 and assert the exact command/journey/budget plus commit-bound evidence artifact named in AC3; no domain mutation, deadline or provider-fault template is implied unless the AC names it.
- S07.5-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- Gate/evidence: axe/NVDA transcript
- Gate/evidence: visual regression
- Gate/evidence: manual zoom/focus review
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
