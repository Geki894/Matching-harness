# Mentor Booking — Experience Specification

## 0. Siêu dữ liệu

- Trạng thái: đã phản biện và ổn định cho Architecture/Epic/Story; provider-owned Google screens vẫn phụ thuộc integration gate
- Nguồn:
  - [`product-brief.md`](product-brief.md)
  - [`brd.md`](brd.md)
  - [`prd.md`](prd.md)
- Artifact đi cùng: [`DESIGN.md`](DESIGN.md)
- Target: web desktop/laptop, 1366×768 trở lên
- Ngôn ngữ: tiếng Việt, `vi-VN`
- Múi giờ: `Asia/Ho_Chi_Minh`

## 1. Nguyên tắc trải nghiệm

1. **Đúng context trước, nhanh sau:** người dùng luôn thấy mình đang hành động với vai trò/group/profile nào.
2. **Không hứa trước khi resource sẵn sàng:** meeting chỉ được gọi `Đã xác nhận` khi Meet/Calendar hoặc phòng đã commit.
3. **Deadline phải hiểu được:** mọi deadline có giờ tuyệt đối, countdown server-derived và hậu quả khi hết hạn.
4. **Lỗi luôn có lối đi tiếp:** error/expired/permission state giải thích ngắn gọn và cung cấp next valid action.
5. **Admin có dữ liệu để phán đoán, không có máy kết tội:** dashboard trình bày provenance/pattern, không biến report count thành guilt.
6. **Fixture không giả làm dữ liệu thật:** màn hình seeded luôn có badge cố định và disclosure rõ external side effect.
7. **Desktop giàu thông tin nhưng không hỗn loạn:** ưu tiên hierarchy, progressive disclosure, table/filter/detail drawer.

## 2. Kiến trúc thông tin

### 2.1 Public

- `/` — Landing
- `/dang-nhap` — Bộ chọn ba lối vào
- `/dang-nhap/nguoi-dung` — Email + OTP ordinary
- `/quan-tri/dang-nhap` — Email + password + TOTP Admin
- `/ho-tro` — Hướng dẫn không tiết lộ trạng thái account

### 2.2 Leader

- `/nhom/tong-quan`
- `/nhom/du-an`
- `/nhom/yeu-cau-ket-noi`
- `/nhom/yeu-cau-ket-noi/tao`
- `/nhom/cuoc-hop`
- `/nhom/thanh-vien`
- `/nhom/xu-ly-khang-nghi`
- `/nhom/thong-bao`

### 2.3 Mentor/nhà đầu tư

- `/chuyen-mon/tong-quan`
- `/chuyen-mon/ho-so`
- `/chuyen-mon/loi-moi`
- `/chuyen-mon/cuoc-hop`
- `/chuyen-mon/xu-ly-khang-nghi`
- `/chuyen-mon/thong-bao`

### 2.4 Admin/Owner

- `/quan-tri/tong-quan`
- `/quan-tri/hang-doi`
- `/quan-tri/import`
- `/quan-tri/ho-so`
- `/quan-tri/lich-phong`
- `/quan-tri/cuoc-hop`
- `/quan-tri/chu-the`
- `/quan-tri/bao-cao-xu-ly`
- `/quan-tri/khieu-nai`
- `/quan-tri/cau-hinh`
- `/quan-tri/bao-mat` — Owner only

## 3. Entry, authentication và context

### 3.1 Bộ chọn lối vào

Ba card:

1. `Đại diện nhóm sinh viên/khởi nghiệp`
2. `Mentor hoặc nhà đầu tư`
3. `Cổng quản trị`

Hai card ordinary mở cùng email-OTP flow nhưng giữ authentication intent. Không hiển thị account có role nào trước OTP.

### 3.2 Sau OTP

- Không có context phù hợp: hiển thị generic eligibility/support state; không liệt kê role bị thiếu.
- Một context: vào dashboard trực tiếp.
- Nhiều context: mở `Chọn vai trò đang sử dụng`.
- Top bar luôn hiển thị context hiện hành và action `Đổi vai trò`.
- Route sang context khác luôn re-authorize; history/back không tái sử dụng authority cũ.

