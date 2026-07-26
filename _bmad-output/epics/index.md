# Mentor Booking — Epic and Story Plan

## 0. Siêu dữ liệu

- Trạng thái: đã phản biện và ổn định để phát sinh Epic/Story Contracts; chưa implementation-approved
- Nguồn: [`../prd.md`](../prd.md), [`../EXPERIENCE.md`](../EXPERIENCE.md), [`../DESIGN.md`](../DESIGN.md), [`../architecture.md`](../architecture.md)
- Architecture machine artifact: [`../../.geki/architecture.json`](../../.geki/architecture.json)
- Tổng: 7 Epic, 47 Story
- Nguyên tắc: vertical slice trước, full planned scope sau; không Story nào tự mở rộng sang mobile, payment, AI matching model hoặc institutional production

## 1. Delivery map

```mermaid
flowchart LR
  E01["E01 Nền tảng & định danh"] --> E02["E02 Luồng matching lõi"]
  E01 --> E03["E03 Email, Calendar & resource"]
  E02 --> E03
  E01 --> E04["E04 Nhóm, import & professional"]
  E02 --> E04
  E02 --> E05["E05 Feedback, outcome & note"]
  E04 --> E05
  E04 --> E06["E06 Report, sanction & appeal"]
  E05 --> E06
  E03 --> E07["E07 Hardening, demo & deployment"]
  E04 --> E07
  E05 --> E07
  E06 --> E07
```

Mốc demo:

1. Sau E01: landing đẹp, login/context thật với provider-neutral local/fake mail; live Brevo được chứng nhận ở E03.
2. Sau E02: group tạo request, chọn slot, match, mời, accept và xác nhận phòng thật.
3. Sau E03: OTP/lifecycle email, Google Calendar/Meet, recovery và roster delivery thật nếu gate pass.
4. Sau E05: meeting hoàn tất có feedback/note/outcome.
5. Sau E07: full course demo, fixture ngoại lệ, evidence và cleanup.

## 2. E01 — Nền tảng web, định danh và authorization

### Mục tiêu

Tạo một application shell FPT-inspired có protected database boundary và các luồng đăng nhập/session đủ làm nền cho mọi vertical slice.

### Nghĩa vụ Epic

- Next.js/Supabase scaffold theo Architecture, không drift module.
- Token/design system và desktop accessibility baseline.
- Ordinary OTP/context và Admin password+TOTP/Owner bootstrap.
- Protected query/command RPC, app session, epoch, audit/idempotency/rate/quota nền.
- Seed tối thiểu chạy logic thật nhưng egress disarmed.

### Stories

#### S01.1 — Scaffold modular monolith và design foundation

- Goal: tạo repository runtime, Next.js app shell, Supabase local, migrations, test/toolchain và local design tokens.
- Dependencies: none.
- Acceptance outline:
  - pinned Node/Supabase CLI/Deno/tool versions và lockfiles;
  - module folders đúng Architecture; CI build/lint/type/test;
  - landing/app shell token pairs, focus, zoom reflow baseline;
  - no Supabase key/Auth SDK trong client chunks.
- Gates: unit, typecheck, build, accessibility smoke, bundle-secret scan.

#### S01.2 — Identity schema, opaque app sessions và protected RPC boundary

- Goal: có account/context/session/epoch model và database-authorized read/write contract.
- Dependencies: S01.1.
- Acceptance outline:
  - session hash, idle/absolute/max-three/oldest eviction;
  - positive/negative cross-context query RPC tests;
  - authority epoch revoke thắng concurrent mutation;
  - service-role raw domain read bị policy/test chặn.
- Gates: pgTAP, concurrency, security review.

#### S01.3 — Landing, provider-neutral OTP và context selector

- Goal: landing hoàn chỉnh và Leader/Professional đăng nhập OTP qua server/Auth Hook reservation với local fake/Mailpit adapter.
- Dependencies: S01.2.
- Acceptance outline:
  - top/final CTA, hero animation/reduced-motion/static failure;
  - server route, signed Hook interface, exact reservation consumption và direct-bypass negative tests với fake/local adapter;
  - generic non-enumerating OTP states, resend/expiry/replacement;
  - 0/1/n context behavior và route/back reauthorization;
  - session expiry safe draft behavior.
- Gates: fake adapter security contract, Playwright, NVDA/keyboard, Lighthouse; không yêu cầu live provider evidence.

#### S01.4 — Privileged invitation claim, activation và password+TOTP login

