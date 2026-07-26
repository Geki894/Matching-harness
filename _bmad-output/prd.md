# Mentor Booking — Product Requirements Document

## 0. Siêu dữ liệu

- Trạng thái: đã phản biện và ổn định cho EXPERIENCE/DESIGN/Architecture
- Sản phẩm: `Mentor Booking`
- Bản phát hành: Course Demo
- Ngôn ngữ UI: tiếng Việt, định dạng `vi-VN`
- Múi giờ hiển thị: `Asia/Ho_Chi_Minh`
- Artifact đầu vào:
  - [`product-brief.md`](product-brief.md)
  - [`brd.md`](brd.md)
- Artifact đầu ra:
  - [`EXPERIENCE.md`](EXPERIENCE.md)
  - [`DESIGN.md`](DESIGN.md)
  - [`architecture.md`](architecture.md)
  - `epics/` và `stories/`

## 1. Mục tiêu sản phẩm

Mentor Booking giúp một nhóm sinh viên/nhóm khởi nghiệp:

1. Khai báo dự án và nhu cầu tìm mentor hoặc nhà đầu tư.
2. Nhận danh sách ứng viên đủ điều kiện, có lý do phù hợp.
3. Mời tuần tự một ứng viên, thương lượng slot và để phía cung cấp chọn hình thức.
4. Chỉ xác nhận cuộc họp khi Meet/Calendar hoặc phòng dùng được đã được cấp.
5. Ghi nhận kết quả, feedback, note, báo cáo và lịch sử xử lý sau cuộc họp.

Sản phẩm đồng thời cho phép nhà trường quản lý hồ sơ, roster, phòng, lịch, sự cố, mức độ phản hồi và chế tài mà không tự động kết luận người dùng vi phạm.

## 2. Tín hiệu thành công

### 2.1 Cổng demo luồng chính

- Admin import và kích hoạt được một group cùng một mentor/investor.
- Người dùng đăng nhập bằng cơ chế thật của đúng vai trò.
- Leader tạo request có proposal declaration, mode và slot hợp lệ.
- Kết quả matching có fit explanation và ghi nhận relevance feedback.
- Candidate chấp nhận hoặc counter-propose; hệ thống khóa đúng slot + mode.
- Ít nhất một resource path thật hoạt động: Calendar/Meet nếu gate pass, hoặc phòng.
- Logistics xuất hiện đúng cho leader, candidate và roster recipients.

### 2.2 Cổng bản khóa học hoàn chỉnh

- Các luồng role approval, leader transfer, waitlist/cooldown, proposal problem, cancellation/mode change, feedback/note, sanction/appeal và recovery có logic thật.
- State cần chờ lâu có thể bắt đầu từ fixture do Deployment Operator seed, nhưng action, authorization, validation, transition và audit sau đó phải là logic thật.
- Landing và dashboard đạt yêu cầu UX desktop/laptop.
- Không có paid dependency, hidden role switch hoặc fixture control trong Admin UI.

## 3. Người dùng và ranh giới quyền

| Actor | Authority chính | Không được phép |
|---|---|---|
| Leader | Thao tác thay `group_id`, roster proposal, request, invitation selection, cancellation, group feedback/note/report | Không tự duyệt roster/role, không đại diện hai active groups, không match với chính profile cùng human account |
| Roster member | Nhận logistics theo roster snapshot | Không có group application authority |
| Mentor | Quản lý mentor profile, invitation mentor, chọn slot/mode, meeting và feedback/note/report của mình | Không có investor authority nếu investor profile chưa active |
| Investor | Tương tự mentor theo investor profile | Không có mentor authority nếu mentor profile chưa active |
| Admin | Vận hành, import, approve, room/schedule, support, case/sanction/appeal | Không quản lý Owner/Admin identity, không tự approve professional profile của mình |
| Owner | Toàn bộ Admin capability và authority bảo mật/organizer/Admin identity | Không được làm hệ thống mất Owner khả dụng cuối cùng |
| Deployment Operator | Bootstrap, sole-Owner recovery, fixture/egress/cleanup qua deployment command | Không phải product persona thông thường; không có bypass tái sử dụng |
| Course evaluator | Quan sát demo và bằng chứng Harness | Không nhận product authority |

Mọi mutation phải authorize bằng `account + entry_point + assurance + active_context + relationship + object_scope + authority/access_epoch`.

## 4. Phạm vi

### 4.1 Trong phạm vi

- Landing tiếng Việt, FPT-inspired nhưng không dùng logo FPT
- Ordinary email OTP; Admin password + TOTP
- Owner/Admin bootstrap, invitation, recovery và session
- CSV/XLSX group/professional import
- Group roster, leader claim/transfer và soft dissolution
- Mentor/investor registration, approval, reject/reopen/revoke
- Request, proposal Drive link declaration, matching, relevance feedback
- Invitation, counter-proposal, waitlist, cooldown và opt-out
- Online/room provisioning, recovery, cancellation và mode change
- In-app/email/Calendar notification
- Feedback, outcome dispute, meeting note
- Report, sanction, sanctioned-session và appeal
- Role dashboards, Admin queues, audit và course fixtures

### 4.2 Ngoài phạm vi

- Mobile app, phone layout và phone QA
- Video-call infrastructure riêng
- Google Sign-In làm phương thức đăng nhập
- Đổi email chính hoặc link nhiều identity/login method
- Upload/proxy/scan file proposal/evidence
- Payment, equity, contract, investment execution, CRM
- Recording/transcript/Meet artifact management
- Production handoff khi chưa qua institutional gates