### 3.3 Session expiry

- Action đầu tiên sau expiry chuyển tới đúng entry page.
- Hiển thị `Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại để tiếp tục.`
- Không tự khôi phục destructive mutation.
- Chỉ giữ draft cục bộ theo bảng 3.6; không tự phát lại mutation và luôn yêu cầu review lại trên revision mới nhất sau login.

### 3.4 Email OTP thông thường

Một component dùng chung cho Leader và Mentor/Nhà đầu tư:

1. Sau khi gửi email, luôn dùng thông báo không tiết lộ account: `Nếu email đủ điều kiện, mã xác thực đã được gửi tới t***@domain`.
2. Hiển thị thời điểm mã hết hạn và countdown trước khi được gửi lại; mã mới làm mã cũ mất hiệu lực.
3. Hỗ trợ paste/autofill nhưng không tự submit bất ngờ.
4. Các trạng thái `Đang gửi`, `Mã không đúng hoặc đã hết hạn`, `Mã đã được thay thế`, `Đã vượt số lần thử`, `Vui lòng thử lại sau ...` đều có next action.
5. Copy, timing và HTTP response không phân biệt email không tồn tại, sai vai trò, bị khóa hay chưa được duyệt.

### 3.5 Admin/Owner authentication và recovery

- **Kích hoạt lần đầu:** mở invitation còn hạn → đặt password → quét TOTP → xác nhận một mã → hiển thị recovery codes đúng một lần → bắt buộc xác nhận đã lưu → vào Admin dashboard. Invitation hết hạn/đã dùng chỉ hiện support state an toàn.
- **Đăng nhập thường:** email → password → TOTP. Lỗi dùng copy generic, không xác nhận factor nào đúng; throttling không hiển thị secret hoặc số lần chính xác còn lại.
- **Step-up:** action nhạy cảm giữ bản preview bất biến và reason an toàn, chuyển qua password + TOTP, rồi quay lại màn review; server phải re-authorize và revalidate revision trước commit.
- **Quên password:** nhập email Admin → mailbox OTP còn hạn → current TOTP hoặc một recovery code chưa dùng → đặt password mới → xác nhận đã revoke toàn bộ session cũ → quay về Admin login. Mailbox/code screen dùng copy không enumeration; OTP/code sai, hết hạn, bị thay thế hoặc throttled luôn có thời gian/next action an toàn. Nếu không còn TOTP lẫn recovery code, non-Owner đi tới support có kiểm soát; sole Owner đi tới bounded Deployment Operator ceremony bên dưới. Recovery chỉ thay factor sau đủ proof, không tự cấp authority.
- **Mất TOTP:** dùng một recovery code còn hiệu lực để vào luồng thay factor; code chỉ dùng một lần, thay factor revoke session/factor cũ.
- **Sole-Owner recovery:** chỉ Deployment Operator có thể cấp một lần re-enrollment có thời hạn theo runbook; nó phục hồi factor, không tự cấp thêm authority và không bỏ qua last-Owner invariant.

### 3.6 Chính sách giữ draft qua re-authentication

| Biểu mẫu | Được giữ cục bộ | Không được giữ | Sau login/step-up |
|---|---|---|---|
| Tạo yêu cầu kết nối | tên, mô tả, ngành, nhu cầu, ID slot selection-set | URL proposal đầy đủ, token/query, file handle | tải revision mới, yêu cầu dán/kiểm tra lại URL và review toàn bộ |
| Feedback/note | rating/category và text chưa chia sẻ nếu user chọn lưu tạm | evidence URL, shared-note commit | tải meeting mới nhất, kiểm tra deadline/authority rồi mới cho submit |
| Admin import | mapping không nhạy cảm, mode import | file bytes, preview token, commit confirmation | upload lại file, parse và tạo preview mới |
| Enforcement/appeal | reason text cục bộ có cảnh báo | evidence URL, target snapshot, sanction preview | tải target/version mới và tạo consequence preview mới |
| Owner security | không | password, TOTP, recovery code, exact-change token | bắt đầu lại action trên authority revision mới |

