# Mentor Booking — Architecture Specification

## 0. Siêu dữ liệu

- Trạng thái: approved cho implementation readiness theo phê duyệt người dùng 2026-07-26T16:18:01.221Z
- Ngày chốt nguồn/quota: 2026-07-26
- Loại dự án: greenfield, web desktop/laptop, course demo 0 đồng
- Nguồn:
  - [`product-brief.md`](product-brief.md)
  - [`brd.md`](brd.md)
  - [`prd.md`](prd.md)
  - [`EXPERIENCE.md`](EXPERIENCE.md)
  - [`DESIGN.md`](DESIGN.md)
- Downstream: Epic/Story và `.geki/architecture.json` sau khi artifact này ổn định
- Múi giờ hiển thị: `Asia/Ho_Chi_Minh`; instant authoritative: UTC

## 1. Quyết định tổng thể

Chọn **modular monolith TypeScript**:

- một Next.js application chứa UI, REST API, authentication gateway và domain modules;
- một Supabase project cung cấp PostgreSQL, Auth, Cron và Edge Function worker;
- external side effects đi qua durable outbox;
- Google Calendar/Meet và email là provider adapters có capability gate;
- không microservice, event bus, CQRS, Repository/Unit of Work hay mobile surface.

Lý do: đủ nhanh cho khóa học hai ngày, một codebase dễ dùng với Codex/Geki, vẫn giữ được transaction, idempotency, authority epoch và provider recovery cần thiết. Phần phức tạp được đặt ở domain transaction/RPC và outbox, không phân tán thành nhiều service.

## 2. System context

```mermaid
flowchart LR
  U["Leader / Mentor / Nhà đầu tư / Admin"] --> W["Next.js modular monolith"]
  W --> A["Supabase Auth"]
  W --> P["Supabase PostgreSQL"]
  C["Supabase Cron"] --> E["Supabase Edge worker"]
  E --> P
  E --> G["Google Calendar / Meet"]
  E --> M["Brevo Transactional Email API"]
  P --> C
  R["Roster member (email only)"] <-->|"Calendar/email logistics"| G
  R <-->|"email logistics"| M
```

Database là nguồn sự thật. Calendar/email là projection và delivery channel; provider không quyết định trạng thái domain.

## 3. Technology baseline và BOM

| Layer | Chọn | Ghi chú |
|---|---|---|
| Language/runtime | TypeScript strict; Node.js active LTS được pin khi scaffold | Không pin floating `latest`; lockfile là nguồn version |
| Web framework | Next.js App Router | React Server Components cho read; Route Handlers REST cho mutation/testability |
| UI | React, Tailwind CSS, Radix/shadcn-style local components | Không phụ thuộc paid design/runtime |
| Validation | Zod schemas dùng chung ở API boundary | Domain invariant vẫn được enforce trong DB transaction |
| Database | PostgreSQL | Engine độc lập với hosting |
| Database hosting | Supabase Free | Course capacity gate; production/handoff phải đánh giá lại |
| ORM | Không dùng ORM | Tránh abstraction thừa cho transaction/RPC-heavy domain |
| Database driver/API | `@supabase/supabase-js` qua HTTPS PostgREST/RPC; server-only service client | Browser không query protected tables trực tiếp |
| Migration | Supabase CLI SQL migrations + seed tách riêng | Migration forward-only; fixture course-only |
| Authentication | Supabase Auth làm identity proof; app-managed opaque session gateway | Đáp ứng timeout/max-session/epoch mà Free plan không cung cấp trực tiếp |
| Scheduled work | Supabase Cron (`pg_cron`) → Supabase Edge Function worker | Không dùng Vercel Hobby Cron vì chỉ daily và không chính xác |
| Hosting web | Vercel Hobby, personal/non-commercial course project | `.vercel.app`; institutional production là deployment gate mới |
| Transactional email | Brevo Free HTTP API, provisional | Supabase Send Email Hook + domain outbox dùng chung ledger; custom domain/DNS là institutional gate |
| Calendar/Meet | Google Calendar API OAuth 2.0 | Central organizer ưu tiên; delegated OAuth conditional fallback |
| Test | Vitest, Testing Library, Playwright, axe-core, pgTAP, Lighthouse CI | NVDA + Chrome manual gate theo DESIGN |

### 3.1 Dated free-tier facts

- Supabase Free tại ngày kiểm tra: 500 MB database, 5 GB egress, 50.000 MAU, 500.000 Edge Function invocations; project có thể pause sau một tuần không hoạt động.
- Supabase built-in Auth SMTP chỉ dành cho demo, chỉ gửi tới project-team addresses và hiện giới hạn 2 email/giờ; vì vậy không dùng làm primary delivery.
- Supabase Auth email issuance có rate configuration phải smoke test; course admission giữ tối đa 30 Auth messages/giờ và không dựa vào SMTP.
- Brevo Free công bố 300 email/ngày; sender chưa authenticate domain có thể verify bằng mã gửi tới sender mailbox nhưng deliverability phải smoke test.
- Vercel Hobby phù hợp personal/non-commercial project; Vercel Cron Hobby không đáp ứng deadline vì tối đa một lần/ngày và có thể lệch trong giờ.
- Google OAuth app ở Publishing Status `Testing` giới hạn tối đa 100 test users và authorization/refresh token ngoài profile-only scopes hết hạn sau 7 ngày; đủ course rehearsal ngắn nhưng không phải production posture.

Nguồn chính thức:

