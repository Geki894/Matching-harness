# E07 — Resilience, fixture, QA và zero-cost deployment

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Master: [Epic/Story Plan](index.md)
- Machine contract: [E07.json](../../.geki/spec/epics/E07.json)

## Mục tiêu

Đóng các gate course, tạo demo ngoại lệ lặp lại được và bàn giao một deployment 0 đồng có cleanup.

## Stories

| ID | Story | Dependencies |
|---|---|---|
| [S07.1](../stories/story-S07.1.md) | Retention, cleanup và legal-hold engine | S03.6, S03.7, S03.8, S04.2, S05.4, S06.3 |
| [S07.2](../stories/story-S07.2.md) | Observability, alerts, dead-letter và runbooks | S03.1, S06.4, S07.1 |
| [S07.3](../stories/story-S07.3.md) | Course fixture operator và exceptional-state demos | S02.5, S02.6, S03.6, S05.2, S06.2, S06.3, S07.1 |
| [S07.4](../stories/story-S07.4.md) | Security closure | S01.6, S03.8, S04.3, S04.4, S04.7, S06.2, S06.3, S06.5 |
| [S07.5](../stories/story-S07.5.md) | Accessibility và visual closure | S01.3, S02.2, S02.3, S02.4, S02.5, S02.6, S04.3, S04.4, S04.5, S05.1, S05.2, S05.3, S06.4 |
| [S07.6](../stories/story-S07.6.md) | Performance và long-copy closure | S01.3, S02.3, S06.4 |
| [S07.7](../stories/story-S07.7.md) | GATE-BOM-01 và full rehearsal | S03.2, S03.4, S07.1, S07.2, S07.3, S07.4, S07.5, S07.6 |
| [S07.8](../stories/story-S07.8.md) | Course deployment, cleanup và handoff evidence | S03.3, S03.5, S04.6, S07.7 |

## Epic obligations

- Mỗi Story phải có contract approved và exact dependency evidence trước khi chạy.
- Integration phải chứng minh cross-Story invariants, migration order và không phá shared contracts.
- Epic chỉ hoàn tất sau GitHub/integration evidence theo Geki policy.

## Forbidden scope

- Mobile-first hoặc native mobile.
- Payment, AI matching model hoặc antivirus/file scanning.
- Institutional production rollout khi chưa có owner/quota/security approval của Trường.
- Dịch vụ trả phí hoặc auto-upgrade có thẻ.

## Test obligations

- github
- Epic integration review cho toàn bộ 8 Story.

## Source decisions và hashes

- `_bmad-output/product-brief.md`: `5914de30db7399972178a74c86f9ef2f1707be45627d16f8081c49e29a9ca15d`
- `_bmad-output/brd.md`: `438ffd23a1de5d7658ab0aeed693f34442eeffee1c3d21a2e9cd71556103c95a`
- `_bmad-output/prd.md`: `86e3bd64a2b97fcf698a21c41c809245220d35afd91e61ec47db83813b07ebe5`
- `_bmad-output/EXPERIENCE.md`: `d24dda877a0f4c7769db30eea7182f9c9b83de97491b9781763b80caf54d31df`
- `_bmad-output/DESIGN.md`: `468b403758e0b8236fc4671de07f28a27509b121ef254b73309d0a7d0b57343e`
- `_bmad-output/architecture.md`: `1122cd1a4908a97738a2ef6b18524b3b5874a114b6c3e29769495bc0249ba75d`
- `_bmad-output/epics/index.md`: `e373d721175f1799c377f1b3e94657bc55edfd3714d3986c8e37d2a14e24fae3`
- `.geki/architecture.json`: `2ecb23f1550a41f7bd26ebae39cec6149c2d7d137ef70c90a66205558dc85114`

## Open questions

Không có câu hỏi chặn ở cấp Epic; provider-dependent behavior phải theo typed gate outcome.