Mọi form phải báo trước phần nào không thể khôi phục. URL/evidence chỉ tồn tại trong server-authorized form state hoặc được nhập lại; không đưa vào local storage.

## 4. Hành trình Leader

### L-01 — Kích hoạt group

1. Nhập email roster và nhận OTP.
2. Hệ thống claim đúng approved leader row.
3. Nếu pending/blocked/collision, hiển thị safe support state.
4. Khi active, vào `Tổng quan nhóm`.

### L-02 — Tạo yêu cầu kết nối

Stepper:

1. `Thông tin dự án`
2. `Hồ sơ chi tiết`
3. `Nhu cầu kết nối`
4. `Khung giờ`
5. `Kiểm tra và gửi`

Khung giờ dùng weekly matrix + `Khung giờ đã chọn`. User có thể batch/range select, lọc theo ngày, remove/undo và thấy mode khả dụng từng slot. Final review hiển thị link warning, mode, số slot, earliest/latest time và acknowledgement.

### L-03 — Đánh giá và mời candidate

- Candidate cards xếp hạng có `Vì sao phù hợp`.
- `Chọn người này` ghi relevant.
- `Bỏ qua` mở quick reason; không biến unevaluated thành negative.
- Một lời mời active; các card khác disabled với explanation.

#### L-03a — Nhánh ngoại lệ matching

- **Không có candidate:** request vào waitlist có lý do an toàn, thời điểm được chạy lại và action `Chỉnh sửa yêu cầu`, `Rút đề tài`.
- **Candidate cooldown/opt-out:** card không actionable và chỉ ghi `Hiện chưa thể nhận lời mời này`; không tiết lộ sanction hay lịch riêng.
- **Invitation hết hạn:** ghi attribution `Ứng viên không phản hồi trong 36 giờ` chỉ khi không có Admin pause/group-caused blocker; request trở lại bước chọn candidate. Candidate đã thử không xuất hiện lại trong cùng request; same-pair cooldown là 7 ngày và chỉ một request mới sau cooldown mới có thể đề xuất lại người đó.
- **Nhóm rút đề tài:** đóng request, thu hồi invitation đang hoạt động và thông báo không đổ lỗi; muốn tiếp tục phải tạo request mới.
- **Proposal bị báo lỗi:** invitation chuyển `Tạm dừng để kiểm tra hồ sơ`; countdown lưu remaining time, không tính là candidate non-response. Admin giải quyết theo A-04a.
- **Không còn slot hợp lệ khi resume:** đóng invitation với attribution `Không thể tiếp tục do hồ sơ/khung giờ của nhóm không còn hợp lệ`; nhóm có thể copy thông tin an toàn để tạo request mới.

### L-04 — Counter-proposal

- Banner deadline 12 giờ.
- Compare original need với counter slot.
- Actions: `Chấp nhận thời gian này`, `Từ chối đề xuất`.
- Từ chối modal cho biết invitation sẽ đóng và original slots không mở lại.
- Khi hết 12 giờ, counter đóng với attribution `Nhóm không phản hồi đề xuất trong thời hạn`; không tính thành candidate non-response. Original invitation không được phục hồi; next action là trở về request và chọn/chạy lại.

### L-05 — Theo dõi meeting

Các stage hiển thị rõ:

- `Đang cấp tài nguyên họp`
- `Đã xác nhận`
- `Cần hỗ trợ kỹ thuật`
- `Đã hủy`
- `Đang chờ phản hồi`

Leader không thấy `Đã xác nhận` khi provisioning còn chạy.

#### L-05a — Hủy, đổi hình thức và recovery