- Goal: claim một privileged capability đã được cấp, kích hoạt và đăng nhập qua password→TOTP đúng identity.
- Dependencies: S01.2, S01.3.
- Acceptance outline:
  - password→TOTP, TOTP enrollment/confirm và first-login activation;
  - generic exact-identity claim contract nhận target-role/version từ issuer, expiry/replay/concurrent claim;
  - Story không sở hữu issue/cancel/resend hoặc quyết định role;
  - Admin idle 60m/absolute 8h; step-up exact change;
  - provider-neutral invitation/login UI và local delivery dùng contract S01.3.
- Gates: auth/activation threat tests, concurrency, Playwright.

#### S01.5 — Privileged recovery và session governance

- Goal: khôi phục factor/password mà không hạ trust level hoặc giữ session cũ.
- Dependencies: S01.3, S01.4.
- Acceptance outline:
  - recovery codes one-time, rotate/invalidate và exhausted state;
  - forgot-password sequence qua provider-neutral mail, không enumeration;
  - lost-TOTP Admin-assisted recovery có step-up/audit và không self-approve;
  - password/factor change revoke mọi session/epoch; stale/replayed recovery capability bị deny.
- Gates: recovery threat tests, mailbox fake contract, revoke-vs-mutation race.

#### S01.6 — Owner/Admin trust-root lifecycle và bootstrap

- Goal: cấp capability privileged và chuyển authority nguyên tử mà không mất Owner cuối cùng.
- Dependencies: S01.4, S01.5.
- Acceptance outline:
  - one-time exact-identity root bootstrap;
  - issue/cancel/resend invitation với target-role/version, step-up và global trust-root lock;
  - successful claim từ S01.4 atomically chuyển pending invitation→active authority đúng role/version;
  - negative self-invite, target-role tamper, stale/resend capability và concurrent claim;
  - Admin revoke, Owner grant/transfer và sole-Owner replacement;
  - last-Owner invariant serialize với concurrent grant/revoke/transfer;
  - role change yêu cầu step-up, revoke session/epoch và audit toàn bộ capability replay/expiry.
- Gates: trust-root concurrency, authority negative tests, independent security review.

#### S01.7 — Audit và operation envelope

- Goal: tạo append-only audit roles và trace envelope dùng chung.
- Dependencies: S01.2.
- Acceptance outline:
  - request→domain→outbox/provider correlation/causation lineage;
  - audit writer/reader/retention roles và safe-field redaction;
  - denial/failure/read/export tự audit;
  - trace completeness contract test.
- Gates: pgTAP, audit access/privacy, trace test.

#### S01.8 — Idempotency, authoritative clock và rate/quota foundation

- Goal: cung cấp transaction primitives trước domain/provider mutations.
- Dependencies: S01.2, S01.7.
- Acceptance outline:
  - atomic idempotency reservation/replay/lease/retention;
  - production DB clock + isolated test clock;
  - DB rate buckets + 24h pseudonymous IP retention;
  - hourly/daily quota schema: 80 Auth, 120 lifecycle, 10 alert, hard 210/300; reservation/refund/ambiguous/day-boundary/concurrent admission và 70/85/95 suppression.
- Gates: pgTAP, fake-clock boundary, concurrent duplicate/admission, privacy.

#### S01.9 — Deterministic course seed và egress control

- Goal: seed tối thiểu để vertical slice chạy logic thật mà không phát side effect ngoài ý muốn.
- Dependencies: S01.7, S01.8.
- Acceptance outline:
  - deterministic course seed, fixture badge, egress disarmed.
  - immutable demo cohort và exact arm/disarm authority;
  - reset idempotent, không đụng non-fixture data;
  - negative email/Calendar egress test.
- Gates: seed/reset, fixture containment, egress negative.

## 3. E02 — Matching request tới room-confirmed meeting

### Mục tiêu

Hoàn tất vertical slice có giá trị sớm nhất bằng seeded group/professional và phòng campus, chưa phụ thuộc Google.

### Nghĩa vụ Epic

- Request/proposal/slot-selection đầy đủ.
- Deterministic eligibility/ranking/explanation.
- Invitation/counter/deadline/proposal problem state machine.
- Room allocation thật, meeting không confirmed sớm.
- UI tiếng Việt theo Experience/Design.

### Stories

#### S02.1 — Minimal taxonomy, schedule, room và active seed

- Goal: tạo versioned taxonomy/schedule/room capability tối thiểu và seeded active profiles/groups.
- Dependencies: S01.9.
- Acceptance outline:
  - 4×6 course schedule là config, slot start/end có version;
  - room capacity/capability và no-overlap constraint;
  - seeded profile/group dùng domain tables, không hard-code UI.
- Gates: migration/pgTAP, seed evidence.

#### S02.2 — Project declaration và matching request draft

- Goal: Leader khai báo project, nhu cầu, mode và immutable Drive proposal declaration.
- Dependencies: S01.3, S02.1.
- Acceptance outline:
  - five-step Vietnamese form, autosave/safe restore;
  - supported Drive syntax, Docs rejection, acknowledgement;
  - declaration immutable sau dispatch; withdraw/recreate rules;
  - group/Leader authority rechecked in DB.