## 5. Yêu cầu chức năng

### 5.1 Authentication và session

- `FR-AUTH-01`: Ordinary entry nhận email rồi OTP mới; không dùng mật khẩu.
- `FR-AUTH-02`: Pre-auth response không được làm lộ account, role, sanction hoặc activation state.
- `FR-AUTH-03`: OTP phải random mật mã, purpose/account-bound, protected at rest, TTL 10 phút, atomically single-use, tối đa 5 lần verify, resend tối thiểu 60 giây và tối đa 5 lần issue trong rolling 60 phút cho cùng purpose/account; OTP mới vô hiệu OTP cũ.
- `FR-AUTH-04`: Ordinary session có idle timeout 24 giờ, absolute lifetime 7 ngày và tối đa 3 session/account.
- `FR-AUTH-05`: Login thứ tư atomically revoke ordinary session cũ nhất theo server issuance time.
- `FR-AUTH-06`: Logout thu hồi session hiện tại; `Đăng xuất tất cả thiết bị` tăng session epoch và thu hồi toàn bộ.
- `FR-AUTH-07`: Leader transfer, role revoke, sanction, disablement và authority/access epoch change phải thắng concurrent mutation/login cũ.
- `FR-AUTH-08`: Account đa context phải chọn context rõ ràng; ordinary session không bao giờ có Admin authority.
- `FR-AUTH-09`: Admin entry dùng email + password + TOTP; Admin session idle 60 phút, absolute 8 giờ và không có cảnh báo trước expiry.
- `FR-AUTH-10`: Security-critical Admin action yêu cầu password+TOTP step-up nếu full MFA proof cũ hơn 60 phút.
- `FR-AUTH-11`: First Owner chỉ được tạo qua one-time deployment bootstrap; race/replay không cấp authority.
- `FR-AUTH-12`: Admin activation chỉ hoàn tất sau password, TOTP proof, one-time recovery-code issuance và acknowledgement.
- `FR-AUTH-13`: Owner grant/transfer có deadline 24 giờ, fresh MFA, serialized last-owner invariant và session/epoch revocation.
- `FR-AUTH-14`: Privileged recovery atomically rotate factor/code set, revoke session và tăng recovery epoch.
- `FR-AUTH-15`: Mất TOTP cần current password + unused recovery code; quên password cần mailbox OTP + current TOTP hoặc unused recovery code.
- `FR-AUTH-16`: Mất toàn bộ factor của sole Owner dùng one-time Deployment Operator ceremony gắn target account/recovery epoch, execution ID, expiry, reason và audit; ceremony chỉ mở bounded re-enrollment, không cấp authority trực tiếp.

### 5.2 Group, roster và import

- `FR-GRP-01`: `group_id` bất biến; active group có tối thiểu 2 active members và đúng 1 active leader.
- `FR-GRP-02`: `group_code` sửa được bởi Admin qua preview/audit; mã cũ không tái sử dụng.
- `FR-GRP-03`: Cung cấp template CSV canonical và template XLSX có version.
- `FR-GRP-04`: Import bắt buộc chọn rõ `snapshot` hoặc `delta`; không infer mode.
- `FR-GRP-05`: Snapshot chỉ deactive omission trong declared group scope khi toàn scope validate.
- `FR-GRP-06`: Delta chỉ thực hiện `add`, `update`, `deactivate` explicit.
- `FR-GRP-07`: Admin import chính thức được confirm sau preview; leader submission chỉ là proposal chờ Admin.
- `FR-GRP-08`: Multi-group partial success chỉ theo independent conflict component; một component commit atomic/idempotent.
- `FR-GRP-09`: CSV/XLSX parser phải bounded và từ chối formula/DDE, macro/VBA, OLE/embed, external connections và OOXML ngoài allowlist.
- `FR-GRP-09A`: Course defaults: CSV tối đa 2 MB; XLSX tối đa 5 MB compressed/25 MB decompressed; một visible worksheet/range; tối đa 2.000 rows, 50 columns, 100.000 parsed cells, 10.000 characters/cell và 10 giây parsing. Architecture chỉ được siết chặt hoặc điều chỉnh trong cùng free-tier capacity bằng recorded config và boundary tests.
- `FR-GRP-10`: Preview bind source hash, parser/schema version, base roster revision, graph hash và expiry.
- `FR-GRP-11`: Leader claim dùng OTP đúng approved roster email; student ID không phải secret.
- `FR-GRP-12`: Leader transfer có claim window 48 giờ và không cho hai leader đồng thời.
- `FR-GRP-13`: Claim thành công atomically revoke leader cũ, activate leader mới và tăng authority epoch; group work vẫn thuộc `group_id`.
- `FR-GRP-14`: Pending transfer pause group feedback/amend duration còn lại tối đa 48 giờ và fail-closed representative mutations.
- `FR-GRP-15`: Transfer expiry/cancel resume saved feedback clock nhưng group vẫn không có representative authority; former leader không tự được phục hồi, và một approved roster revision/transfer mới là cách duy nhất cấp lại authority.
- `FR-GRP-16`: Soft dissolution thu hồi authority, đóng pending work, hủy future meetings qua cleanup và giữ lịch sử.
- `FR-GRP-17`: Với meeting đã bắt đầu trước dissolution, snapshotted leader giữ narrow object-scoped feedback/outcome closure đến cutoff thường; không có quyền tạo work mới và Admin không được author testimony thay group.
- `FR-GRP-18`: Confirmed meeting giữ attendee snapshot cũ; roster revision chỉ áp dụng meeting mới.