- Trước cutoff 12 giờ, Leader có `Hủy cuộc họp`; bắt buộc nhập lý do và xem consequence preview về thông báo/resource trước commit.
- Trong 12 giờ cuối, action đổi thành `Gửi yêu cầu hủy muộn`. Meeting vẫn `Đã xác nhận` kèm `Đang chờ Admin xử lý` cho tới khi được duyệt; từ chối/hết hạn giữ meeting hiện tại.
- Mentor/Nhà đầu tư có quyền chọn/đổi hình thức một phía trước 12 giờ; Leader chỉ thấy thay đổi và logistics mới, không có nút phê duyệt.
- Sáu giờ cuối, hình thức đã chốt là bất biến; chỉ Admin xử lý incident theo policy recovery.
- Nếu resource được phục hồi trước deadline sáu giờ, cùng `meeting_id` nhận logistics version mới và hai bên được thông báo.
- Nếu deadline recovery bị vượt, meeting gốc `Đã hủy — lỗi tài nguyên, không quy trách nhiệm hai bên`; không bao giờ hồi sinh meeting gốc. Pairing được giữ trong replacement chain 24 giờ để Admin điều phối slot/mode mới; replacement tạo meeting mới có liên kết tới meeting gốc. Hết 24 giờ không thành công thì chain `Đã đóng — không thể thay thế`.

### L-06 — Feedback và note

- Outcome form tách attendance claim, rating, category, private comment.
- Deadline 7 ngày và amend window 24 giờ.
- Note là tab riêng; lựa chọn `Chỉ nhóm này và quản trị viên` hoặc `Chia sẻ với phía còn lại`. Note thuộc group side, current Leader có quyền trong group context; former Leader mất quyền khi transfer hoàn tất.
- Shared-note confirmation nói rõ version không thể thu hồi.

### L-07 — Roster và leader transfer

- Member table hiển thị active/inactive, source, delivery state.
- Snapshot/delta submission có preview và consequence summary.
- Leader transfer hiển thị 48-hour claim window, pending fail-closed state và feedback clock pause nếu liên quan.

Leader cũ khởi tạo chuyển giao; claimant nhận email/link đăng nhập OTP và thấy group code, tên nhóm, thời hạn, consequence trước khi claim. Các trạng thái:

| Trạng thái | Authority | Feedback clock |
|---|---|---|
| Pending | fail-closed; không Leader nào có quyền mutation đại diện | lưu remaining time, pause tối đa 48 giờ |
| Claimed | authority epoch mới thuộc Leader mới; Leader cũ thành member/inactive-login | tiếp tục với remaining time |
| Cancelled trước claim | vẫn fail-closed cho tới Admin cấp authority hợp lệ khác | tiếp tục ngay khi cancellation commit |
| Expired | không tự khôi phục Leader cũ; Admin phải duyệt một grant mới | tự tiếp tục sau tối đa 48 giờ dù chưa có claimant; nếu hết deadline thì closure theo snapshot policy |
| Superseded/collision | claim bị từ chối an toàn, hiển thị support/reference | không thay đổi clock ngoài giới hạn pause |

Claim, cancel và expiry dùng cùng transfer/feedback-clock version; chỉ một transition commit và pause tổng không bao giờ vượt 48 giờ.

## 5. Hành trình Mentor/Nhà đầu tư

### P-01 — Hoàn thiện profile

- Draft autosave có status.
- Checklist mandatory fields.
- `Gửi duyệt` chỉ enabled khi complete.
- Rejected/revoked state hiển thị Admin reason và việc cần Admin reopen.

### P-02 — Xử lý invitation

Invitation detail gồm:

- Group/project summary
- Domain/fit explanation
- Proposal Drive link + safety warning
- Offered slots
- Deadline 36 giờ

Actions:

- `Chấp nhận và chọn hình thức`
- `Đề xuất thời gian khác`
- `Từ chối`
- `Báo vấn đề với hồ sơ dự án`

Hết 36 giờ mà không có response hợp lệ sẽ đóng invitation và ghi nhận non-response cho dashboard reliability, trừ thời gian Admin pause hoặc blocker do nhóm/hệ thống. Candidate thấy trạng thái đã hết hạn và không còn action accept/counter.

#### P-02a — Báo vấn đề proposal

Candidate chọn category, mô tả ngắn và gửi. Invitation bị pause một lần trên đúng version; candidate và Leader thấy remaining time đã được giữ, không thấy nội dung riêng của Admin. Khi Admin xác nhận đã sửa/không có lỗi, hệ thống revalidate proposal + slots và resume đúng phase với remaining time. Nếu hồ sơ không thể dùng hoặc không còn slot hợp lệ, invitation đóng bằng attribution phía nhóm/hồ sơ, không ảnh hưởng reliability của candidate.