- Gates: API, Playwright, URL privacy/log redaction.

#### S02.3 — Server-side slot selection set và accessible matrix

- Goal: chọn mọi eligible slot trong 30 ngày mà không arbitrary cap.
- Dependencies: S02.2.
- Acceptance outline:
  - ≤1.000 eligible slot versions; batch ≤100 ops/32KB;
  - mutable/frozen/expired CAS, update-vs-freeze race;
  - ≥48h rule, dedupe, mode intersection;
  - keyboard/NVDA/200% zoom matrix and list fallback.
- Gates: boundary/concurrency, accessibility transcript.

#### S02.4 — Eligibility, ranking và candidate evaluation

- Goal: trả ranked Mentor/Investor cards có fit explanation và relevance coverage.
- Dependencies: S02.3.
- Acceptance outline:
  - role/profile/taxonomy/sanction/cooldown/self-match filters;
  - deterministic tie-break; reliability chỉ supporting;
  - select relevant, skip reason; untried waitlist tối đa 14 ngày;
  - cooldown cùng cặp 7 ngày và candidate opt-out khỏi đề tài 30 ngày, tính bằng DB clock;
  - lazy/worker expiry cùng cho một projection; hết hạn làm candidate được đánh giá lại, không tự dispatch;
  - no private reason leakage.
- Gates: deterministic unit/property, permission, UI evidence.

#### S02.5 — Invitation, counter và proposal-problem state machine

- Goal: dispatch một candidate, xử lý accept/reject/counter/report/expiry đúng deadline.
- Dependencies: S02.4, S01.8.
- Acceptance outline:
  - one active invitation, 36h/12h/24h review, source remaining-time resume;
  - candidate chooses slot+mode atomically; counter slot ≥24h;
  - timeout/cooldown attribution; exact boundary wins;
  - proposal unavailable và group next action.
- Gates: state-machine/concurrency/fake-clock, Playwright.

#### S02.6 — Room-first meeting confirmation và in-app lifecycle

- Goal: final acceptance tạo participant lock + room resource và chỉ sau đó confirmed.
- Dependencies: S02.5, S02.1.
- Acceptance outline:
  - group/candidate/room no-overlap transaction;
  - provisioning state before confirmed;
  - logistics snapshot + in-app notification;
  - cancel không lỗi khi còn ≥12h và bắt buộc lý do; hành vi lặp lại vào Admin insight;
  - late-cancel là phiên bản `pending`: meeting vẫn confirmed cho tới khi Admin approve/deny;
  - request pending tự hết hiệu lực đúng thời điểm bắt đầu; quyết định và expiry cùng CAS, không hủy nhầm resource;
  - final-6h immutability baseline cho mode/resource đã chốt.
- Gates: exclusion/race/idempotency, end-to-end room journey.

## 4. E03 — Email, Calendar/Meet và resource recovery

### Mục tiêu

Biến các projection/provider thành thật, có quota, reconciliation và failure containment.

### Nghĩa vụ Epic

- Authenticated fair worker + durable outbox/dead letter.
- Unified Brevo quota ledger/Auth Hook/lifecycle delivery.
- Exact-account Calendar API spike và adapter.
- Provision/update/cancel/recovery/replacement.
- Roster logistics và wrong-recipient containment.

### Stories

#### S03.1 — Authenticated scheduler, outbox dispatcher và shared provider contracts

- Goal: worker mỏng, fair, observable và deterministic fault injection.
- Dependencies: S01.7, S01.8.
- Acceptance outline:
  - signed fresh Cron invocation, replay/overlap deny;
  - per-kind batch/budget/cursor/lease;
  - dead-letter replay/supersede/acknowledge;
  - fake adapter common result/error suite;
  - shared contract bắt buộc cho recipient data class, quota reservation, accepted/ambiguous/rejected, causal order, receipt và cleanup.
- Gates: local Cron→Edge smoke, poisoned-category fairness, trace completeness.

#### S03.2 — GATE-MAIL-01 exact-account live-mail certification

- Goal: chứng minh implementation OTP của S01.3 hoạt động qua Brevo với đúng school sender và ngân sách course.
- Dependencies: S03.1, S01.3, S01.5, S01.8.
- Acceptance outline:
  - exact reservation nonce consumed once; direct `/otp` bypass sends nothing;
  - 20 login accounts/30 Auth issues/hour; rehearsals ≥2h;
  - FPT/Gmail OTP/recovery delivery evidence;
  - bounce webhook/receipt polling, stale fail-closed;
  - Story là gate-producer và kết thúc bằng typed outcome `mail-pass` hoặc `mail-failed-degraded`; không đòi GATE-MAIL-01 có sẵn;
  - chỉ `mail-pass` mới thỏa consumer cần live mail; evidence dọn sạch mailbox/resource test theo retention.