### 5.3 Mentor và investor profile

- `FR-PRO-01`: Mentor và investor là hai role assignments độc lập.
- `FR-PRO-02`: Self-registration tạo verified account và draft `profile-completion-pending`; chỉ explicit submit mới thành `requested`.
- `FR-PRO-03`: Lifecycle gồm `invited`, `profile-completion-pending`, `requested`, `active`, `rejected`, `revoked`.
- `FR-PRO-04`: Profile chứa identity/contact, organization/title, biography, taxonomy expertise/industry, mentoring/investment interests và supporting reference.
- `FR-PRO-05`: Chỉ `active` profile được matching/nhận invitation.
- `FR-PRO-06`: Admin approve/reject/revoke với lý do; rejected/revoked chỉ nộp mới sau Admin reopen.
- `FR-PRO-07`: Bulk preapproval vẫn yêu cầu mailbox claim và hoàn thiện mandatory fields; không kích hoạt role khác.
- `FR-PRO-08`: Dual mentor/investor profile phải chọn context và không được implicit cross-authorize.
- `FR-PRO-09`: Profile không được match với group do cùng human account đại diện.

### 5.4 Matching request và proposal

- `FR-REQ-01`: Leader nhập project name, domain, short description, participant type, Google Drive proposal link, supported modes và offered slots.
- `FR-REQ-02`: Offered slots không có arbitrary business cap; người dùng được chọn toàn bộ deduplicated eligible slot-version IDs trong horizon 30 ngày. Course schedule configuration không được sinh quá 1.000 eligible slot versions trong một 30-day horizon. UI cập nhật server-side draft `slot_selection_set` bằng idempotent batch tối đa 100 IDs/operations và 32 KB; mỗi mutation mang expected mutable-set version. Set bind owner/request draft/schedule version, có monotonic version + content hash, idle expiry 24 giờ và absolute expiry 7 ngày. Final submit chỉ gửi selection-set ID + expected version/hash trong request body tối đa 256 KB; transaction lock/CAS revalidate và chuyển `mutable → frozen`. Update chỉ commit khi state còn `mutable` và version khớp: update commit trước được freeze bao gồm, freeze commit trước làm update đang bay/post-freeze bị reject; expired set cũng reject. UI dùng list/virtualization thay vì cắt business choice. Acceptance test bao phủ batch limit, limit+1, duplicate, expiry và update-vs-freeze race.
- `FR-REQ-03`: Group slot bắt đầu ít nhất 48 giờ sau invitation dispatch.
- `FR-REQ-04`: Request phải có ít nhất một supported mode từ deployment-enabled set.
- `FR-REQ-05`: Chỉ nhận syntactically supported Google Drive file URL; không gọi Drive API, server-fetch hoặc nhận bytes.
- `FR-REQ-06`: Trước dispatch, leader acknowledge `.doc/.docx/.pdf`, `Anyone with the link - Viewer`, immutability và unverified-risk warning.
- `FR-REQ-07`: First dispatch tạo immutable `proposal_declaration_id`; link/reference không được đổi trong request đó.
- `FR-REQ-08`: Native Google Docs link bị từ chối với hướng dẫn export `.docx`/`.pdf`.
- `FR-REQ-09`: Trước final acceptance, proposal không phục hồi được buộc group withdraw/recreate; sau acceptance meeting giữ nguyên với trạng thái vấn đề.
- `FR-REQ-10`: Group có thể withdraw trước final acceptance với reason; sau acceptance phải dùng cancellation.

### 5.5 Matching và candidate selection

- `FR-MAT-01`: Eligibility lọc theo requested profile type, active/accepting state, sanction/opt-out/cooldown và taxonomy relation.
- `FR-MAT-02`: Ranking có deterministic tie-break và fit explanation cho từng suggestion.
- `FR-MAT-03`: Response reliability chỉ là supporting signal, không là đánh giá chất lượng chuyên môn.
- `FR-MAT-04`: Chọn candidate ghi `relevant`; skip bắt buộc `not-relevant` reason và optional note.
- `FR-MAT-05`: Dashboard tách relevance rate, evaluation coverage và explanation coverage.
- `FR-MAT-06`: Một request chỉ có tối đa một active invitation.
- `FR-MAT-07`: Candidate đã thử bị loại trong cùng request; request mới được bắt đầu từ đầu.
- `FR-MAT-08`: Không còn suitable untried candidate thì waitlist 14 ngày.
- `FR-MAT-09`: Re-evaluation đưa request về `pending-selection`, không auto-dispatch.
- `FR-MAT-10`: Midpoint/final reminder; exact deadline chuyển `expired`; group được copy/revise/resubmit.

### 5.6 Invitation và negotiation