### P-03 — Chọn slot + mode

- Slot và mode được chọn trong cùng action.
- Chỉ hiện mode thuộc intersection hợp lệ.
- Nếu intersection rỗng, giải thích và hướng tới counter/reject.
- Confirmation tóm tắt time, mode và attendee count.

### P-04 — Upcoming meeting

- Hiển thị authoritative logistics, guest list được phép, mode-change/cancel cutoff.
- Mode change trước 12 giờ yêu cầu reason.
- Trong final cutoff, action thay bằng `Gửi yêu cầu hủy muộn` hoặc support state.

### P-05 — Sanctioned context

- Sau login, context bị sanction mở notice thay vì dashboard thường.
- Chỉ có notice, duration, appeal, appeal status, support, logout và historical closure được phép.
- Context khác không bị sanction vẫn xuất hiện trong context selector.

Appeal gắn với đúng `sanction_version`, tối đa một appeal cho mỗi version, được nộp trong lúc sanction còn hiệu lực và đến 30 ngày sau khi hết/gỡ. Draft được sửa/rút trước khi Admin bắt đầu review; khi `Đang xem xét` thì record khóa. Pending/overdue không tự đình chỉ sanction. Kết quả cuối gồm `Giữ nguyên`, `Rút ngắn`, `Thu hẹp phạm vi`, hoặc `Gỡ`; mọi quyết định có lý do và effective time. Hết cửa sổ nộp thì chỉ còn xem lịch sử/support, không hiện nút appeal.

Khi sanction đã hết hoặc được gỡ nhưng cửa sổ 30 ngày vẫn còn, normal group/profile context có mục `Lịch sử xử lý và kháng nghị` tại route tương ứng. Màn hình hiển thị exact sanction version, effective/end/lift time, filing deadline, appeal state và CTA chỉ khi còn eligible. Sau cutoff, lịch sử vẫn read-only kèm support nhưng CTA biến mất. Context selector và dashboard có một notice tới mục này cho tới khi appeal được nộp hoặc cửa sổ đóng.

Trong sanctioned session, `Đóng việc lịch sử` chỉ là allowlist object-scoped cho cuộc họp đã bắt đầu trước khi sanction có hiệu lực:

- gửi hoặc amend feedback trong deadline thông thường;
- trả lời một outcome dispute đang mở khi được yêu cầu;
- xem logistics đã xảy ra, outcome/status và provenance được phép của chính cuộc họp đó.

Không được xem proposal, private note/evidence của phía khác, meeting không liên quan, tạo request/invitation/meeting/note mới hay thay đổi roster/profile. Mỗi action hiển thị meeting relationship snapshot, cutoff và lý do deny; hoàn tất/quá hạn quay về sanction notice.

## 6. Hành trình Admin/Owner

### A-01 — Dashboard

Khu vực ưu tiên:

- Hàng đợi cần xử lý
- Meeting/provisioning incident
- Room/capability status
- Invitation response reliability
- Report/sanction/appeal aging

Không dùng report count như kết luận; chart luôn có denominator/provenance.

### A-02 — Import

Flow:

1. Chọn template/mode
2. Upload
3. Excel worksheet/range/mapping nếu cần
4. Parsing
5. Preview + conflict groups
6. Step-up nếu bulk authority change
7. Commit result + error report

Stale preview bắt buộc tạo preview mới. Partial success hiển thị theo conflict component, không theo row ngẫu nhiên.

### A-03 — Profile review

- So sánh submitted fields/evidence.
- Approve/reject/revoke yêu cầu reason.
- Self-approval bị deny với copy an toàn.
- Dual profile decisions riêng biệt.

### A-04 — Meeting recovery

- Incident page hiển thị typed cause, attempts, deadline 6 giờ, current resources.
- Actions: retry; manual Google Meet; attested campus room; coordinate new slot/mode.
- Manual resource form hiển thị acceptance checklist trước commit.
- Participant-facing copy không lộ secret/provider internals.