- [Supabase pricing](https://supabase.com/pricing)
- [Supabase custom SMTP](https://supabase.com/docs/guides/auth/auth-smtp)
- [Supabase Send Email Hook](https://supabase.com/docs/guides/auth/auth-hooks/send-email-hook)
- [Supabase MFA/TOTP](https://supabase.com/docs/guides/auth/auth-mfa/totp)
- [Supabase Cron](https://supabase.com/docs/guides/cron)
- [Vercel Hobby](https://vercel.com/docs/plans/hobby)
- [Vercel Cron usage](https://vercel.com/docs/cron-jobs/usage-and-pricing)
- [Brevo Free plan](https://help.brevo.com/hc/en-us/articles/208589409-About-Brevo-s-pricing-plans)
- [Brevo sender verification](https://help.brevo.com/hc/en-us/articles/208836149-Create-a-new-sender-From-name-and-From-email)
- [Google Calendar create events](https://developers.google.com/workspace/calendar/api/guides/create-events)
- [Google Calendar scopes](https://developers.google.com/workspace/calendar/api/auth)
- [Google OAuth test audience](https://support.google.com/cloud/answer/15549945)

## 4. Repository và module boundaries

```text
apps/web/
  app/                      # route groups, pages, REST handlers
  src/modules/
    identity/
    groups/
    professionals/
    matching/
    scheduling/
    communications/
    feedback/
    enforcement/
    administration/
    demo-operations/
  src/ui/                   # local design-system components
  src/platform/             # Supabase, Google, Brevo adapters
supabase/
  migrations/
  functions/worker/
  tests/
packages/
  contracts/                # Zod DTO/event contracts, no domain persistence logic
  test-fixtures/
docs/
  adr/
  operations/
```

Rules:

1. Module chỉ expose application commands/queries và public contracts; không import private table adapter của module khác.
2. Cross-module write gọi một application use case hoặc một database command/RPC đã định nghĩa; không viết chéo table tùy tiện.
3. Không tạo generic repository/service wrapper. SQL/RPC cụ thể được đặt cạnh module sở hữu invariant.
4. `packages/contracts` không trở thành shared-domain dumping ground; chỉ DTO/event schema thực sự dùng ở hai runtime.
5. Edge worker chỉ claim outbox, gọi adapter và commit kết quả qua versioned RPC; không tái triển khai business rule.

## 5. Domain ownership và data model

### 5.1 Identity

Tables chính:

- `accounts`, `account_emails`
- `app_sessions`, `auth_pending_flows`, `recovery_code_hashes`
- `role_assignments`, `active_contexts`, `authority_epochs`
- `admin_invitations`, `owner_transfers`, `operator_recovery_executions`

Supabase `auth.users.id` chỉ là identity key. Role/group/profile/sanction không lưu trong mutable Auth metadata.

### 5.2 Groups và import

- `groups`, `group_code_history`, `group_members`
- `roster_revisions`, `roster_revision_members`
- `import_jobs`, `import_previews`, `import_conflict_components`
- `leader_transfers`

`group_id` bất biến. Active-state constraints và leader uniqueness được enforce bằng partial unique index/transaction. Import preview bind source hash, parser/schema version, base revision và graph hash.

### 5.3 Professionals

- `professional_profiles`
- `profile_role_assignments` (`mentor`, `investor`)
- `profile_revisions`, `profile_reviews`
- `taxonomy_nodes`, `taxonomy_relations`, `profile_taxonomies`

Mentor và investor là hai profile contexts độc lập trên cùng account; matching, sanction và dashboard dùng canonical profile subject.

### 5.4 Matching và negotiation

- `project_declarations`
- `matching_requests`, `request_revisions`
- `schedule_versions`, `slot_versions`
- `slot_selection_sets`, `slot_selection_items`
- `candidate_evaluations`, `candidate_cooldowns`, `waitlist_entries`
- `invitations`, `invitation_phases`, `proposal_problem_reviews`

Selection-set dùng state `mutable|frozen|expired`, monotonic version và content hash. Freeze/update chạy CAS trong cùng transaction. Invitation phase có `deadline_at`, saved remaining duration, version và terminal attribution.

### 5.5 Meetings và resources

- `meetings`, `meeting_versions`, `meeting_participant_snapshots`
- `resource_allocations`
- `rooms`, `room_capabilities`, `room_reservations`
- `external_calendar_events`, `provider_credentials`
- `provisioning_attempts`, `recovery_incidents`, `replacement_chains`
- `late_cancellation_requests`

PostgreSQL `tstzrange` + GiST exclusion constraint ngăn double-book room và authoritative participant interval. Meeting `confirmed` chỉ khi resource allocation commit. Provider event dùng stable deterministic external ID/generation.

### 5.6 Feedback, enforcement và operations

- `meeting_feedback`, `meeting_outcomes`
- `meeting_notes`, `meeting_note_versions`, `note_corrections`
- `reports`, `case_findings`
- `sanctions`, `sanction_versions`, `appeals`, `appeal_decisions`
- `notifications`, `delivery_attempts`
- `outbox_messages`, `idempotency_records`
- `audit_events`, `provider_incidents`, `fixture_runs`

Audit là append-only writer path. URL/evidence secret-bearing được lưu encrypted/protected reference, không copy vào general audit.

## 6. Authentication, session và authorization

### 6.1 Ordinary login

1. Web server tạo short-lived `auth_mail_reservation`, rồi adapter server-only gọi Supabase email OTP với `shouldCreateUser=false` (production) hoặc adapter fake/Mailpit (course demo); reservation nonce luôn bị consume trước khi gửi.
2. OTP verify hoàn tất identity proof nhưng chưa cấp product authority. Với adapter fake, server phát proof ngắn hạn một lần trong cookie HttpOnly; proof không đi vào JavaScript/browser storage.
3. Server resolve eligible ordinary contexts từ database, rồi dùng exact verified proof để tạo `app_session` opaque 256-bit; cookie chỉ chứa token, server lưu hash. Context `QUAN_TRI` không bao giờ được cấp từ ordinary OTP.
4. S01.2 sở hữu generic `verified_login_proofs` ledger và session factory transaction; S01.3 chỉ ghi proof qua public RPC sau khi OTP reservation được xác minh, nên không có dependency ngược từ session sang OTP schema.
4. Mỗi request kiểm tra session state, idle/absolute deadline, max-session, account/session epoch và active context.
5. Context switch rotate context-bound session token; route/back luôn re-authorize.

Supabase access/refresh token không lưu trong browser local storage và không đủ để gọi protected application API. Supabase URL/publishable key/Auth SDK không xuất hiện trong browser bundle; mọi Auth call đi qua same-origin server route.

### 6.2 Admin login và step-up

1. Password proof qua Supabase Auth tạo short-lived server-side `auth_pending_flow`.
2. TOTP challenge/verify nâng assurance lên AAL2.
3. Server tạo Admin app session với `mfa_proved_at`.
4. Security-critical action yêu cầu password + TOTP mới nếu proof quá 60 phút và bind exact change-set hash/version.

Admin recovery code do app sinh, chỉ hiển thị một lần, lưu Argon2id hash. Recovery rotate factor/code set, revoke app sessions và tăng recovery/session epoch. Pending-auth artifact TTL 10 phút, single-use, cookie HttpOnly/Secure/SameSite=Lax.

### 6.3 Authorization

- Deny-by-default ở application command/query và PostgreSQL.
- Browser không nhận service-role key và không gọi protected table/RPC trực tiếp.
- Protected read và command đều phải đi qua narrowly scoped database query/command RPC; mỗi RPC nhận app-session proof và tự kiểm tra actor/session/context, authority epoch, subject relation, version/deadline. Cấm ad-hoc service-client `select` trên domain tables. Service role chỉ dùng trong isolated operational adapter đã allowlist.
- RLS chặn `anon/authenticated` khỏi domain tables; chỉ explicit public-safe view nếu thật sự cần.
- Security-definer function cố định `search_path`, schema-qualified object và quyền execute tối thiểu.
- Sanction/disable/leader transfer tăng epoch trong cùng transaction với mutation quyền và revoke session.

## 7. API và concurrency contract

- External style: REST JSON dưới `/api/v1`.
- OpenAPI là contract; request/response schema từ Zod, raw enum không lộ ra UI.
- Reads có cursor pagination/version; mutation bắt buộc `Idempotency-Key` và `expectedVersion` khi object mutable.
- Consequence preview trả `previewId`, `targetVersion`, `changeSetHash`, `expiresAt`; commit chỉ nhận exact preview.
- Server time thắng tại `now >= deadline`.
- Transaction isolation mặc định `READ COMMITTED` cộng row lock/CAS; dùng advisory/serializable lock chỉ cho last-Owner, graph import component hoặc invariant thật sự cần serialize.
- Idempotency record bind actor, context, endpoint, canonical body hash và kết quả; reuse khác body bị reject.

Race tests bắt buộc:

- OTP verify/replay; fourth-login eviction; epoch revoke-vs-mutation
- selection update-vs-freeze
- invitation accept/counter/expiry/proposal pause
- room/participant double-book
- meeting cancel/mode-change/provisioning completion
- leader claim/cancel/expiry và feedback cutoff
- sanction/appeal/last-Owner transitions

## 8. Durable outbox, deadlines và provider workflow

### 8.1 Transactional outbox

Domain transaction ghi state + `outbox_messages` cùng commit. Worker claim bằng `FOR UPDATE SKIP LOCKED`, lease có expiry, generation và retry counter. Success/failure commit qua RPC có expected generation. Retry exponential có jitter và bounded terminal state.

### 8.2 Scheduler

Supabase Cron gọi worker mỗi phút. Một job định kỳ:

- transition deadline đã thắng;
- claim due outbox;
- reconcile stuck lease;
- reconcile Calendar projection trong bounded window;
- tạo reminder/check cleanup.

UI không dựa vào scheduler chạy đúng giây: mọi command/read quan trọng trước tiên áp dụng lazy authoritative deadline transition bằng server time. Cron bảo đảm eventual progression khi không có traffic.

### 8.3 Calendar/Meet adapter

Central organizer:

- operator OAuth authorization dùng scope nhỏ nhất cần chứng minh, ưu tiên `calendar.events.owned`;
- event insert dùng stable app-generated event ID, `sendUpdates=all`, `conferenceDataVersion=1` và unique conference `requestId`;
- conference creation là async; worker poll/reconcile đến `success|failure`;
- database commit `confirmed` chỉ sau khi event/resource đọc lại dùng được;
- update/cancel giữ stable event identity và tăng local generation.

Course OAuth `Testing` token bảy ngày phải được cấp lại ngay trước rehearsal/demo và có pre-demo health check. Institutional mode cần verified/internal app hoặc trường cấp service account/domain-wide delegation; không suy diễn rằng account sinh viên có admin permission.

Delegated fallback chỉ bật khi central spike fail và user profile đã consent. Token delegated lưu AES-256-GCM ciphertext với key version; encryption key ở deployment secret, DB không giữ plaintext. Revoke/departure làm capability unavailable và mở recovery, không silently đổi organizer.

### 8.4 Email adapter

- Supabase Auth bật **Send Email Hook** và tắt SMTP delivery path. Hook verify Standard Webhooks signature, consume exact unexpired `auth_mail_reservation`, chạy destination/purpose/global quota transaction rồi gọi Brevo HTTP API; thiếu/sai/replayed reservation thì không gửi.
- Domain transactional mail chỉ dùng Brevo HTTP API qua outbox với stable idempotency key; course runtime không dùng SMTP.
- Exact egress allowlist course; fixture mặc định disarmed.
- Brevo delivery/bounce signal là mandatory: ưu tiên authenticated webhook và luôn có provider-receipt polling fallback. Webhook verify provider-supported signature/secret theo gate và deduplicate; nếu cả webhook lẫn polling stale, invitation dispatch mới fail-closed.
- Quota threshold 70% cảnh báo, 85% ngừng non-critical reminder, 95% fail-closed dispatch mới; không auto-upgrade.
- Email thất bại không giả là đã gửi; invitation deadline chỉ bắt đầu sau successful dispatch.

## 9. Import và external URL boundary

### 9.1 CSV/XLSX

- Chỉ `.csv` và `.xlsx`; không `.xls`.
- Parse trong bounded server operation, không lưu file bytes sau job.
- CSV dùng streaming parser; XLSX đọc một visible worksheet/range.
- Reject formula/DDE, macro/VBA, OLE/embed, external connection, unsupported OOXML và mọi PRD limit.
- Normalize header theo versioned template; preview không commit.
- Commit per independent conflict component, transaction/idempotency riêng.

### 9.2 Drive proposal/evidence URL

- Chỉ validate/canonicalize syntax; không fetch Drive/file bytes.
- Không tuyên bố permission đã được xác minh.
- Encrypt/protect canonical URL; general logs/audit chỉ giữ host/type/reference ID, không query/token/full path.
- Open/copy chỉ qua authorized action và UI warning.

## 10. Frontend architecture

- Route groups theo Public/Leader/Professional/Admin; server layout resolve active context.
- Page reads qua application query handlers; client components chỉ cho interaction dày như matrix/table/dialog.
- Slot editor lưu selection-set server-side theo batch ≤100 ops/32KB; list/matrix virtualize nhưng không cắt business choices.
- Local design system hiện thực token/pair/state trong DESIGN; không fork shadcn component mà không ghi lý do.
- Form dùng React Hook Form hoặc framework-native form state sau scaffold spike; Zod boundary là bắt buộc, lựa chọn form helper là reversible.
- Vietnamese copy map từ stable application error code; provider/raw enum không render.
- Desktop ≥1366×768; 200% zoom reflow theo DESIGN, không phone QA.

## 11. Security và privacy

- HTTPS only; Secure/HttpOnly/SameSite cookie; HSTS trên production deployment.
- CSP deny-by-default; không inline script tùy ý; Google/Brevo endpoint allowlist ở server egress.
- Origin/CSRF validation cho mutation cookie-authenticated.
- Rate limit OTP, login, report, invitation, import, URL-open và Admin mutation theo account/IP/risk.
- Password hashing/factor secret do Supabase Auth; app recovery code dùng Argon2id.
- Central Google refresh token ở deployment secret; delegated token encrypted per record.
- Service-role, Brevo, Google secrets chỉ ở Vercel/Supabase secret store; không vào repository/client bundle/log.
- Audit writer append-only; audit read/export tự tạo audit event và purpose.
- Retention/cleanup job theo PRD; tombstone giữ typed anchor, không giữ URL/content bị xóa.
- Course arbitrary Drive links là accepted demo risk. Institutional production bị chặn tới khi trường có secure proposal/evidence channel, malware policy, DPA và retention approval.

## 12. Observability và operations

- Mọi request/job có `correlation_id`; mutation có `idempotency_id`.
- Structured logs chỉ dùng safe IDs, code, latency, result; redact email/URL/token/content.
- Dashboard operator: due/stuck outbox, provider health, quota, OAuth expiry, Calendar drift, email bounce, cleanup backlog, Supabase pause risk.
- Safe support code map tới internal correlation ID.
- Runbooks:
  - `calendar-token-expired`
  - `meet-provisioning-recovery`
  - `smtp-quota-or-delivery-failure`
  - `supabase-resume-and-pre-demo-warmup`
  - `sole-owner-recovery`
  - `course-egress-arm-disarm`
  - `cleanup-after-demo`

## 13. Testing strategy

| Layer | Evidence |
|---|---|
| Pure policy/ranking | Vitest deterministic fixtures/property cases |
| DB invariant/RPC | pgTAP + concurrent integration tests |
| API auth/permission | Route-handler tests với real local Supabase |
| Component/accessibility | Testing Library + axe; keyboard state tests |
| End-to-end | Playwright role journeys trên seeded cohort |
| Provider contract | fake adapter mặc định; exact-account Google/Brevo live smoke có allowlist |
| Visual/performance | screenshots theo DESIGN; pinned Lighthouse profile |
| AT | Windows 11 + NVDA + Chrome transcript/checklist |

Test time dùng controllable test clock chỉ trong isolated test/fixture runtime; production luôn dùng database/server time. Fixture chạy logic thật nhưng egress disarmed trừ exact allowlist.

## 14. Deployment và environment

Environments:

1. `local`: Supabase CLI local, Mailpit/fake provider, Google fake.
2. `preview`: không có hosted preview trong course BOM; pull request chỉ build/test local/CI với fake provider. Vercel preview phải fail build nếu không có một project riêng và `EGRESS_DISARMED=true`.
3. `course`: Vercel Hobby + one Supabase Free project + Brevo Free + Google test OAuth; exact allowlist.

Required placeholders:

```text
NEXT_PUBLIC_APP_URL
SUPABASE_URL
SUPABASE_PUBLISHABLE_KEY_SERVER
SUPABASE_SERVICE_ROLE_KEY
SUPABASE_AUTH_EMAIL_HOOK_SECRET
APP_SESSION_PEPPER
DELEGATED_TOKEN_ENCRYPTION_KEY_V1
BREVO_API_KEY
BREVO_WEBHOOK_SECRET
TRANSACTIONAL_FROM_EMAIL
GOOGLE_OAUTH_CLIENT_ID
GOOGLE_OAUTH_CLIENT_SECRET
GOOGLE_ORGANIZER_REFRESH_TOKEN
GOOGLE_ORGANIZER_EMAIL
COURSE_EGRESS_ALLOWLIST
```

Không artifact nào được ghi rằng các secret này đã tồn tại. Provisioning chỉ tiếp tục sau smoke checklist.

Deployment gate:

- migrations + pgTAP pass;
- bootstrap Owner one-time pass và bootstrap path bị khóa;
- egress mặc định disarmed;
- quota/BOM snapshot đạt;
- Google central organizer or room capability đạt ít nhất một live resource path;
- email OTP + lifecycle mail smoke tới allowlisted mail đạt;
- cleanup command và restore-from-seed rehearsal đạt.

## 15. ADR summary

### ADR-001 — Modular monolith Next.js

- Chọn: Next.js full-stack, vertical module slices.
- Bỏ: tách NestJS API + React frontend vì tăng deployment/repository/context switching trong khóa học hai ngày.
- Revisit: chỉ khi trường tách ownership/team hoặc có NFR khiến runtime độc lập thật sự cần.

### ADR-002 — Supabase PostgreSQL/Auth/Cron

- Chọn: một free project, SQL migration/RPC và Edge worker.
- Bỏ: Firebase vì transaction/relational constraint phức tạp; self-host vì không có ngân sách vận hành.
- Trade-off: pause/free limits/no SLA; pre-demo warmup và institutional gate bắt buộc.

### ADR-003 — Auth proof + application session gateway

- Chọn: adapter identity-proof phía server (Supabase Auth ở production, fake/Mailpit chỉ cho course demo) xác minh OTP/password/TOTP; opaque app session enforce role/context/timeouts/epochs. Adapter fake tạo server-only verified-proof TTL 10 phút trước khi phát session.
- Bỏ: dựa hoàn toàn vào Supabase Free session controls vì không đủ các invariant đã chốt.
- Trade-off: thêm session table/gateway nhưng mọi protected access có một enforcement point.

### ADR-004 — Durable outbox + Supabase Cron worker

- Chọn: transaction outbox, minute worker, lazy deadline transition.
- Bỏ: inline provider call và Vercel Hobby Cron.
- Trade-off: eventual confirmation nhưng không tạo ghost meeting/email.

### ADR-005 — Central Google organizer ưu tiên

- Chọn: exact school account OAuth spike; delegated OAuth conditional fallback.
- Bỏ: một public reusable Meet link và service account giả định có quyền.
- Trade-off: test OAuth token bảy ngày và verification/handoff gate.

### ADR-006 — Brevo provisional email

- Chọn: Brevo Free HTTP API cho Supabase Send Email Hook và domain outbox nếu verified-sender smoke đạt.
- Bỏ: Supabase built-in SMTP làm primary vì recipient/rate restriction.
- Trade-off: sender-domain deliverability chưa đạt production; fail-closed và institutional transactional-email gate.

### ADR-007 — External proposal URL, không upload

- Chọn: immutable Drive URL declaration, không fetch.
- Bỏ: app upload/storage/virus scan trong course.
- Trade-off: permission/malware risk chuyển thành warning + institutional blocker.

### ADR-008 — Geki 0.1 provisioning metadata cho Next.js full-stack

- Chọn: machine contract khai `frontend.surface=fullstack`, `frontend.framework=Next.js App Router` và không chọn backend execution module riêng; runtime ứng dụng thật vẫn là Node.js/Next.js modular monolith như ADR-001.
- Database machine metadata dùng `orm=none` thay cho JSON `null` để diễn đạt chính xác “không ORM” trong validator Geki 0.1.
- Bỏ: khai Node backend module vì Geki 0.1 chỉ hỗ trợ NestJS cho enum đó; đổi ứng dụng sang NestJS chỉ để thỏa provisioning sẽ phá mục tiêu hai ngày và tăng deployment không cần thiết.
- Hệ quả: sync chỉ chọn execution-loop, testing, GitHub CI, frontend và PostgreSQL modules; Next.js Route Handlers/Supabase adapters vẫn do Architecture và Story Contracts điều khiển.
- Revisit: khi Geki bổ sung native Next.js full-stack backend module; thay metadata provisioning không được tự đổi stack runtime.

## 16. Integration spikes và stop conditions

### GATE-CAL-01 — Central Calendar/Meet

Với `tamnmse184234@fpt.edu.vn` và Google Cloud test project:

1. OAuth consent với scope tối thiểu.
2. Insert event có deterministic ID, external attendee, `sendUpdates=all`.
3. Tạo unique Meet bằng `conferenceDataVersion=1`.
4. Poll đến success, update time, cancel, verify attendee delivery.
5. Revoke/re-consent, duplicate retry và low-quota failure.
6. Xóa toàn bộ resource test.

PASS chỉ khi API—not manual UI—hoàn tất toàn chu kỳ. UI test trước đó chỉ chứng minh account có thể tạo Meet thủ công.

### GATE-MAIL-01 — Free mail

1. Verify school sender trong Brevo.
2. Cấu hình Supabase Send Email Hook, server-only OTP route và reservation-consumption contract; SMTP path không được dùng.
3. Gửi ordinary OTP, Admin recovery, meeting create/update/cancel tới exact allowlisted FPT + Gmail test addresses.
4. Đo delivery/bounce/latency, verify quota/error behavior và cleanup test contact/log phù hợp.

Nếu Brevo không activate/deliver:

- không đổi sang paid service;
- thử Supabase built-in SMTP chỉ cho bounded project-team smoke;
- course demo chuyển authentication/provider mail sang allowlisted prepared accounts/in-app fixture nhưng phải hiển thị capability degraded;
- production vẫn BLOCKED.

### GATE-BOM-01 — Zero-cost rehearsal

Ghi exact account owner/plan/quota, bounded cohort/message/calendar volume, 30% retry margin, alerts, idle behavior và cleanup. Bất kỳ provider đòi card/paid upgrade hoặc không có hard bounded free behavior thì capability fail-closed.

## 17. Hardening contract sau Architecture review

Phần này là binding clarification cho các section trên.

### 17.1 Protected database boundary

- Mỗi query/command RPC nhận `app_session_token_hash` hoặc opaque proof đã resolve server-side, active context và object ID; DB tự validate session còn hiệu lực, authority epoch và relationship.
- Query RPC trả projection DTO tối thiểu; không trả raw row rồi lọc ở Node.
- Service-role raw table access chỉ tồn tại trong migration, worker claim và provider-adapter transition được liệt kê trong allowlist; không dùng ở page/API query handler.
- Contract test cho mỗi query có positive owner/relationship case và negative other-group, other-profile, wrong-context, expired-session, revoked-epoch cases.

### 17.2 Shared authoritative clock

- Production RPC chỉ gọi `app.authoritative_now()`; function này trả database clock và production roles không có quyền truyền/override thời gian.
- Node `Clock` chỉ dùng để render/countdown; command boundary dùng instant do cùng DB transaction trả về.
- Local Supabase test có schema riêng `test_clock`, chỉ test role được execute. Production migration/deploy gate assert schema/role/setting này không tồn tại.
- Boundary test đặt clock qua test-only wrapper, chạy app + RPC trên cùng instant và chứng minh client-supplied `now` bị bỏ qua.

### 17.3 Constraint và lock matrix

Lock order chuẩn: `account → context/subject → group/profile → request/invitation → meeting → resource → outbox`. RPC không được đảo thứ tự.

| Invariant | Database owner |
|---|---|
| đúng một active Leader/group | partial unique index + group row lock khi transfer/import |
| tối đa một active invitation/request | partial unique index trên active phase + request row lock |
| một pending Leader transfer/group | partial unique index + transfer version CAS |
| một appeal/sanction version | unique constraint; one final decision unique |
| một feedback/meeting-side/version | unique constraint + feedback version CAS |
| tối đa ba ordinary sessions | account row lock; insert + deterministic oldest eviction trong một transaction |
| selection set mutable/freeze | selection-set row lock + state/version/hash CAS |
| room/participant overlap | GiST exclusion constraint trên `tstzrange` |
| một meeting lineage/final invitation | unique invitation lineage key + invitation row lock |
| last Owner | global advisory lock + current Owner count recheck trong transaction |

Mọi constraint map tới stable conflict code và race test.

### 17.4 API idempotency reservation

- Unique key: `(actor_account_id, active_context_id, route_id, idempotency_key)`.
- Request đầu atomically insert `in_progress` cùng canonical body hash và execution ID trước mutation; local domain mutation và completed result commit cùng transaction.
- Async command commit stable operation/result reference; duplicate cùng body nhận `202 in-progress` hoặc exact completed response, khác body nhận conflict.
- Abandoned execution có lease/version; chỉ recovery RPC được takeover sau lease expiry.
- Retention tối thiểu 30 ngày; security/authority/provider side-effect mutation giữ 180 ngày. Payload lớn không copy, chỉ giữ canonical response nhỏ hoặc stable result reference.

### 17.5 Provider causal ordering và adapter contract

Mỗi external resource có `operation_sequence`. Chỉ operation kế tiếp, không superseded và có predecessor thành công/đã compensate mới claim được. Trước provider call, worker re-read meeting/resource state + generation; sau call dùng provider ETag/revision nếu có. Late side effect tạo orphan-compensation bắt buộc.

Common adapter result:

```text
accepted | pending | succeeded | retryable-failure |
terminal-failure | quota-blocked | auth-blocked | ambiguous
```

Mỗi Google/Brevo mapping quy định provider code, `Retry-After`, read-after-write/reconciliation, retry budget và operator action. Fake adapter phải inject deterministic: timeout-after-commit, duplicate ID, late webhook, revoked credential, quota, out-of-order callback. Cùng contract suite chạy fake và live allowlisted subset.

### 17.6 Email delivery ledger và deadline

- Domain mail state: `reserved → dispatching → accepted → delivered|bounced` và `ambiguous|terminal-failure`.
- Brevo HTTP API acceptance — không phải open/read — bắt đầu invitation deadline. Bounce/terminal delivery sau đó atomically void invitation như pre-delivery/system failure, không tạo candidate liability/cooldown.
- Timeout không chứng minh acceptance chuyển `ambiguous`; không blind retry. Worker poll/provider-log reconcile, sau tối đa 6 giờ chuyển Admin resolution. Nếu vẫn không chứng minh, dispatch fail-closed, invitation không bắt đầu/được void và group trở lại selection; link trong mail muộn không có authority.
- Replay chỉ sau capability health check và dùng cùng provider idempotency key khi provider window còn hiệu lực; ngoài window tạo superseding message generation có audit.

### 17.7 Worker authentication, fairness và dead letters

Cron invocation:

- secret 256-bit lưu Supabase Vault và Edge Function secret;
- request có timestamp, nonce và HMAC-SHA256 bind method/path/body;
- Edge reject lệch quá 2 phút, nonce replay, wrong signature/audience;
- DB worker-invocation lease ngăn overlap; anonymous/publishable-key-only không có quyền;
- rotation giữ tối đa hai key version trong bounded overlap và được audit.

Dispatcher một function nhưng nhiều task kind, round-robin:

| Kind | Max/run |
|---|---:|
| deadline transitions | 100 |
| email outbox | 20 |
| Calendar outbox | 20 |
| lease recovery | 20 |
| reconciliation | 20 |
| reminders | 50 |
| cleanup | 25 |

Hard budget: 45 giây wall time, 2 giây CPU, 220 MB memory, tối đa 2 concurrent calls/provider. Mỗi kind có cursor/lease riêng; một kind fail không rollback kind khác. Nếu budget hết, persist continuation cho tick sau. Backlog critical khi oldest due >5 phút hoặc cần >5 ticks theo drain estimate.

Terminal outbox vào dead-letter projection với typed reason. Audited Admin actions: `replay`, `supersede`, `acknowledge`; replay tăng generation/attempt nhưng giữ causation/idempotency lineage. Poison, credential-restored, duplicate replay và retention đều có tests.

### 17.8 Operation envelope và observability

Mọi request, domain event, outbox, attempt, webhook, reconciliation, compensation và replacement mang:

```text
correlation_id, causation_id, operation_id, idempotency_id,
generation, attempt, safe_subject_id, safe_resource_id
```

Retry giữ correlation, tạo operation child mới; replacement meeting giữ causation tới meeting gốc.

| Signal | Warning | Critical | Action |
|---|---:|---:|---|
| scheduler lateness | >2 phút | >5 phút | in-app incident + worker runbook |
| oldest deadline/outbox due | >2 phút | >5 phút | admission throttle + incident |
| stuck lease | 1 lease quá TTL | ≥3 hoặc lặp 3 lần | recover/poison |
| provisioning age | >2 phút | retry exhausted | recovery queue |
| Calendar drift | 1 unresolved >5 phút | access-bearing drift | fence meeting |
| email quota | 70% | 85% throttle / 95% dispatch stop | preserve Auth reserve |
| OAuth expiry | <48 giờ | <12 giờ | re-consent gate |
| cleanup lateness | >6 giờ | >24 giờ | cleanup runbook |
| telemetry freshness | >2 ticks | >5 ticks | health status unknown/fail-closed |

Signal source query, window, fixture exclusion, last-computed time và runbook được version hóa. Alert chính là Admin in-app incident; critical email chỉ gửi khi quota còn reserve. Fixture có thể trip/clear từng alert.

### 17.9 Rate limiting và privacy

- PostgreSQL atomic token/sliding buckets, không process-local counter.
- Keys kết hợp account/destination/purpose và HMAC-pseudonymized trusted platform IP; không dùng IP-only để đình chỉ account.
- Raw forwarding headers không được tin. Adapter chỉ nhận platform-derived client address; unknown address dùng bucket bảo thủ theo account/destination.
- Limiter bucket/IP pseudonym giữ 24 giờ rồi xóa; security aggregate không IP giữ 30 ngày. Shared NAT dùng broad IP ceiling cao + account/destination ceiling thấp để giảm false positive.
- Limiter unavailable: OTP/provider egress fail-closed; authenticated low-risk read có thể tiếp tục, mutation nhạy cảm fail-closed.

### 17.10 Recipient delta và access containment

Roster remove, account disable hoặc wrong recipient sau disclosure mở security workflow:

1. remove attendee và gửi Calendar update/cancel;
2. nếu provider không chứng minh access revoked, fence resource;
3. recreate conference/event với link mới, chỉ gửi exact current participant snapshot;
4. old event/link đi vào cleanup/incident và meeting chỉ trở lại `confirmed` khi containment proof đạt;
5. UI nói rõ residual provider limitation, không tuyên bố link cũ đã vô hiệu nếu không chứng minh.

Residual possession của wrong-recipient Meet URL **không** được chấp nhận như trạng thái confirmed course.

### 17.11 Owner bootstrap và recovery trust root

- `COURSE_OPERATOR_EMAIL` là exact human sở hữu course Supabase/Vercel deployment accounts, được ghi trong private deployment inventory; institutional handoff phải thay bằng người do trường chỉ định.
- Operator tạo offline 256-bit one-time capability; DB chỉ lưu hash, target email, purpose, expiry 30 phút, execution ID và `consumed_at`.
- First bootstrap chỉ khi Owner count = 0, exact mailbox OTP proof đạt, capability hợp lệ và transaction giữ global Owner lock. Sau đó user đặt password/TOTP/recovery codes.
- Sole-Owner recovery capability chỉ được mint bằng local operator command đã authenticate tới provider project; không có public Admin endpoint để mint.
- Consume, factor rotation, epoch increase, session revoke và immutable audit commit atomically. Replay, concurrent claim, wrong identity, expiry và last-Owner cases bắt buộc test.

### 17.12 Audit, retention và cleanup CAS

DB roles tách:

- `audit_writer`: insert only, không update/delete/select nội dung nhạy cảm;
- `audit_reader`: purpose-bound RPC, mỗi read/export tự audit;
- `retention_executor`: chỉ execute versioned cleanup RPC sau Owner step-up/operator job, không arbitrary SQL delete.

`retention_targets` có `anchor_type`, `anchor_at`, `retention_version`, `hold_reason/version`, `cleanup_state`, `execution_id`. Cleanup claim CAS trên lifecycle + retention version; reopen/appeal/supersession tăng version trước delete. Tombstone chỉ giữ typed ID/hash không đảo ngược, class, timestamps và purge execution; không raw email/URL/content.

Course defaults theo PRD:

- Calendar/Meet resource: cleanup ≤24 giờ sau live demo.
- Fixture: 7 ngày sau final evaluation.
- Proposal URL: xóa sau access window.
- Evidence URL: chỉ sau final appeal eligibility + mọi appeal terminal +30 ngày.
- Domain/audit/correction anchors: 180 ngày.

Provider copies theo provider capability; residual retention được ghi trong incident/handoff. Exceptional export/purge cần Owner step-up, reason, preview và purge-ledger event.

### 17.13 Delegated OAuth encryption

Envelope:

```text
version, algorithm=AES-256-GCM, key_id, random_96bit_nonce,
ciphertext, auth_tag
```

AAD bind `account_id|profile_id|provider|credential_id|key_id`. Chỉ adapter boundary decrypt. Rotation decrypt-old/encrypt-new có execution ledger; old key giữ tới khi mọi row migrated/verified rồi retire. Unknown key/tamper/record swap làm capability `auth-blocked`, không thử đoán/fallback plaintext.

### 17.14 Import merge, limits và deployed spike

- Conflict components được sắp deterministic; component chạm cùng group luôn serialize dưới group revision lock.
- Sau mỗi component commit, remaining component rebase/revalidate trên revision mới. Job ledger giữ component hash/result; retry skip exact committed component.
- Limits: CSV 2 MB; XLSX 5 MB compressed/25 MB expanded; ≤1.000 archive entries; compression ratio ≤20:1; 2.000 rows, 50 columns, 100.000 cells, 10.000 chars/cell; parser ≤8 giây trong product hard limit 10 giây; measured peak memory <256 MB.
- Archive metadata được inspect trước expansion; abort không tạo committable preview.
- Deployed Vercel Hobby spike dùng maximum valid và malicious/pathological fixtures. CSV-only không thay thế outcome đã chốt; nếu XLSX fail, Architecture/Story phải đổi bounded parsing approach trong free envelope trước readiness.

### 17.15 Migration compatibility và course data preservation

- Trước shared rehearsal đầu tiên, data có thể reset từ deterministic seed.
- Từ shared rehearsal/demo trở đi, mutable data/audit phải được giữ.
- Deploy schema theo `expand → resumable backfill → switch compatible web/worker → contract`.
- Mỗi migration ghi transactional/resumable class, compatibility window và forward-fix. Backfill có progress ledger/idempotency.
- Trước migration shared environment: pause/drain incompatible worker, `pg_dump` verified snapshot ra encrypted local operator storage, test restore, rồi migrate.
- Roll back code chỉ khi schema còn backward-compatible; nếu data mutation đã commit thì forward-fix, không destructive reset.

### 17.16 Physical delivery slices

Không tạo toàn bộ table trước. Table/function chỉ được thêm khi một ready Story sở hữu invariant:

1. **Slice A:** identity/context + seeded one group/one professional + course session.
2. **Slice B:** request/selection-set → ranked candidate → invitation response.
3. **Slice C:** room resource first, sau đó Calendar/Meet adapter khi gate pass.
4. **Slice D:** meeting end → one-sided feedback/note.
5. **Slice E:** roster/import/transfer.
6. **Slice F:** report/sanction/appeal/dashboard.
7. **Slice G:** provider recovery, wrong-recipient containment, cleanup và full fixture.

Một append-only event/version table có thể phục vụ slice đầu nếu forward-migratable; không scaffold table không có Story/test.

### 17.17 Edge runtime reproducibility

- Pin Supabase CLI, Edge runtime image/toolchain, Deno import map/lockfile.
- `packages/contracts` chỉ dùng Web/standard APIs hỗ trợ cả Node và Deno; CI cấm Node-only import trong worker graph.
- CI chạy `supabase functions serve` entrypoint/contract tests, bundle-size check và local Cron→worker authenticated smoke.
- Worker giữ mỏng: claim → adapter → versioned commit.

### 17.18 Course capacity và mail reserve

Default **live-egress** rehearsal bound (fixture không egress có thể lớn hơn):

- 20 exact allowlisted recipient mailboxes;
- 4 groups, 8 professional profiles;
- tối đa 8 live meetings/ngày;
- tối đa 2 full rehearsals/ngày.

Hai rehearsal phải cách nhau ít nhất 2 giờ. Mỗi rolling hour tối đa 20 account bắt đầu login và 30 Auth email issues gồm resend/recovery; app ngừng issue trước khi chạm provider/Auth cap. Daily 80 Auth reserve không thay thế hourly gate.

Worst-case daily mail budget:

- 80 reserved cho OTP/Admin recovery;
- 120 cho invitation/meeting lifecycle;
- 10 critical operator alerts;
- tổng hard admission 210, giữ 30% dưới Brevo 300/day.

App admission ghi conservative send reservation trước khi gọi Supabase Auth/Brevo. Supabase Send Email Hook phải atomically consume exact nonce từ allowlisted `redirect_to`; direct `/otp` call không có reservation, sai purpose/destination hoặc replay đều trả generic failure và không gọi Brevo. Usage ledger reconcile Brevo account statistics; ambiguous send vẫn tính quota. Khi Auth reserve còn 20, non-critical mail dừng. Prepared already-authenticated demo sessions có thể giữ buổi demo khi provider outage, nhưng gate chỉ PASS nếu OTP/recovery smoke thực sự đạt trước đó và UI hiển thị degraded capability.

Build test scan client chunks/source maps để chứng minh không có Supabase project URL/publishable key/Auth SDK. Security integration test gọi trực tiếp hosted Auth endpoint bằng missing/invalid reservation và chứng minh Send Email Hook không phát provider request/quota consumption ngoài rejected-attempt audit.

Edge invocation estimate: 1.440 cron calls/ngày, dưới 45.000/tháng; cộng live/provider traffic vẫn giữ >30% margin so với 500.000. Database/storage/egress được đo bằng rehearsal snapshot; unknown provider limit coi là zero đến khi gate pass.

### 17.19 Provider result semantics

- Calendar: deterministic ID conflict → read/reconcile; OAuth/scope error → `auth-blocked`; quota → honor `Retry-After`; Meet `pending` poll bounded; unknown completion → read event by ID trước retry.
- Brevo API: idempotency key + provider receipt; accepted starts deadline; mandatory authenticated webhook hoặc receipt poll ghi `delivered|bounced`; bounce voids without candidate liability; ambiguous holds/manual as 17.6. Webhook/poll freshness quá 5 phút chuyển mail capability unknown và chặn invitation dispatch mới.
- Supabase Auth Hook: exact reservation nonce + signed hook + shared ledger; Auth email acceptance không liên quan invitation deadline.
- Provider gate lưu executable error map/version và live evidence.

## 18. Review integration decisions

- **Accepted:** mọi high-confidence finding về read authorization, worker auth/fairness, causal provider ordering, idempotency, constraints, cleanup, observability, runtime pinning, import bounds và adapter contracts.
- **Accepted technical defaults:** ambiguous email giữ để reconcile/manual thay vì blind duplicate; import component serialize theo group; shared rehearsal data được preserve; rate-limit IP pseudonym 24 giờ; wrong-recipient Meet resource phải recreate; course không có hosted preview.
- **Deferred only to institutional handoff:** named school recovery authority, authenticated sending domain, verified/internal Google OAuth và production SLA/privacy approval.
- Không finding nào yêu cầu đổi product goal, primary user, zero-cost constraint hoặc full planned scope.

## 19. Open questions

Không còn quyết định architecture nội bộ course-blocking. Ba integration gate trên phải có evidence trước Story provider/deployment tương ứng được ready. Các vấn đề institutional production — verified OAuth, trường cấp organizer/service account, authenticated sending domain, privacy/security approval và paid/SLA posture — cố ý để ngoài course completion gate.