- `FR-INV-01`: Candidate deadline là 36 giờ sau successful dispatch.
- `FR-INV-02`: Candidate được accept offered slot + mode, counter-propose, reject reason hoặc report proposal problem.
- `FR-INV-03`: Counter slot bắt đầu ít nhất 24 giờ sau counter submission; group có 12 giờ phản hồi.
- `FR-INV-04`: Counter thay offered phase; original slots không reopen.
- `FR-INV-05`: Group accept khóa slot/mode; group reject đóng invitation; timeout là group-caused và không hại candidate reliability.
- `FR-INV-06`: Candidate rejection/true non-response/group withdrawal sau dispatch/group counter timeout tạo same-pair cooldown 7 ngày.
- `FR-INV-07`: Candidate opt-out khỏi group 30 ngày; Admin không silently override.
- `FR-INV-08`: Pre-delivery/system failure không tạo candidate liability/cooldown.
- `FR-INV-09`: Proposal problem pause một lần/declaration-candidate, Admin deadline 24 giờ và slot revalidation khi resume.
- `FR-INV-10`: Resolved review tạo phase version mới nhưng resume đúng source phase với snapshotted remaining time, preserved source version/provenance và chỉ các slot còn hợp lệ; không cấp fresh deadline.
- `FR-INV-11`: Unresolved/no valid slot đóng explicit terminal `proposal-unavailable` với group-caused attribution.
- `FR-INV-12`: Mọi phase transition dùng server time, version, deadline, CAS và idempotency; deadline thắng tại `now >= deadline`.

### 5.7 Meeting, resource và lịch

- `FR-MTG-01`: Final acceptance atomically revalidate request, roster, sanctions, phase, slot set, conflicts, capacity và lock group + candidate interval.
- `FR-MTG-02`: Allowed mode là giao của request-supported, slot-version-supported và deployment-enabled modes.
- `FR-MTG-03`: Candidate chọn mode; group không approve lại.
- `FR-MTG-04`: Meeting chỉ `confirmed` khi usable Calendar/Meet event hoặc room reservation commit.
- `FR-MTG-05`: Database là authoritative; Calendar là projection, direct external change chỉ tạo drift.
- `FR-MTG-06`: Central organizer là ưu tiên; delegated OAuth là conditional fallback; nếu cả hai fail thì Online `unavailable`.
- `FR-MTG-07`: Room allocation phải atomic, capacity-aware và không double-book.
- `FR-MTG-08`: Không có room có thể đề xuất Online nhưng phải được candidate xác nhận, không silent switch.
- `FR-MTG-09`: Provisioning dùng stable external ID, idempotency, generation, retry tối đa 3, compensation và reconciliation.
- `FR-MTG-10`: Sau retry exhaustion mở recovery incident, giữ pairing và cho Admin retry/manual verified link/out-of-pool room/new slot-mode.
- `FR-MTG-10A`: Course manual online recovery chỉ nhận HTTPS `meet.google.com` link unique-per-meeting với recorded ownership/attendee-access proof và không server-fetch URL. Out-of-pool room cần canonical resource ID, cùng interval conflict lock và campus reservation reference/attestation có nguồn audit.
- `FR-MTG-11`: Recovery không xong trước mốc 6 giờ thì no-fault cancel và mở replacement window 24 giờ.
- `FR-MTG-12`: Replacement slot bắt đầu ít nhất 12 giờ sau mutual acceptance; tạo meeting mới.
- `FR-MTG-13`: Self-cancel chỉ khi còn ít nhất 12 giờ, bắt buộc reason; trong 12 giờ dùng `LateCancellationRequest`.
- `FR-MTG-14`: Late cancellation chỉ có hiệu lực khi Admin approve trước start; tại start pending request expire và không retroactive.
- `FR-MTG-15`: Candidate đổi mode trước 12 giờ; Admin incident-only từ 12 giờ đến trước 6 giờ; 6 giờ cuối immutable.
- `FR-MTG-16`: Mode/resource swap phải giữ old usable resource nếu replacement fail và cleanup idempotent.
- `FR-MTG-17`: Mọi ngày/giờ hiển thị `Asia/Ho_Chi_Minh`; authoritative instants lưu/so sánh UTC.

### 5.8 Notification và roster recipient

- `FR-NOT-01`: Account users nhận in-app notification; lifecycle quan trọng nhận transactional email.
- `FR-NOT-02`: Confirmed online/in-person meeting tạo Calendar invitation/update khi capability hoạt động.
- `FR-NOT-03`: Active roster snapshot nhận time, mode, Meet link/room, guest list được phép, change/cancel/completion.
- `FR-NOT-04`: Roster members không nhận proposal, rating/private feedback, note, report, case hoặc sanction reason.
- `FR-NOT-05`: Delivery tracking per recipient; member failure không block confirmation.
- `FR-NOT-06`: Leader nhận một actionable delivery-error notification; Admin chỉ tham gia sau explicit escalation.
- `FR-NOT-07`: Outbox idempotent, deduplicated và có in-app fallback.
- `FR-NOT-08`: Course egress fail-closed theo exact email/organizer allowlist.
- `FR-NOT-09`: Message đầu tới non-account roster recipient có minimal source/privacy notice và signed non-enumerating correction/report-abuse path.
- `FR-NOT-10`: Confirmed wrong recipient atomically fence retry/future delivery, mở security incident và track guest/access revocation. Nếu không chứng minh được revocation, hệ thống fence/rotate compromised event/link trước khi meeting tiếp tục `confirmed`.

### 5.9 Feedback, outcome và note