Khi recovery thành công, Admin commit resource version mới trên cùng meeting và hệ thống phát update. Khi thua deadline sáu giờ, hệ thống no-fault cancel meeting gốc và mở replacement chain 24 giờ; Admin có thể đề xuất slot/mode mới, hai phía xác nhận theo quyền hiện hành. Replacement meeting có ID mới và backlink; hết cửa sổ thì đóng chain, không để incident treo.

### A-04a — Proposal-problem review

- Queue item hiển thị invitation/version, category, safe proposal metadata, remaining invitation time, affected slots và deadline xử lý 24 giờ tính bằng server time.
- Admin có thể `Cho tiếp tục`, `Yêu cầu nhóm sửa`, hoặc `Đóng vì hồ sơ không hợp lệ`; action luôn có reason.
- Nhóm chỉ sửa phần được yêu cầu trên revision mới. Sau quyết định, server revalidate URL/slot/version rồi resume đúng paused phase; không reset thành 36 giờ.
- Nếu không thể resume, đóng với attribution nhóm/hồ sơ; candidate không bị tính non-response.
- Tại `now >= review_deadline`, CAS đóng thành `proposal-unavailable` với attribution nhóm/hồ sơ; không có khoảng gia hạn ngầm. Candidate và Leader đều thấy absolute deadline, terminal consequence và next action tạo/chỉnh request mới.

### A-05 — Subject history và enforcement

- Timeline hợp nhất nhưng phân biệt report, finding, warning, ban, appeal, meeting outcome.
- Sanction confirmation preview cascade, meeting/resource cleanup và notification.
- Appeal quá 7 ngày chuyển overdue/high-priority, không auto-deny.

Appeal queue hiển thị eligibility/version, immutable submitted record, correction chain, assigned Admin, age và sanction effect. Overdue sau 7 ngày được escalate/reassign; không auto-deny và không tự dừng sanction. Quyết định cuối (`uphold`, `shorten`, `narrow`, `lift`) commit một lần trên exact sanction version, sau đó chỉ có correction/supersession audit; không có outcome `Yêu cầu bổ sung`.

### A-06 — Owner security

- Admin invite/revoke, Owner grant/transfer, organizer credential, recovery.
- Step-up bound exact change.
- Last-owner violation bị chặn trước confirmation.

Luồng activation/login/step-up/recovery tuân theo 3.5. Sau reset password, thay TOTP, revoke hoặc Owner transfer, UI hiển thị số session bị thu hồi và yêu cầu đăng nhập lại. Recovery code chỉ xuất hiện plaintext đúng một lần; không có action xem lại.

## 7. State presentation contract

Mỗi object detail có:

- Status chip + Vietnamese label
- Absolute time + relative time khi có deadline
- Provenance/actor summary
- Primary next action
- Secondary safe action
- Disabled action kèm explanation
- Timeline/audit-safe history

### 7.1 History projection theo quan hệ

- **Participant history:** chỉ event cần để hiểu lifecycle, deadline, logistics version, action của chính side và kết quả đã chia sẻ. Không hiển thị report author, private feedback/note/evidence, Admin reasoning nội bộ, provider payload/error, internal ID, session/authority event không liên quan.
- **Admin history:** hiển thị provenance và typed event phục vụ xử lý nhưng vẫn che secret/token/provider credential; private content chỉ cho đúng permission/case purpose.
- **Roster email recipient:** không có app timeline hay deep link yêu cầu quyền; chỉ nhận logistics snapshot/update/cancel.
- Khi một event bị ẩn, projection không tạo placeholder xác nhận event đó tồn tại. Context/profile khác không được suy ra từ timeline.

Loading dùng skeleton theo layout; empty state không dùng bảng trắng; errors phân `Có thể thử lại`, `Cần sửa dữ liệu`, `Cần Admin`, `Đã hết hạn`, `Không có quyền`.

## 8. Deadline behavior

- Countdown không là nguồn authority; boundary refresh từ server.
- Khi hết hạn, button biến thành next valid action, không chỉ disabled.
- Race response giữ draft input khi an toàn và giải thích authoritative state mới.
- Date/time luôn có `Asia/Ho_Chi_Minh`.

