# S03.2 — GATE-MAIL-01 exact-account live-mail certification

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Epic: [E03](../epics/epic-E03.md)
- Master: [Epic/Story Plan](../epics/index.md)
- Machine contract: [S03.2.yaml](../../.geki/spec/stories/S03.2.yaml)

## Goal

chứng minh implementation OTP của S01.3 hoạt động qua Brevo với đúng school sender và ngân sách course.

- Contract kind: `gate-producer`

## Dependencies

- S03.1
- S01.3
- S01.5
- S01.8

## Requirement ownership và handoff

- Owned requirements: FR-NOT-08, GATE-MAIL-01
- Shared/cross-cutting: FR-AUTH-01..03 live-provider evidence; domain owner S01.3
- Upstream acceptance refs: S03.1 approved acceptance + source hash; S01.3 approved acceptance + source hash; S01.5 approved acceptance + source hash; S01.8 approved acceptance + source hash
- Handoff from: S03.1 approved contract/result; S01.3 approved contract/result; S01.5 approved contract/result; S01.8 approved contract/result
- Handoff to: S07.7 consumes S03.2 result

## Executable acceptance scenarios

### AC1

Given egress armed for exact allowlist/sender and fresh quota reservation nonce; when Supabase Send Email Hook calls Brevo; then nonce consumes once, direct /otp bypass emits zero provider sends, accepted/ambiguous/bounce receipts are recorded and charged conservatively.

### AC2

Given rolling-hour/day budgets; when 20 login accounts and 30 Auth issues/hour plus FPT/Gmail OTP/recovery matrix execute; then atomic admission enforces 80 Auth/120 lifecycle/10 alert/210 hard total and records provider receipt/freshness without exceeding reserve.

### AC3

Given gate run ID and exact account/sender/plan/date; when mandatory checks finish; then versioned integration_gate_result stores redacted evidence links, receipt IDs, quota observations, bypass count, bounce/poll freshness and cleanup receipt; mail-pass is computed only if every mandatory check PASS, else mail-failed-degraded with reasons.

### AC4

Given webhook/poll evidence older than 5 minutes by DB clock, missing receipt or cleanup failure; when gate finalizes at exact boundary age>=5m; then it cannot emit mail-pass, live egress remains disarmed and downstream can still use fake adapter rehearsal.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.
- Không triển khai lại private logic/schema của dependencies: S03.1, S01.3, S01.5, S01.8; chỉ consume public contracts.
- Không hấp thụ acceptance của downstream Stories: S07.7.
- Không tự cấp/revoke domain authority; chỉ project state đã commit bởi domain owner.

## Architecture constraints

- Durable outbox, causal generation và shared provider result contract là bắt buộc.
- Live egress fail-closed theo typed gate outcome và quota ledger.
- Mọi mutation phải có authorization, idempotency, version/deadline, audit và negative tests.

## Affected surfaces và parallel ownership

- apps/web/src/modules/communications
- apps/web/src/platform
- supabase/functions/worker
- Owned paths: `apps/web/src/modules/communications/application/s03_2/**`, `apps/web/src/modules/communications/infrastructure/s03_2/**`, `supabase/migrations/*_s03_2_*.sql`, `supabase/tests/s03_2.sql`, `apps/web/app/(app)/s03_2/**`, `apps/web/src/ui/story-s03_2/**`, `tests/e2e/s03_2.spec.ts`, `apps/web/src/platform/s03_2/**`, `supabase/functions/worker/handlers/s03_2/**`
- Allowed read paths: `apps/web/src/modules/communications/**`, `apps/web/src/platform/**`, `supabase/functions/worker/**`
- Owned schema objects: `email_deliveries`
- Consumed schema objects (read/write only qua owner contract): `integration_gate_results` (owner S03.1), `provider_receipts` (owner S03.1), `provider_quota_buckets` (owner S01.8)
- Migration predecessors: S03.1, S01.3, S01.5, S01.8
- Forbidden overlap: Chỉ ghi ownedPaths; allowedReadPaths là read-only và phải gọi public command/query/RPC. Không tạo migration trước khi mọi migrationPredecessors đã merge vào serialized migration head. Không thay đổi product deadline/authority hoặc typed gate outcome trong implementation.

## Required test matrix và gates

- S03.2-AC1 [gate-producer]: run gate.s03_2.ac1.v1 with the exact provider/generation/quota/clock fixture named in AC1; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.2-AC2 [gate-producer]: run gate.s03_2.ac2.v1 with the exact provider/generation/quota/clock fixture named in AC2; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.2-AC3 [gate-producer]: run gate.s03_2.ac3.v1 with the exact provider/generation/quota/clock fixture named in AC3; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.2-AC4 [gate-producer]: run gate.s03_2.ac4.v1 with the exact provider/generation/quota/clock fixture named in AC4; assert durable domain/projection state, receipt/evidence, cleanup/compensation and terminal typed result.
- S03.2-UI: Playwright/NVDA fixture asserts the Story-specific Vietnamese loading/empty/error/permission/expired-or-degraded states and the UI outcome named by its ACs.
- S03.2-PROVIDER: fake/live adapter contract asserts accepted/ambiguous/terminal, generation, quota/receipt and cleanup outcomes named by this Story only.
- Gate/evidence: produces:GATE-MAIL-01
- Evidence bổ sung: database-migration
- Evidence bổ sung: playwright
- Evidence bổ sung: sandbox-api
- Evidence bổ sung: email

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