- `FR-FBK-01`: Sau meeting end, state thành `awaiting-feedback`.
- `FR-FBK-02`: Leader gửi group feedback; accepted mentor/investor gửi supply feedback.
- `FR-FBK-03`: Một authorized feedback tạo `reported-completed` hoặc `reported-no-show` có provenance.
- `FR-FBK-04`: Contradictory/mutual no-show mở `outcome-disputed`; significantly late không tự thành no-show.
- `FR-FBK-05`: Một Admin resolve thành `completed`, identified-side `no-show` hoặc `insufficient-evidence`.
- `FR-FBK-06`: Outcome/status + provenance hiển thị hai phía; rating/private comment/evidence chỉ author side + Admin.
- `FR-FBK-07`: Feedback submit trong 7 ngày; amend trong 24 giờ và không vượt cutoff 7 ngày.
- `FR-FBK-08`: Pending leader transfer pause remaining group window tối đa 48 giờ; CAS theo feedback version/cutoff/authority epoch.
- `FR-FBK-09`: Accepted professional giữ narrow historical authority qua revoke/sanction đến cutoff; disabled account không login.
- `FR-NOTE-01`: Mỗi phía có note riêng; mặc định `private-admin`, tùy chọn `shared-counterparty`.
- `FR-NOTE-02`: Shared version không recall/unshare; edit tạo immutable version và notification.
- `FR-NOTE-03`: Edit note 7 ngày; correction append-only đến retention 180 ngày.
- `FR-NOTE-04`: Roster member không nhận note; Admin access/search/export phải scoped và audited.

### 5.10 Report, sanction và appeal

- `FR-ENF-01`: Report cần text; evidence Drive link tùy chọn, append-only và có warning.
- `FR-ENF-02`: Hệ thống không tự tạo finding/sanction từ report count hoặc threshold.
- `FR-ENF-03`: Một Admin được dismiss, warn, temporary-ban, indefinite-ban và lift.
- `FR-ENF-04`: Sanction subject là canonical group/mentor/investor entity.
- `FR-ENF-05`: Cross-profile sanction không tự động; cần sanction riêng có reason.
- `FR-ENF-06`: Group ban đóng group request/dependents; professional ban chỉ đóng invitation/meeting liên quan và trả group request về selection/waitlist.
- `FR-ENF-07`: Future meetings bị cancel/cleanup; meeting đã bắt đầu giữ historical closure.
- `FR-ENF-08`: `sanctioned-session` chỉ cho notice, recovery, appeal/status, support, logout và historical closure trong cutoff.
- `FR-ENF-09`: Người bị sanction thấy reason, duration/end và structured appeal action.
- `FR-ENF-10`: Một appeal record/sanction version; tối đa một active; submit idempotent.
- `FR-ENF-11`: Appeal được gửi khi sanction active và 30 ngày sau end/lift; pending appeal không suspend sanction.
- `FR-ENF-12`: Appellant edit/withdraw chỉ khi `submitted`; `under-review` khóa edit; decided/withdrawn không resubmit cùng version.
- `FR-ENF-13`: Admin SLO 7 ngày; overdue alert/reassign/age, không auto-deny.
- `FR-ENF-14`: Appeal outcome là `uphold`, `shorten`, `narrow`, `lift`; không tăng sanction.
- `FR-ENF-15`: Stronger evidence mở allegation mới/amended; enforcement finding không tự resolve meeting outcome.
- `FR-ENF-16`: Lift/expiry không hồi sinh request, invitation, meeting hoặc grant đã đóng.

### 5.11 Admin, dashboard và fixture

- `FR-ADM-01`: Admin quản lý slot matrix/version, taxonomy, room pool/capacity và capability status.
- `FR-ADM-02`: Queue phân loại profile review, import conflict, proposal problem, provisioning, late cancel, report/case và appeal.
- `FR-ADM-03`: Subject dashboard hiển thị invitation, response, meeting, cancellation/no-show claim, feedback/report, warning/sanction/appeal và admin timeline.
- `FR-ADM-04`: Dashboard dùng non-color status cues và không hiển thị report count như guilt.
- `FR-ADM-05`: Audit append-only bao phủ auth/session, authority/import, workflow, provisioning, fixture, Drive reference, enforcement, config và audit access.
- `FR-ADM-06`: Secret/access-bearing URL/content nhạy cảm không đi vào general audit.
- `FR-ADM-07`: Mọi audit event dùng common envelope: stable event/actor/account/subject IDs, active context, entry point/assurance, server timestamp, correlation/idempotency ID, source, action, reason, result/failure code và optional supersession link; denial/failure cũng phải được ghi bằng safe fields.
- `FR-DEMO-01`: Fixture chỉ do Deployment Operator seed bằng course-only command.
- `FR-DEMO-02`: Fixture target immutable demo cohort, không cascade sang non-fixture data.
- `FR-DEMO-03`: Fixture bị loại khỏi ordinary KPI/reliability/enforcement history nhưng chạy logic thật.
- `FR-DEMO-04`: Fixture egress mặc định off; arm/disarm theo exact allowlist và audit.

## 6. Trạng thái và bất biến chính

### 6.1 Matching request

`draft → matching → pending-selection → inviting → waitlisted → fulfilled | withdrawn | expired`

- Không có quá một active invitation.
- `fulfilled` chỉ sau meeting resource confirmation.

### 6.2 Candidate invitation