- Produces gate: GATE-MAIL-01.

#### S03.3 — Transactional invitation/meeting email delivery

- Goal: domain mail qua outbox có accepted/ambiguous/bounce semantics và kiểm thử được với provider fake.
- Dependencies: S03.1, S02.5.
- Acceptance outline:
  - acceptance starts deadline; ambiguous does not blind retry;
  - bounce voids no-liability; delivery ledger/receipt;
  - quota reserve protects Auth and suppresses non-critical mail first;
  - templates logistics/private-data rules;
  - tuân shared provider contract S03.1 và cleanup receipt/payload đúng retention;
  - Story hoàn tất bằng fake contract; live egress chỉ được arm khi GATE-MAIL-01=`mail-pass`.
- Gates: timeout-after-acceptance, late webhook, quota tests.

#### S03.4 — GATE-CAL-01 exact-account Calendar capability spike

- Goal: đo đúng khả năng của school account và chọn capability branch mà không giả định central organizer chắc chắn hoạt động.
- Dependencies: S03.1.
- Acceptance outline:
  - scope-minimum OAuth, testing-token expiry health;
  - deterministic event ID, `sendUpdates=all`, conference async poll;
  - duplicate/timeout/read-after-write/quota/revoke cases;
  - cleanup all test resources;
  - Story là gate-producer và luôn kết thúc bằng một typed outcome: `central-supported`, `central-unsupported-delegated-eligible`, hoặc `central-unsupported-room-only`;
  - central failure không làm Story thất bại nếu evidence đủ để chọn delegated hoặc room-only.
- Produces gate: GATE-CAL-01.

#### S03.5 — Selected Calendar capability adapter và online resource swap

- Goal: hiện thực đúng branch do GATE-CAL-01 chọn và swap phòng/online an toàn.
- Dependencies: S03.4, S02.6.
- Required gate outcome: một trong ba typed outcomes của GATE-CAL-01.
- Acceptance outline:
  - central hoặc delegated adapter khi eligible; `room-only` là nhánh hợp lệ và không giả tạo online;
  - 3 retries/generation/causal ordering/compensation;
  - mode change theo cutoff; old resource retained khi swap mới thất bại;
  - shared provider contract S03.1 áp dụng cho event/attendee/conference cleanup.
- Gates: provider fake/live contract, swap race, capability-branch e2e.

#### S03.6 — Recovery, replacement và resource-failure workflow

- Goal: xử lý provider failure mà không tách rời hai phía hoặc xác nhận resource giả.
- Dependencies: S03.5, S02.6.
- Acceptance outline:
  - 3 automatic retries rồi tạo Admin incident, không silent fallback;
  - final-6h failure: Admin cung cấp link thủ công hoặc phòng ngoài pool; nếu không có, hủy không lỗi;
  - trong 24h sau lỗi có thể replacement bằng meeting mới; không resurrect meeting cũ;
  - DB state là authoritative, compensation và generation chống late completion.
- Gates: retry/generation race, final-6h incident, replacement e2e.

#### S03.7 — Participant delivery ledger và Calendar reconciliation

- Goal: giao logistics-only tới participant snapshot và reconcile đúng resource branch đã chọn.
- Dependencies: S03.3, S03.5, S04.3.
- Acceptance outline:
  - per-recipient delivery ledger cho mọi branch;
  - online branch có stable create/update/cancel event identity và Calendar drift reconciliation;
  - room-only branch ghi Calendar=`not-applicable`, giao in-app/email logistics và reconcile room resource, không đòi event/conference;
  - toàn bộ roster hiện hành nhận link/logistics; lỗi member chỉ gửi một thông báo có chi tiết cho Leader;
  - DB-authoritative reconciliation sửa attendee/event/room drift theo capability và generation;
  - recipient snapshot, quota, ambiguous, receipt và cleanup tuân shared contract S03.1.
- Gates: roster-change race, late receipt, reconciliation.

#### S03.8 — Wrong-recipient containment và conference recreation

- Goal: chặn tiếp tục lộ logistics/resource khi membership/authority bị revoke theo capability branch.
- Dependencies: S03.7, S04.3, S04.7.
- Acceptance outline:
  - mọi branch revoke delivery authority theo epoch và chặn future notifications;
  - online branch remove attendee; nếu không chứng minh access đã thu hồi thì fence rồi recreate event/conference cho đúng tập người nhận;
  - room-only branch không tạo/recreate conference; cập nhật participant projection và quyền xem logistics/phòng;
  - residual exposure tạo incident/audit nhưng không tự kết tội subject;
  - cleanup resource cũ theo branch idempotent, late provider callback không mở lại quyền.