## 9. Notification

- Top bar có unread count theo active/all contexts.
- Notification item luôn ghi context, object, action/deadline.
- Email dùng cùng terminology, không chứa dữ liệu bị cấm theo recipient class.
- Delivery problem của roster member chỉ tạo một actionable notice cho leader.

Roster member không cần đăng nhập sản phẩm. Email/Calendar chỉ gồm tên cuộc họp, group/project name tối thiểu, giờ/múi giờ, hình thức, Meet link hoặc phòng, organizer/support, version và câu `Bạn nhận thông tin với tư cách thành viên; chỉ Leader mới có quyền thay đổi cuộc họp`. Update/cancel dùng cùng stable event identity. Khi gửi lỗi, Leader nhận một thông báo nêu member/email bị lỗi và action sửa roster/email; không chuyển lỗi này thành Admin queue nếu Leader chưa báo hỗ trợ.

## 10. Accessibility

- WCAG 2.2 AA cho app-authored UI.
- Skip link, semantic landmarks, heading hierarchy.
- Full keyboard cho navigation, weekly matrix, tables, tabs, dialogs.
- Form error summary focusable và linked tới field.
- Async result dùng polite/assertive live region phù hợp.
- Dialog trap/restore focus; destructive completion announce.
- 200% zoom giữ nội dung bằng controlled horizontal scroll ở matrix/table, không che action.
- Animation có pause/replay và reduced-motion static state.

## 11. Content rules

- Dùng glossary trong PRD.
- Không hiển thị raw enum hoặc provider error.
- Viết trực tiếp, tránh đổ lỗi: `Không thể hoàn tất vì trạng thái đã thay đổi` thay vì `Bạn thao tác sai`.
- Claim một phía phải có nhãn `Do ... báo cáo`.
- Fixture dùng badge `Dữ liệu mô phỏng phục vụ demo`.

## 12. Acceptance journeys

1. Landing → intent → OTP → context → dashboard.
2. Leader create → rank → select → invitation.
3. Candidate counter → leader accept → resource → confirmed.
4. Candidate accept in-person → room conflict/recovery.
5. Meeting end fixture → one-sided feedback → contradiction → Admin resolution.
6. Report → sanction → sanctioned-session → appeal → overdue/decision.
7. Import → stale preview → new preview → partial component commit.
8. Leader transfer during feedback window → pause → claim → resume.
9. Leader tự hủy trước 12 giờ → consequence preview → resource cleanup; yêu cầu hủy muộn bị từ chối → meeting vẫn giữ nguyên.
10. Recovery thua deadline sáu giờ → no-fault cancel → replacement meeting mới hoặc chain hết hạn sau 24 giờ.
11. Proposal problem → pause remaining time → Admin resolution → revalidate → resume hoặc terminal attribution.
12. Leader transfer hết 48 giờ không claimant → fail-closed → feedback clock tiếp tục/closure; former Leader không lấy lại quyền.
13. Invitation hết 36 giờ và counter hết 12 giờ tại đúng boundary → status/attribution/next action đúng; race response nhận authoritative state.
14. Sanction version → appeal eligible → review lock → overdue không đình chỉ → decision; sanction hết nhưng CTA vẫn có trong normal `Lịch sử xử lý và kháng nghị` đến ngày 30; expired filing window không còn CTA.
15. Wrong-context/back navigation và zero-context login không lộ object/role; session expiry khôi phục đúng safe draft rồi bắt review revision mới.
16. Slot matrix hoàn tất bằng keyboard/screen reader ở 1366×768, 200% zoom; focus, coordinates, state và batch result được announce.
17. Roster member nhận create/update/cancel logistics-only; delivery failure tạo đúng một actionable notice cho Leader.
18. Group-private note sau leader transfer vẫn thuộc group side; Leader mới xem được, former Leader bị deny.

## 13. Câu hỏi mở

Không có câu hỏi UX course-blocking. Provider-owned Google consent/Calendar screens và institutional handoff UX được chốt sau Architecture/policy gates.