| From | Event/guard | To |
|---|---|---|
| `pending` | Candidate counter hợp lệ | `counter-proposed` |
| `pending`/`counter-proposed` | Proposal problem đầu tiên | `proposal-problem-review` |
| `proposal-problem-review` | Admin dismiss/resolve, còn slot hợp lệ | Source phase mới với saved remaining time |
| `proposal-problem-review` | 24h hết hoặc không còn slot | `proposal-unavailable` |
| `pending` | Candidate accept slot/mode | `accepted` |
| `counter-proposed` | Group accept | `accepted` |
| `pending`/`counter-proposed` | Reject/decline | `rejected` |
| Active phase | Authorized withdraw | `withdrawn` |
| Active phase | Exact deadline | `expired` |
| Acceptance | Atomic conflict | `conflict` |

Mỗi phase có version/deadline riêng; offered/counter slots không phải reservation. `proposal-unavailable` là explicit group-caused terminal result, không bị map sang candidate non-response.

### 6.3 Meeting

| Object/from | Event/guard | To/result |
|---|---|---|
| Meeting `provisioning` | Usable resource commit | `confirmed` |
| Meeting `provisioning` | Retry exhaustion | `provisioning-failed` + recovery incident `open` |
| Recovery `open/recovering` | Resource recovery trước deadline | Incident `resolved`, meeting `confirmed` |
| Recovery | Mốc 6 giờ thắng | Original meeting `cancelled-system-provisioning-failure`, incident `awaiting-reschedule` |
| Recovery `awaiting-reschedule` | Mutual replacement trong 24h | New meeting ID `provisioning`; original không hồi sinh |
| Recovery `awaiting-reschedule` | Exact deadline | `closed-failed` |
| Meeting `confirmed` | Authoritative meeting end | `awaiting-feedback` |
| `awaiting-feedback` | One-sided occurrence/no-show | `reported-completed` / `reported-no-show` |
| Reported outcome | Contradictory feedback trong cutoff | `outcome-disputed` |
| Compatible/admin resolution | Decision | `completed` / `no-show` / `insufficient-evidence` |

`confirmed` luôn có usable resource. `provisioning-failed` không bao giờ đi thẳng vào feedback. Outcome một phía luôn giữ nhãn provenance; cancellation/replacement giữ meeting IDs riêng.

### 6.4 Appeal

`submitted → under-review → decided`

Nhánh terminal bổ sung: `withdrawn`.

- Một record/sanction version.
- Quá SLO chỉ `overdue`, không tự tạo outcome.

## 7. Quy tắc thời gian

| Rule | Giá trị |
|---|---:|
| Booking horizon | 30 ngày |
| Invitation response | 36 giờ |
| Group offered-slot lead time | 48 giờ |
| Counter response | 12 giờ |
| Counter-slot lead time | 24 giờ |
| Waitlist | 14 ngày |
| Proposal problem review | 24 giờ |
| Self-cancel cutoff | 12 giờ |
| Mode immutable | 6 giờ cuối |
| Recovery deadline | 6 giờ trước meeting |
| Recovery replacement window | 24 giờ |
| Feedback submit | 7 ngày |
| Feedback amend | 24 giờ, không vượt 7 ngày |
| Meeting-note edit/content | 7 ngày / 180 ngày |
| Appeal eligibility | Active sanction + 30 ngày sau end/lift |
| Appeal decision SLO | 7 ngày |
| Ordinary session idle/absolute | 24 giờ / 7 ngày |
| Admin session idle/absolute | 60 phút / 8 giờ |

## 8. Visibility và dữ liệu nhạy cảm

| Dữ liệu | Group side | Professional side | Admin |
|---|---|---|---|
| Proposal | Leader + invited/accepted relationship | Invited/accepted candidate | Support theo scope |
| Meeting logistics | Leader + roster snapshot | Accepted candidate | Có |
| Outcome/status provenance | Có | Có | Có |
| Rating/private feedback/evidence | Chỉ bản của group | Chỉ bản của professional | Có theo scope |
| Shared meeting note | Theo author choice | Theo author choice | Có, audited |
| Private meeting note | Author side | Author side | Có, audited |
| Report/case detail | Reporter/subject theo state hẹp | Reporter/subject theo state hẹp | Có theo capability |
| Sanction reason/appeal | Subject bị sanction | Subject bị sanction | Có |

## 9. Yêu cầu phi chức năng

- `NFR-01 — Chi phí`: Runtime course bằng 0 đồng; không paid fallback.
- `NFR-02 — Viewport`: QA chính từ 1366×768 trở lên; không phone QA/runtime gate.
- `NFR-03 — Hiệu năng landing`: LCP mục tiêu ≤2.5 giây; animation không tạo attributable long task >50 ms trên target laptop.
- `NFR-04 — Accessibility`: App-authored UI target WCAG 2.2 AA; keyboard/focus, semantic landmark/heading, skip link, form error association/summary, live region, dialog focus containment/restore, table header/caption, chart text alternative, calendar keyboard model, reduced motion và 200% zoom đều là acceptance obligations.
- `NFR-05 — Concurrency`: Acceptance, room, session, leader transfer, sanction, cancellation và cleanup dùng transaction/CAS/idempotency tương ứng.
- `NFR-06 — Reliability`: Durable outbox, bounded retry, reconciliation và operator-visible terminal failure.
- `NFR-07 — Security`: Deny-by-default, non-enumerating auth, secret redaction, protected external URL storage và untrusted-file parsing.
- `NFR-08 — Audit`: Append-only writer path; read/search/export purpose-bound và tự được audit.
- `NFR-09 — Localization`: Không lộ raw enum/provider error; copy do app viết là tiếng Việt.
- `NFR-10 — Browser`: Desktop evergreen browser target; browser zoom không bị khóa.
- `NFR-11 — BOM gate`: BOM có ngày kiểm tra, exact provider/plan/account owner, prerequisites, hard/rate/storage/egress limits, bounded rehearsal/live volume, retry margin, alert threshold, smoke result, idle/suspension behavior, cleanup/reset và pre-demo quota check; thiếu capacity thì fail-closed, không auto-upgrade.