- Gates: wrong-recipient scenario, revoke-vs-send race, privacy/security review.

## 5. E04 — Group, roster, import và professional lifecycle

### Mục tiêu

Thay seeded people/config bằng các quy trình quản trị và self-service thật.

### Stories

#### S04.1 — Versioned CSV/XLSX templates, parser và preview

- Goal: download template và parse bounded snapshot/delta.
- Dependencies: S01.7, S01.8.
- Acceptance outline:
  - CSV/XLSX version/mode explicit; worksheet/range/mapping;
  - zip/formula/DDE/macro/OLE/external allowlist rejection;
  - exact size/cell/time/memory bounds and deployed Hobby spike;
  - preview bind source/base/schema/graph hash.
- Gates: parser malicious fixtures, deployed max workbook.

#### S04.2 — Atomic component import và group lifecycle

- Goal: commit independent conflict components không mất revision.
- Dependencies: S04.1.
- Acceptance outline:
  - deterministic per-group serialization/rebase;
  - partial success component ledger/idempotency;
  - group min-two/one-Leader/code history/dissolution;
  - error report chỉ đúng team/row/component.
- Gates: concurrency/merge, partial retry, audit.

#### S04.3 — Leader roster self-service và transfer

- Goal: Leader xem/sửa proposal roster và chuyển quyền có claim 48h.
- Dependencies: S04.2, S01.2.
- Acceptance outline:
  - Leader submission chờ Admin; active member snapshot là domain truth;
  - pending fail-closed; claim/cancel/expiry version race;
  - former Leader mất login authority, group work không đổi owner;
  - feedback clock pause tối đa 48h.
- Gates: authority concurrency, projection/UX states.

#### S04.4 — Professional registration, profiles và Admin review

- Goal: Mentor/Investor tự đăng ký, claim mailbox và hoàn thiện profile/context.
- Dependencies: S01.3, S02.1.
- Acceptance outline:
  - invited/draft/requested và mailbox claim;
  - dual contexts không cross-authorize;
  - profile expertise/industry/investment-interest validation và submit-for-review;
  - duplicate/collision fail closed, không tự gán active role.
- Gates: role/privacy/security, registration/profile Playwright.

#### S04.7 — Professional Admin review, bulk import và revoke

- Goal: Admin tạo/duyệt/thu hồi từng professional profile qua canonical import/review boundary.
- Dependencies: S04.1, S04.2, S04.4.
- Acceptance outline:
  - bulk preapproval import reuse parser/preview/component ledger + mailbox claim;
  - requested→active/rejected và active→revoked theo từng context;
  - approve/reject/revoke reason, no self-approval;
  - revoke chặn việc mới nhưng giữ narrow historical authority cho meeting đã bắt đầu tới cutoff feedback/note bình thường;
  - revoke-vs-submit và dual-profile sanction/revoke được kiểm thử.
- Gates: import/review concurrency, authority/privacy/security.

#### S04.5 — Full Admin taxonomy, schedule và room configuration

- Goal: Admin version hóa matrix dynamic, taxonomy relation và room pool/capacity.
- Dependencies: S02.1, S01.4.
- Acceptance outline:
  - schedule version không invalidate silently;
  - 30-day eligible slot count ≤1.000;
  - room capability/reservation conflict views;
  - consequence preview + audit for config change.
- Gates: version/race, accessibility Admin table/matrix.

#### S04.6 — People invitation và live-delivery integration

- Goal: nối claimant/member/professional lifecycle với unified mail/Calendar ledger, không tạo đường gửi riêng.
- Dependencies: S04.3, S04.4, S04.7, S03.3, S03.7.
- Acceptance outline:
  - invitation/activation/member logistics đi qua outbox, quota và receipt contract S03.1;
  - bounced/ambiguous delivery không tự cấp authority và có retry/next action rõ;
  - roster snapshot mới chỉ áp dụng cho cuộc họp mới; meeting cũ dùng participant snapshot đã khóa;
  - email member lỗi chỉ tạo một Leader notice có recipient/error, không làm phiền Admin trừ Leader/professional report;
  - provider-fake path đủ để hoàn tất Story; live egress chỉ arm khi GATE-MAIL-01=`mail-pass`.
- Gates: claimant race, bounced invite, roster snapshot e2e.

## 6. E05 — Meeting outcome, feedback và note

### Mục tiêu

Chứng minh cuộc gặp có kết quả cuối cùng, provenance và ghi chú đúng quyền.

### Stories

#### S05.1 — Meeting completion và one-sided feedback

