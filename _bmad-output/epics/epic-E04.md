# E04 — Group, roster, import và professional lifecycle

- Trạng thái: approved 2026-07-26T16:18:01.221Z
- Master: [Epic/Story Plan](index.md)
- Machine contract: [E04.json](../../.geki/spec/epics/E04.json)

## Mục tiêu

Thay seeded people/config bằng các quy trình quản trị và self-service thật.

## Stories

| ID | Story | Dependencies |
|---|---|---|
| [S04.1](../stories/story-S04.1.md) | Versioned CSV/XLSX templates, parser và preview | S01.7, S01.8 |
| [S04.2](../stories/story-S04.2.md) | Atomic component import và group lifecycle | S04.1 |
| [S04.3](../stories/story-S04.3.md) | Leader roster self-service và transfer | S04.2, S01.2 |
| [S04.4](../stories/story-S04.4.md) | Professional registration, profiles và Admin review | S01.3, S02.1 |
| [S04.7](../stories/story-S04.7.md) | Professional Admin review, bulk import và revoke | S04.1, S04.2, S04.4 |
| [S04.5](../stories/story-S04.5.md) | Full Admin taxonomy, schedule và room configuration | S02.1, S01.4 |
| [S04.6](../stories/story-S04.6.md) | People invitation và live-delivery integration | S04.3, S04.4, S04.7, S03.3, S03.7 |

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
- Epic integration review cho toàn bộ 7 Story.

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