## 10. UX requirements tóm tắt

- Landing gồm hero động, vấn đề, cách hoạt động, lợi ích theo role và CTA cuối; không có statistics section.
- `Đăng nhập` ở top-right và cuối trang cùng scroll/focus bộ chọn ba lối vào.
- Ba lối vào: Leader, Mentor/Nhà đầu tư, Cổng quản trị.
- Authenticated shell dùng left sidebar cố định và top bar chứa notification, active context, account.
- Light theme; FPT-inspired orange/blue/green/white; không logo FPT.
- Leader dashboard ưu tiên project/request/matching/meeting/link problem/create action.
- Professional dashboard ưu tiên invitation deadline, upcoming meeting và profile state.
- Admin dashboard ưu tiên queue, room/capability, reliability và subject history.
- Empty/loading/error/permission/expired/session-expired/seeded-fixture state đều phải có copy tiếng Việt và next action.

### 10.1 Entry và active context

- Ba lựa chọn landing chỉ biểu thị authentication intent, không làm lộ role trước OTP.
- Sau OTP: 0 eligible contexts hiển thị support/registration path không nhạy cảm; 1 context vào trực tiếp; nhiều context bắt buộc chọn.
- Intent Leader chỉ liệt kê eligible group contexts; intent Mentor/Nhà đầu tư liệt kê mentor/investor contexts.
- Active context luôn hiện ở top bar; context switch là action rõ ràng và mỗi destination re-authorize server-side.

### 10.2 Slot editor

- Weekly matrix phải keyboard-operable và đi kèm ordered list `Khung giờ đã chọn`.
- Hỗ trợ range/batch selection, deduplication, remove/undo, per-slot mode availability và nhãn `Asia/Ho_Chi_Minh`.
- Validation summary link/focus đúng invalid slot; long selection dùng virtualization/pagination, không đặt business cap giả.

### 10.3 Async và provisioning

- Chuẩn hóa các trạng thái `Đang xử lý`, `Đã xếp hàng`, `Cần xử lý`, `Có thể thử lại`, `Đã hoàn tất`.
- Action async disable duplicate submit, giữ operation/reference ID, cho phép rời/quay lại trang và reconcile khi reload.
- Meeting chưa được gọi `Đã xác nhận` trước usable resource commit. Participant thấy safe provisioning/incident/deadline copy; Admin thấy recovery actions.

### 10.4 UX state matrix tối thiểu

| Object | Actor-facing states bắt buộc | Primary next action |
|---|---|---|
| Import | Uploading, parsing, invalid, preview, stale, partial result, committed | Sửa file, tạo preview mới, tải error report |
| Profile | Draft, requested, active, rejected, revoked, reopen available | Hoàn thiện, gửi duyệt, xem lý do, liên hệ Admin |
| Request | Draft, matching, no result, selection, waitlist, withdrawn, expired | Sửa request, đánh giá candidate, rút/copy/resubmit |
| Invitation | Pending, counter, proposal review, expired, unavailable, accepted/rejected | Phản hồi, xử lý link, chọn candidate tiếp |
| Meeting | Provisioning, confirmed, recovery, cancelled, awaiting feedback, disputed | Chờ/reload, xem logistics, hủy/request late cancel, feedback |
| Feedback/note | Empty, editable, locked, shared, disputed/resolved | Gửi/sửa trong cutoff, correction, xem provenance |
| Case/appeal | Open, under review, sanctioned, submitted, overdue, decided | Bổ sung hợp lệ, kháng nghị, xem quyết định |

Mỗi screen state phải có headline, explanation tối thiểu, absolute deadline + relative time nếu có, enabled/disabled actions, primary/secondary action và destination sau action. Permission denied không được tiết lộ object ngoài scope.

### 10.5 Deadline component

- Hiển thị ngày/giờ tuyệt đối tiếng Việt, `Asia/Ho_Chi_Minh`, countdown dựa server và consequence khi hết hạn.
- Tại boundary, UI refresh authoritative state; action cũ bị thay bằng next valid action.
- Nếu race làm action thất bại, nội dung người dùng nhập được giữ lại khi an toàn và thông báo giải thích trạng thái mới.

### 10.6 Content glossary

| Internal term | Nhãn UI chuẩn |
|---|---|
| leader | Đại diện nhóm |
| matching request | Yêu cầu kết nối |
| candidate | Mentor/nhà đầu tư phù hợp |
| counter-proposal | Đề xuất thời gian khác |
| proposal problem | Vấn đề với hồ sơ dự án |
| snapshot / delta | Thay toàn bộ / Cập nhật từng phần |
| sanction | Hình thức xử lý |
| temporary/indefinite ban | Tạm khóa / Khóa vô thời hạn |
| appeal | Kháng nghị |
| provisioning | Đang cấp tài nguyên họp |
| waitlist | Danh sách chờ |