- Goal: meeting end chuyển awaiting-feedback và một phía có thể ghi outcome.
- Dependencies: S02.6.
- Acceptance outline:
  - Leader group-side và accepted professional authority;
  - reported-completed/no-show provenance, no auto-guilt;
  - 7d submit, 24h amend không vượt cutoff;
  - private rating/comment visibility.
- Gates: clock/authority, e2e.

#### S05.2 — Contradictory outcome và Admin resolution

- Goal: mở dispute khi hai phía mâu thuẫn và Admin resolve.
- Dependencies: S05.1.
- Acceptance outline:
  - completed/no-show/insufficient-evidence outcomes;
  - significant late không tự no-show;
  - participant-safe vs Admin history projection;
  - resolution không tự tạo enforcement finding.
- Gates: state/provenance/privacy.

#### S05.3 — Private/shared meeting notes và corrections

- Goal: note group/professional side với immutable shared version.
- Dependencies: S05.1.
- Acceptance outline:
  - private-admin default; shared-counterparty explicit;
  - shared cannot recall; edit creates version+notification;
  - 7d edit, append-only correction to retention;
  - roster member không nhận note.
- Gates: permission/version/notification.

#### S05.4 — Feedback authority qua transfer/dissolution và retention

- Goal: giữ narrow historical closure đúng cutoff khi authority thay đổi.
- Dependencies: S05.1, S05.3, S04.3, S04.7.
- Acceptance outline:
  - transfer pause/resume CAS;
  - started-before-dissolution snapshotted Leader closure;
  - professional bị revoke vẫn có narrow historical feedback/amend/outcome visibility tới cutoff bình thường của meeting đã bắt đầu;
  - current Leader group-note ownership;
  - retention anchor/version/cleanup hold.
- Gates: transfer/dissolution/revoke race, cleanup CAS.

## 7. E06 — Report, sanction, appeal và Admin insight

### Mục tiêu

Cho Admin dữ liệu và quyền xử lý rõ ràng mà không tự động kết tội.

### Stories

#### S06.1 — Reports, cases và subject history dashboard

- Goal: một phía report, Admin xem history/provenance trực quan.
- Dependencies: S05.1, S04.7.
- Acceptance outline:
  - text required, evidence URL optional/protected;
  - report/finding/warning/outcome tách biệt;
  - dashboards denominator/provenance/fixture exclusion;
  - no threshold auto-sanction.
- Gates: privacy/audit/dashboard accessibility.

#### S06.2 — Warning, temporary/indefinite sanction và cascade

- Goal: Admin quyết định warning/sanction và thu hồi domain/session authority một cách nguyên tử.
- Dependencies: S06.1, S04.2, S04.3, S05.4.
- Acceptance outline:
  - reason/duration/preview; separate profile sanction;
  - domain future work cancel, started meeting historical closure;
  - sanctioned-session allowlist and epoch revocation;
  - lift/expiry không resurrect closed objects.
- Gates: authority/race/domain cascade, independent security review.

#### S06.5 — Sanction external projection containment

- Goal: chiếu sanction đã commit sang email/Calendar/room và báo residual access riêng.
- Dependencies: S06.2, S03.6, S03.8.
- Acceptance outline:
  - cancel/update/fence future external resources theo causal generation;
  - room-only và online containment đều có branch-specific completion;
  - provider ambiguous/failure tạo residual incident cho Admin, không rollback domain sanction;
  - retry/cleanup idempotent và late callback không khôi phục authority.
- Gates: provider containment race, partial-failure incident, branch e2e.

#### S06.3 — Version-bound appeal lifecycle

- Goal: sanctioned subject nộp và theo dõi appeal trong đầy đủ eligibility window.
- Dependencies: S06.2.
- Acceptance outline:
  - one appeal/sanction version; active +30d after end/lift;
  - submitted edit/withdraw, under-review lock;
  - 7d overdue escalation no auto-deny/suspend;
  - uphold/shorten/narrow/lift; post-sanction normal entry.
- Gates: state/deadline/permission.

#### S06.4 — Unified Admin queues và reliability insights

- Goal: operational dashboard hợp nhất queue, response/reliability và enforcement aging.
- Dependencies: S06.1, S06.3, S06.5, S03.6, S03.8.
- Acceptance outline:
  - queue types and priority/aging;
  - candidate non-response vs group/system attribution;
  - charts/table alternatives and small-denominator warning;
  - case/subject deep links preserve scoped projection.
- Gates: data correctness, visual/accessibility.

## 8. E07 — Resilience, fixture, QA và zero-cost deployment

### Mục tiêu

Đóng các gate course, tạo demo ngoại lệ lặp lại được và bàn giao một deployment 0 đồng có cleanup.

### Stories

#### S07.1 — Retention, cleanup và legal-hold engine

- Goal: dọn dữ liệu/provider resource đúng anchor mà vẫn giữ audit và hold cần thiết.
- Dependencies: S03.6, S03.7, S03.8, S04.2, S05.4, S06.3.
- Acceptance outline:
  - fake-clock due selection, per-kind bounded batch và idempotent retry;
  - hold/reopen/cleanup CAS chống race, tombstone không làm mất provenance;
  - provider partial failure tạo residual incident và không xóa bằng chứng quá sớm;
  - dry-run/preview, exact retention anchor và cleanup receipt.
- Gates: retention boundary, hold race, provider partial cleanup.

#### S07.2 — Observability, alerts, dead-letter và runbooks

- Goal: operator nhìn thấy và xử lý backlog/provider/auth/cleanup failure.
- Dependencies: S03.1, S06.4, S07.1.
- Acceptance outline:
  - signal catalog thresholds/freshness;
  - in-app incidents và quota-aware critical email;
  - trace user→outbox→provider→reconcile→cleanup;
  - poison replay/supersede/acknowledge runbooks.
- Gates: synthetic trip/clear, trace completeness.

#### S07.3 — Course fixture operator và exceptional-state demos

- Goal: seed meeting-end/dispute/sanction/appeal/recovery states nhưng dùng logic thật.
- Dependencies: S02.5, S02.6, S03.6, S05.2, S06.2, S06.3, S07.1.
- Acceptance outline:
  - operator-only immutable demo cohort;
  - egress off by default, exact arm/disarm;
  - fixture excluded metrics/history;
  - deterministic reset and badge/disclosure.
- Gates: fixture containment, egress negative test.

#### S07.4 — Security closure

- Goal: đóng authorization, session, recipient và external-containment threat model.
- Dependencies: S01.6, S03.8, S04.3, S04.4, S04.7, S06.2, S06.3, S06.5.
- Acceptance outline:
  - cross-context/IDOR/CSRF/CSP/secret scan;
  - privileged lifecycle, revoke-vs-mutation và sole-Owner invariant;
  - wrong-recipient, bounced invite, stale session và sanctioned allowlist;
  - independent risk-routed security review không còn blocking finding.
- Gates: threat suite, dependency audit, independent security review.

#### S07.5 — Accessibility và visual closure

- Goal: áp full EXPERIENCE/DESIGN contract cho core và exception journeys.
- Dependencies: S01.3, S02.2, S02.3, S02.4, S02.5, S02.6, S04.3, S04.4, S04.5, S05.1, S05.2, S05.3, S06.4.
- Acceptance outline:
  - 1366×768, 200%, keyboard, NVDA, reduced motion;
  - landing animation/static failure và app shell/dense table/matrix;
  - long Vietnamese, loading/empty/error/permission/expired/degraded states;
  - charts có table alternative và không dựa riêng vào màu.
- Gates: axe/NVDA transcript, visual regression, manual zoom/focus review.

#### S07.6 — Performance và long-copy closure

- Goal: giữ interaction/route budgets trên desktop free-tier deployment.
- Dependencies: S01.3, S02.3, S06.4.
- Acceptance outline:
  - Lighthouse/route payload/query budgets theo Architecture;
  - hero animation không chặn CTA và failure chuyển static;
  - slot matrix 1.000 items, Admin dense table và long-copy benchmark;
  - server pagination/bounded exports, không client-load toàn bộ domain.
- Gates: deployed Lighthouse, load/query plan, bundle budget.

#### S07.7 — GATE-BOM-01 và full rehearsal

- Goal: chứng minh workload nằm trong free quota với 30% reserve và mọi core gate tương thích.
- Dependencies: S03.2, S03.4, S07.1, S07.2, S07.3, S07.4, S07.5, S07.6.
- Acceptance outline:
  - nhận GATE-MAIL-01=`mail-pass|mail-failed-degraded` và mọi typed outcome GATE-CAL-01;
  - exact plans/owners/quota/date và 20-mailbox/8-meeting bounds;
  - two rehearsals ≥2h, retry/ambiguous/bounce accounting;
  - Supabase pause warmup, OAuth expiry, provider degraded/room-only behavior;
  - `mail-failed-degraded` chạy fake provider/security rehearsal và chỉ có thể tạo `bom-degraded`, không được giả live delivery;
  - `bom-pass` đòi `mail-pass`, một Calendar capability branch đã chứng minh, free-budget reserve và cleanup pass;
  - no card/paid auto-upgrade; terminal result `bom-pass|bom-degraded|bom-blocked`.
- Produces gate: GATE-BOM-01.

#### S07.8 — Course deployment, cleanup và handoff evidence