Allowed visible exceptions: `Mentor Booking`, FPT, Google Meet, Google Calendar, email/URL/technical values, imported/user-authored content và unavoidable provider surfaces.

### 10.7 Consequence confirmation

Trước soft dissolution, leader transfer, request withdrawal, cancellation, profile revoke, sanction hoặc shared-note commit, UI phải preview affected entity/work, meeting/invitation bị đóng, notification sẽ gửi, authority/session change, recoverability, effective time và reason bắt buộc. Nút cuối dùng động từ cụ thể, không dùng `Xác nhận` chung; sau commit phải restore focus hợp lý và announce kết quả.

## 11. Metrics

- Request → confirmed meeting
- Time request → confirmed
- Invitation response rate/time và non-response pattern
- Relevance rate, evaluation coverage, fit-explanation coverage
- Waitlist/rematch/withdraw/external resolution/expiry
- Confirmed meeting có ít nhất một feedback và có cả hai phía
- Outcome dispute rate và resolution age
- Room allocation và provisioning/recovery success
- Cancellation/late cancellation/no-show claim
- Delivery error by safe category
- Case/appeal age, disposition và overturn

Fixture data không đi vào ordinary product KPI.

## 12. Cleanup và retention bản course

| Class | Authoritative anchor/terminal | Retention/action |
|---|---|---|
| Calendar/Meet demo resource | Live demo kết thúc | Cleanup trong 24 giờ |
| Fixture content | Final evaluation kết thúc | Xóa trong 7 ngày; giữ safe tombstone |
| Proposal URL | Terminal meeting/recovery chain | Giữ access 30 ngày rồi erase URL |
| Evidence URL | Appeal eligibility cuối cùng hết và mọi appeal terminal | Cộng 30 ngày rồi erase URL |
| Meeting note | Authoritative meeting end | Content/version 180 ngày |
| Feedback/private comment | Final outcome; nếu reopen thì latest resolution | 180 ngày |
| Report/allegation | Case terminal và mọi dependent appeal terminal | 180 ngày |
| Sanction/appeal content | Sanction end/lift + appeal eligibility hết + mọi appeal terminal | 180 ngày; indefinite active sanction chưa terminal |
| Request/invitation/meeting domain record | Object terminal; replacement chain terminal theo root chain | 180 ngày |
| Group/profile content | Soft dissolution/revoke/disable terminal | 180 ngày; minimum identity/reference tombstone còn lại |
| General/security audit và test identifier | Từng event timestamp hoặc identifier issuance | 180 ngày rồi pseudonymize/minimum tombstone |

Reopen/supersession cập nhật retention version và anchor; cleanup compare-and-set lifecycle + retention version nên transition/reopen hợp lệ thắng deletion race. Cleanup phải idempotent và audited.

## 13. External gates

### Chặn Story/Architecture tương ứng

1. Exact-account central Google Calendar/Meet OAuth/API spike.
2. Nếu central fail: delegated OAuth gate gồm least scopes, consent, token custody/revocation, departure và cleanup.
3. Free-tier BOM/quota/smoke test cho Supabase, hosting, email và Google operations.

### Chặn institutional production, không chặn course demo

1. University account ownership và investigator/support roles.
2. Retention/deletion/legal hold và incident response.
3. Official roster source.
4. Restricted document/evidence channel.
5. Backup/recovery và inter-project data contract.

## 14. Traceability và acceptance evidence

| Gate/scenario | Requirements | Evidence bắt buộc |
|---|---|---|
| Auth đúng role/context | FR-AUTH-01..16, FR-PRO-08 | Automated non-enumeration/session/epoch tests + manual role login |
| Import/kích hoạt group | FR-GRP-01..18 | Parser boundary tests, preview screenshot, atomic component test, leader OTP claim |
| Matching có giá trị | FR-REQ-01..10, FR-MAT-01..10 | Ranked UI với explanation + relevance/evaluation event assertion |
| Invitation negotiation | FR-INV-01..12 | Deadline/CAS tests cho accept/counter/reject/expiry/proposal review |
| Resource confirmation | FR-MTG-01..17 | Real room hoặc gate-passed Calendar smoke; conflict/idempotency/recovery tests |
| Notification an toàn | FR-NOT-01..10 | Allowlist/outbox/dedup tests + wrong-recipient containment scenario |
| Outcome/note | FR-FBK-01..09, FR-NOTE-01..04 | Seeded meeting-end state, real feedback action, cutoff/transfer race test |
| Sanction/appeal | FR-ENF-01..16 | Seeded case, real authorized decision/appeal, session scope + overdue test |
| UX/accessibility | Section 10, NFR-02..04, NFR-09..10 | 1366×768 walkthrough, keyboard/200% zoom/reduced-motion checks, glossary/error-state review |
| 0 đồng và cleanup | NFR-01, NFR-11, Section 12, FR-DEMO-01..04 | Dated BOM, quota smoke, egress disarm và idempotent cleanup report |

Requirement có CAS/idempotency/deadline/fail-closed phải có ít nhất một automated boundary/race test; manual demo không thay thế test đó. External gate ID và pass/fail evidence được link vào Story tương ứng.

## 15. Source decisions

- [`product-brief.md`](product-brief.md), quyết định 1–135
- [`brd.md`](brd.md), BO/BR/BP/OC và quyết định nguồn
- Product/domain và feasibility/security findings dưới `.geki/findings/`