- Goal: deploy `.vercel.app`, bootstrap/arm/demo/disarm/cleanup và đóng course evidence.
- Dependencies: S03.3, S03.5, S04.6, S07.7.
- Required gate outcome: GATE-BOM-01=`bom-pass`.
- Acceptance outline:
  - migration/pgTAP/Owner bootstrap gates;
  - at least one real Calendar/Meet or room path and real mail smoke;
  - cleanup resources ≤24h, fixture 7d, retention jobs;
  - runbook, seeded test accounts, demo script and institutional blockers.
- Gates: production deployment smoke, cleanup rehearsal, final independent review.

## 9. Cross-Epic rules

- Không Story được đánh dấu ready nếu dependency contract chưa approved.
- Gate-producer được chạy khi prerequisite/test account/egress control đã sẵn sàng và phải tạo typed outcome; nó không tự đòi gate mình đang sản xuất.
- Gate-consumer phải khai rõ outcome chấp nhận; consumer live-mail chỉ nhận `mail-pass`, Calendar consumer nhận đúng một trong ba capability branch.
- Story dependency DAG là authoritative; sơ đồ Epic chỉ diễn tả value/milestone flow.
- Mọi mutation Story phải liệt kê idempotency, version/deadline, audit và permission negative tests.
- Mọi email/Calendar Story phải liệt kê recipient data class, quota accounting, ambiguous result và cleanup.
- Mọi UI Story phải có Vietnamese copy, loading/empty/error/permission/expired, keyboard/focus và 200% zoom obligations tương ứng.
- Story tạo schema chỉ tạo table/index/function mà acceptance của Story sử dụng.
- Mỗi Story Contract phải khai `owned_paths`, schema objects, shared contracts, migration predecessor và `forbidden_overlap`.
- Foundation migrations được serialize; thay đổi shared contract phải additive hoặc versioned; provider contract merge trước consumer.
- Core live path được ưu tiên theo DAG S01.1→S01.2→S01.7→S01.8→S01.9→S02.1→S02.2→S02.3→S02.4→S02.5→S02.6; S01.3→S01.4→S01.5→S01.6 và provider gate có thể xen kẽ đúng dependency.

## 10. Requirement-to-Story coverage ledger

| Nguồn | Story authoritative | Mức phủ |
|---|---|---|
| FR-AUTH-01..08 | S01.2, S01.3 | Core live |
| FR-AUTH-09..16 | S01.4, S01.5, S01.6 | Full course |
| FR-GRP-01..18 | S04.1, S04.2, S04.3, S05.4 | Full course |
| FR-PRO-01..09 | S04.4, S04.7, S04.6 | Full course |
| FR-REQ-01..10 | S02.2, S02.3 | Core live |
| FR-MAT-01..10 | S02.4 | Core live |
| FR-INV-01..12 | S02.5 | Core live |
| FR-MTG-01..17 | S02.6, S03.4, S03.5, S03.6, S03.7, S03.8 | Core live + provider |
| FR-NOT-01..10 | S03.2, S03.3, S03.7, S03.8, S04.6 | Provider |
| FR-FBK-01..09 | S05.1, S05.2, S05.4 | Full course |
| FR-NOTE-01..04 | S05.3, S05.4 | Full course |
| FR-ENF-01..16 | S06.1, S06.2, S06.3, S06.5 | Full course |
| FR-ADM-01..07 | S01.7, S04.5, S06.4 | Full course |
| FR-DEMO-01..04 | S01.9, S07.3 | Course demo |
| NFR-01, NFR-11 | S07.7, S07.8 | Course deployment |
| NFR-02..04, NFR-09..10 | S07.5, S07.6 | Quality closure |
| NFR-05 | S01.8 và Story domain mutation tương ứng | Cross-cutting |
| NFR-06 | S03.1, S07.2 | Reliability |
| NFR-07 | S07.4 | Security closure |
| NFR-08 | S01.7, S07.1 | Audit/retention |
| GATE-MAIL-01 | Producer S03.2; S03.3/S04.6 fake-complete và live-arm chỉ với `mail-pass`; S07.7 consume cả hai outcomes | Course gate |
| GATE-CAL-01 | Producer S03.4; consumer S03.5, S07.7 | Course gate |
| GATE-BOM-01 | Producer S07.7; consumer S07.8 | Course gate |
| Institutional production blockers | S07.8 handoff | Institutional-blocked |

Không có FR/NFR đã chốt nào bị loại khỏi planned scope. Mobile, payment, AI model, antivirus scan và institutional production là out-of-scope hoặc institutional-blocked như PRD.

## 11. Open questions

Không có câu hỏi decomposition course-blocking. Readiness có thể chọn scope core trước, nhưng toàn bộ 47 Story vẫn được đặc tả và không bị loại khỏi planned scope.
