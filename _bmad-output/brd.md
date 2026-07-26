# Mentor Booking — Yêu cầu nghiệp vụ

## Siêu dữ liệu

- Trạng thái: đã phản biện và ổn định để làm PRD/UX; các cổng Architecture và handoff của trường vẫn mở
- Sản phẩm: Mentor Booking
- Bối cảnh: dự án số 3 trong hệ sinh thái hỗ trợ khởi nghiệp của Trường Đại học FPT
- Ngôn ngữ nghiệp vụ: tiếng Việt
- Nguồn quyết định:
  - `_bmad-output/product-brief.md`
  - Phiên đặc tả Geki tương tác từ 2026-07-24 đến 2026-07-26
  - Phép thử thủ công Calendar/Meet bằng tài khoản trường ngày 2026-07-26
- Artifact đầu vào: [`product-brief.md`](product-brief.md)
- Artifact đầu ra: [`prd.md`](prd.md), [`DESIGN.md`](DESIGN.md), [`EXPERIENCE.md`](EXPERIENCE.md), [`architecture.md`](architecture.md)

## 1. Tóm tắt điều hành

Mentor Booking giúp một nhóm sinh viên/nhóm khởi nghiệp tìm đúng mentor hoặc nhà đầu tư, thương lượng một khung giờ khả thi, thống nhất hình thức gặp, nhận tài nguyên họp trực tuyến hoặc phòng gặp trực tiếp, và ghi nhận kết quả sau buổi gặp.

Sản phẩm giải quyết ba điểm nghẽn:

1. Nhóm không biết ai phù hợp với lĩnh vực và nhu cầu của dự án.
2. Hai bên khó thống nhất lịch mà không bắt mentor/nhà đầu tư duy trì lịch rảnh hằng tuần.
3. Nhà trường thiếu một nguồn dữ liệu tập trung để theo dõi yêu cầu, lịch hẹn, mức độ phản hồi, kết quả gặp và các vấn đề cần xử lý.

Phiên bản khóa học là một website desktop/laptop, ngân sách dịch vụ bằng 0, dữ liệu nghiệp vụ chủ yếu là dữ liệu giả, nhưng các thao tác đăng nhập, gửi email, matching, phản hồi lời mời, đặt lịch và quản trị được trình diễn như người dùng thật.

## 2. Mục tiêu nghiệp vụ

### BO-01 — Kết nối đúng chuyên môn

Nhóm nhận được danh sách mentor/nhà đầu tư đủ điều kiện và có lý do phù hợp rõ ràng dựa trên loại hỗ trợ, lĩnh vực dự án, chuyên môn hoặc mối quan tâm đầu tư.

### BO-02 — Chuyển matching thành cuộc họp thực

Một kết nối chỉ được coi là được giao khi hai bên thống nhất đúng một thời điểm, mentor/nhà đầu tư chọn hình thức hợp lệ, và tài nguyên cuộc họp được cấp thành công.

### BO-03 — Ghi nhận kết quả thay vì chỉ tạo lịch

Sau giờ kết thúc, ít nhất một phía có thể ghi nhận buổi gặp đã diễn ra hoặc phía còn lại vắng mặt, kèm đánh giá/kết quả có nguồn gốc rõ ràng.

### BO-04 — Giảm công việc điều phối thủ công

Hệ thống tự động hóa xếp hạng, lời mời, thời hạn phản hồi, khóa lịch, phân phòng, thông báo và lịch sử trạng thái; admin chỉ can thiệp khi phê duyệt, lỗi vận hành, tranh chấp hoặc báo cáo.

### BO-05 — Tạo khả năng giám sát cho nhà trường

Admin có dashboard theo chủ thể để nhìn thấy lịch sử phản hồi, hủy lịch, kết quả, báo cáo, cảnh cáo, cấm và kháng nghị mà không tự động kết luận vi phạm.

### BO-06 — Chứng minh năng lực Harness

Bản demo phải thể hiện sản phẩm vận hành qua giao diện hoàn chỉnh và để lại bằng chứng Geki bền vững từ đặc tả, phản biện, readiness đến triển khai.

## 3. Các bên liên quan

| Bên liên quan | Vai trò nghiệp vụ | Quyền/nhu cầu chính |
|---|---|---|
| Nhóm sinh viên/khởi nghiệp | Bên có nhu cầu | Khai báo dự án, chọn ứng viên, đề xuất lịch, nhận logistics, phản hồi |
| Leader | Đại diện có quyền của nhóm | Thao tác thay mặt nhóm; quản lý roster; nhận lỗi gửi mail/link |
| Thành viên nhóm | Người thuộc roster nhưng không có group authority | Không cần account; nhận logistics theo roster đã duyệt. Nếu cùng người có account ở context khác thì context đó vẫn độc lập |
| Mentor | Bên cung cấp hỗ trợ | Xem lời mời, proposal, chọn/counter lịch, chọn hình thức, phản hồi |
| Nhà đầu tư | Bên cung cấp vốn/kết nối | Tương tự mentor nhưng matching theo mối quan tâm đầu tư |
| Admin | Vận hành | Duyệt hồ sơ, import, cấu hình, phòng, lỗi, báo cáo, chế tài |
| Owner | Quản trị danh tính đặc quyền | Mời/thu hồi admin, chuyển owner, bảo vệ quyền quản trị |
| Operator triển khai | Quyền khẩn cấp ngoài web | Bootstrap/recovery, cấu hình môi trường, xử lý sự cố triển khai |
| Nhà trường | Chủ sở hữu vận hành tương lai | Cung cấp chính sách, tài khoản tổ chức, dữ liệu và tích hợp hệ sinh thái |

## 4. Nguyên tắc mô hình nghiệp vụ

### BR-01 — Nhóm là một thực thể

- Mọi request, invitation, meeting và group-side feedback thuộc `group_id`.
- Chỉ leader có quyền thao tác trong ứng dụng.
- Một group active có ít nhất hai active roster members và đúng một active leader.
- Roster membership không cấp authority và không bắt buộc con người đó phải có account; cùng một người vẫn có thể có account ở một ngữ cảnh chuyên môn hoặc quản trị khác.
- Chuyển leader thay người đại diện, không chuyển quyền sở hữu dữ liệu nhóm.
- Một human account chỉ được đại diện tối đa một active group, không tự phê duyệt professional role và không được match với chính group mình đại diện.

### BR-02 — Hai vai trò cung cấp là riêng biệt

- Mentor và nhà đầu tư là hai ngữ cảnh chuyên môn khác nhau.
- Một người có thể có cả hai hồ sơ sau khi được duyệt riêng.
- Matching giữ nguồn gốc vai trò. `Sanction` luôn nhắm tới `subject_entity_type + subject_entity_id` là group, mentor hoặc investor và chạy cascade theo đúng subject.
- Nếu một human account có cả mentor và investor profile, sanction mặc định chỉ áp dụng profile bị báo cáo. Admin muốn mở rộng phải tạo sanction riêng cho profile còn lại, liên kết cùng case/evidence context và ghi lý do riêng; mỗi sanction được kháng nghị/gỡ độc lập.

### BR-03 — Sản phẩm là nguồn lịch chính

- Lịch, trạng thái, phòng, hủy và kết quả trong sản phẩm là authoritative.
- Google Calendar/Meet là projection/tài nguyên ngoài.
- Thay đổi trực tiếp trên Google không tự thay đổi lifecycle trong sản phẩm.

### BR-04 — Không bắt duy trì lịch rảnh định kỳ

- Mentor/nhà đầu tư không khai báo lịch rảnh hằng tuần.
- Nhóm đề xuất số lượng slot không giới hạn trong ma trận và horizon cho phép.
- Người nhận chấp nhận, counter-propose hoặc từ chối khi xem lời mời.

### BR-05 — Chỉ khóa đúng slot khi chấp nhận cuối

- Slot đề xuất không phải reservation.
- Chỉ slot được chấp nhận cuối cùng mới khóa nhóm, mentor/nhà đầu tư và phòng/tài nguyên tương ứng.

### BR-06 — Hình thức do phía cung cấp quyết định

- Mentor/nhà đầu tư chọn Online hoặc Trực tiếp trong tập mode hợp lệ.
- Nhóm không phê duyệt lại mode.
- Slot và mode được commit nguyên tử.

### BR-07 — Kết quả có nguồn gốc

- Một feedback hợp lệ đủ đóng luồng thông thường thành kết quả một phía.
- Feedback trái ngược mở tranh chấp; hệ thống không biến lời khai một phía thành sự thật chung.

### BR-08 — Admin quyết định, hệ thống không kết tội

- Dashboard và lịch sử hỗ trợ phán đoán.
- Không có ngưỡng tự động tạo vi phạm hoặc sanction.
- Một admin được quyền xử lý, cấm mềm và kháng nghị trong bản khóa học.

### BR-09 — Xác thực không đồng nghĩa với quyền

- Leader, mentor và investor đăng nhập bằng OTP email mới; OTP phải ngẫu nhiên mật mã, purpose/account-bound, hết hạn ngắn, chỉ dùng một lần theo commit nguyên tử, giới hạn số lần thử/resend và không làm lộ account.
- Session người dùng thường có idle timeout 24 giờ, absolute lifetime 7 ngày và tối đa 3 session đồng thời/account. Login/security change rotate session ID; logout thu hồi session hiện tại và `Đăng xuất tất cả thiết bị` thu hồi toàn bộ ordinary sessions.
- Login thứ tư atomically revoke ordinary session cũ nhất theo server issuance time trước khi commit session mới. Login/logout/logout-all/revocation serialize theo account session epoch; security revocation đã commit thắng login bắt đầu trước đó.
- Leader transfer, role revocation, recovery, sanction, account disable hoặc authority/access epoch change làm mất hiệu lực session authority tương ứng và thắng mutation concurrent tại commit.
- Mỗi lệnh mang rõ account, active role, active group/profile context và object scope. UI hiển thị context đang dùng, nhưng server luôn kiểm tra lại role, relationship, sanction/access epoch và authority epoch tại commit.
- Account đa vai trò không có implicit cross-context authority; ordinary OTP session không bao giờ có quyền Admin.

### BR-10 — Vòng đời group

- `group_id` bất biến và sở hữu toàn bộ lịch sử.
- Admin được sửa `group_code` bằng workflow có preview/audit; mã cũ được giữ lịch sử và không tái sử dụng.
- Group tồn tại xuyên nhiều request/course period cho đến khi Admin soft-dissolve.
- Soft dissolution thu hồi group authority, đóng draft/pending invitation, hủy future meeting qua cleanup/notification chuẩn và giữ nguyên lịch sử, sanction, appeal cùng actor provenance. Không có hard delete trong course scope.

## 5. Quy trình nghiệp vụ chính

### BP-01 — Provision nhóm và leader

1. Admin tải template CSV/XLSX hoặc dùng template chuẩn.
2. Uploader chọn rõ `snapshot` hoặc `delta`; mode là một phần của preview và không bao giờ được suy đoán từ file.
3. `snapshot` là toàn bộ roster dự kiến của scope group đã khai báo; omission chỉ tạo deactivation sau khi toàn scope validate thành công.
4. `delta` chỉ áp dụng các operation `add`, `update`, `deactivate` được ghi rõ; omission không có tác dụng.
5. Admin import roster chính thức có thể xác nhận sau preview; leader nộp snapshot/delta chỉ tạo proposal chờ Admin duyệt.
6. Hệ thống chuẩn hóa theo group, phát hiện lỗi và cho partial success theo conflict component.
7. Leader chứng minh quyền mailbox bằng OTP đúng email roster.
8. Hệ thống kích hoạt một leader duy nhất cho nhóm.
9. Thành viên roster không được cấp group authority; account ở context độc lập khác không bị vô hiệu.

Kết quả: một `group_id` có roster được duyệt và một leader có authority epoch hiện hành.

CSV/XLSX luôn là input không tin cậy. Upload bị giới hạn kích thước, row/cell count, decompressed size và parse time; file tạm được dọn deterministic. Parser chỉ nhận literal text cho authority-bearing field, chặn formula/DDE, macro/VBA, OLE/embed, external relationship/connection và OOXML part ngoài allowlist. Preview/confirmation bind source hash, parser/schema version, base revision và expiry; conflict component commit atomic/idempotent.

#### Chuyển leader

1. Admin xác nhận preview roster/manual change và mở đúng một transfer gắn với group, roster revision, target email và authority epoch.
2. Target có 48 giờ để claim bằng OTP đúng mailbox. Trong lúc pending không có hai leader đồng thời; mutation đại diện fail-closed và thao tác nhạy thời gian được chuyển Admin hỗ trợ.
3. Admin có thể resend trong cùng cửa sổ, hủy hoặc thay target. Expiry/cancel/replacement/new roster revision làm mọi claim artifact cũ mất hiệu lực và để group ở trạng thái không có representative cho đến một transfer mới.
4. Claim thành công atomically revoke leader cũ, activate leader mới và tăng authority epoch. Request, invitation, meeting và lịch sử vẫn thuộc `group_id`; session/action cũ không được commit sau epoch swap.
5. Leader cũ nếu còn trong roster trở thành member không có group authority; account của họ chỉ còn dùng được cho context độc lập khác nếu có.

### BP-02 — Provision mentor/nhà đầu tư

Có hai đường:

- Tự đăng ký: xác minh email bằng OTP, lưu draft `profile-completion-pending`, hoàn thiện hồ sơ rồi submit thành `requested`.
- Import hàng loạt: Admin tải CSV/XLSX, xem preview và xác nhận preapproval; recipient claim email, hoàn thiện field bắt buộc còn thiếu rồi mới active.

Mentor và investor là hai role assignment độc lập với lifecycle `invited`, `profile-completion-pending`, `requested`, `active`, `rejected`, `revoked`. Hồ sơ tối thiểu gồm identity/contact, organization/title, biography, expertise/industry taxonomy, mentoring/investment interests và supporting evidence/link theo template. Hồ sơ chỉ được matching khi đúng role assignment đã được duyệt và `active`.

Admin quyết định approve/reject/revoke với lý do. Rejected/revoked applicant chỉ được nộp application mới sau khi Admin chủ động reopen role đó. Bulk preapproval không bỏ qua mailbox claim/profile completion và không tự kích hoạt role còn lại của cùng account.

### BP-02A — Bootstrap và phục hồi quyền quản trị

1. Deployment Operator tạo đúng một Owner đầu tiên qua nghi thức bootstrap dùng một lần, fail-closed và chống chạy đua.
2. Owner mời Admin/Owner bằng email; người được mời tự đặt mật khẩu và đăng ký TOTP trước khi quyền có hiệu lực.
3. Sau TOTP proof, activation phát hành đúng một recovery-code set, chỉ hiển thị plaintext một lần và bắt buộc người dùng xác nhận đã lưu trước khi hoàn tất. Server chỉ giữ verifier được bảo vệ; replacement/recovery vô hiệu toàn bộ set cũ theo recovery epoch.
4. Chuyển Owner dùng lời mời hết hạn sau 24 giờ, yêu cầu MFA của cả bên trao và bên nhận, đồng thời không bao giờ được làm hệ thống mất Owner khả dụng cuối cùng.
5. Thu hồi Admin/Owner làm mất hiệu lực mọi session, recovery code và authority epoch liên quan.
6. Mất thiết bị TOTP yêu cầu mật khẩu hiện tại và một recovery code chưa dùng; quên mật khẩu yêu cầu mailbox OTP cùng TOTP hiện tại hoặc một recovery code chưa dùng.
7. Recovery atomically consume proof, thay factor/recovery-code set, tăng recovery epoch, thu hồi mọi session cũ, gửi thông báo bảo mật và chỉ hiển thị code set mới đúng một lần.
8. Trường hợp sole Owner mất toàn bộ yếu tố chỉ được phục hồi bằng nghi thức Operator bên ngoài ứng dụng có execution ID dùng một lần, target account/epoch, thời hạn, lý do và audit; nghi thức chỉ mở enrollment hữu hạn chứ không cấp thẳng authority hoặc tạo bypass tái sử dụng.

### BP-03 — Tạo yêu cầu matching

Leader khai báo:

- Tên đề tài/dự án
- Lĩnh vực
- Mô tả ngắn
- Link Google Drive proposal được cam kết là `.doc`, `.docx` hoặc `.pdf`
- Tìm mentor hay nhà đầu tư
- Mode nhóm hỗ trợ
- Các slot nhóm tham dự được

Trước lần gửi đầu, leader phải xác nhận quyền `Anyone with the link - Viewer`, định dạng và việc không thay proposal/link sau khi gửi.

Bản course cho phép leader/reporter dán Google Drive link tùy ý sau cảnh báo và acknowledgement rằng nền tảng không xác minh permission, content, safety, confidentiality, continued availability hoặc khả năng thu hồi URL đã bị copy. Đây là accepted course limitation; production giữ fail-closed cho đến khi có restricted document/evidence channel.

### BP-04 — Xếp hạng và chọn ứng viên

1. Hệ thống lọc eligibility.
2. Hệ thống xếp hạng và hiển thị lý do phù hợp trên từng suggestion.
3. Nhóm chọn một người.
4. Hệ thống chỉ có tối đa một lời mời active cho request.
5. Nếu lời mời đóng, nhóm có thể chọn người tiếp theo theo cooldown/opt-out.

Chọn candidate ghi suggestion đó là `relevant`; khi bỏ qua candidate, leader chọn nhanh một lý do `not-relevant` và có thể thêm note. Dashboard báo relevance rate trên các suggestion đã được đánh giá trong initial result set và báo evaluation coverage riêng; suggestion chưa đánh giá không bị tính là không phù hợp.

### BP-05 — Phản hồi lời mời

- Thời hạn candidate: 36 giờ sau dispatch.
- Slot do nhóm đề xuất bắt đầu ít nhất 48 giờ sau dispatch.
- Candidate có thể:
  - Chấp nhận một slot và chọn mode
  - Counter-propose slot; nhóm có 12 giờ phản hồi
  - Từ chối có lý do
  - Báo proposal-link problem

Proposal problem tạm dừng invitation một lần, chuyển admin xử lý tối đa 24 giờ và không ảnh hưởng reliability của candidate.

Counter-proposal thay thế offered-slot phase và thời hạn invitation còn lại. Nhóm chỉ được chấp nhận đúng một counter slot hoặc từ chối:

- Chấp nhận revalidate và khóa atomically slot + mode + hai phía trước khi provisioning.
- Từ chối đóng invitation của candidate; original offered slots không mở lại.
- Không phản hồi trước exact deadline 12 giờ đóng invitation với group-caused timeout và áp cooldown bảy ngày; candidate không bị ảnh hưởng reliability.
- Commit tại đúng boundary dùng thời gian server và compare-and-set invitation version; transition deadline đã commit thắng action đến muộn.

#### Cooldown và opt-out

- Candidate rejection, candidate non-response thật, group withdrawal sau dispatch hoặc group counter-response timeout tạo cooldown bảy ngày cho cùng group–candidate.
- Candidate có thể opt out khỏi group trong 30 ngày.
- Admin chỉ override cooldown hệ thống với lý do audit; không được tự gỡ opt-out do candidate đặt.
- Pre-delivery/system failure không tạo candidate liability hoặc cooldown.

#### Proposal-problem review

- Chỉ một pause cho mỗi declaration–candidate.
- Admin dismiss/resume phần thời gian còn lại hoặc đóng group-caused `proposal-unavailable`.
- Khi resume, mọi slot được kiểm tra lại lead time/horizon/conflict.
- Hết 24 giờ hoặc không còn slot hợp lệ thì đóng group-caused; candidate reliability không bị ảnh hưởng.

#### Waitlist

- Khi không còn candidate mới phù hợp, request vào waitlist 14 ngày.
- Re-evaluate khi profile đủ điều kiện được duyệt/thay đổi và bằng scheduled catch-up có giới hạn.
- Tìm thấy candidate chỉ đưa request về pending selection, không tự dispatch.
- Gửi midpoint/final reminder; exact deadline chuyển `expired`.
- Group được withdraw hoặc copy/revise/resubmit; không tự gia hạn.

### BP-06 — Cấp tài nguyên cuộc họp

#### Online

- Ưu tiên tài khoản organizer trung tâm.
- Tạo Calendar event và Meet link.
- Nếu OAuth/API central thất bại ở Architecture spike, chỉ bật delegated authorization cho mentor/nhà đầu tư sau exact-account spike với least OAuth scopes, explicit consent, token được bảo vệ, revoke/departure handling và cleanup test.
- Nếu không có online contract hoạt động, Online bị loại khỏi mode tương lai.

#### Trực tiếp

- Phân phòng từ room pool, không double-book.
- Nếu không có phòng, đề xuất Online và chờ mentor/nhà đầu tư xác nhận.

Meeting chỉ thành `confirmed` khi tài nguyên dùng được đã commit.

Mỗi resource workflow dùng external ID ổn định, idempotency key, meeting/provisioning generation, atomic room conflict guard, bounded retry, compensation và orphan cleanup. Database vẫn authoritative; external drift được phát hiện và hoặc khôi phục projection, hoặc đưa thay đổi qua flow sản phẩm có authority/consent. Online capability có một trong bốn trạng thái: `unvalidated`, `central-enabled`, `delegated-enabled`, `unavailable`.

### BP-06A — Provisioning recovery

1. Sau ba retry thất bại, meeting vào `provisioning-failed` và mở recovery incident; accepted pairing được giữ nguyên.
2. Admin có thể retry, gắn manual HTTPS link unique-per-meeting thuộc provider allowlist và chứng minh được quyền truy cập của attendee mix mà không server-fetch URL tùy ý, cấp room ngoài pool có canonical ID + interval conflict lock + reservation attestation, hoặc điều phối slot/mode mới.
3. Thay slot cần hai phía chấp nhận; same-slot mode recovery do mentor/nhà đầu tư chọn và group được thông báo.
4. Nếu chưa recovery trước mốc sáu giờ, meeting gốc bị hủy no-fault, mọi resource được dọn và pairing có 24 giờ chọn replacement slot.
5. Replacement thành công tạo meeting mới, không hồi sinh meeting đã hủy.
6. Hết 24 giờ không có slot thì incident đóng failed, không tính lỗi participant; group có thể tạo request mới.

### BP-07 — Thay đổi và hủy

- Tự hủy khi còn ít nhất 12 giờ, bắt buộc lý do.
- Bên trong 12 giờ, mỗi phía chỉ có một `LateCancellationRequest` active, bắt buộc lý do; meeting vẫn giữ nguyên cho đến khi Admin phê duyệt.
- Admin phê duyệt chỉ khi request vẫn `pending`, meeting vẫn cancellable và server `now < authoritative_start`; approval hủy meeting, giải phóng resource và gửi một bộ thông báo khẩn idempotent. Denial giữ nguyên meeting và ghi lý do.
- Tại `now >= authoritative_start`, mọi request pending chuyển `expired-at-start`; không được phê duyệt hồi tố. Request cạnh tranh còn lại trở thành `superseded-by-cancellation` khi một request thắng.
- Mentor/nhà đầu tư tự đổi mode trước 12 giờ.
- Từ 12 giờ đến trước 6 giờ, chỉ admin đổi mode vì sự cố.
- Trong 6 giờ cuối, mode bất biến.
- Mọi thay đổi giải phóng/cấp tài nguyên theo phiên bản và idempotent.

### BP-08 — Kết quả sau họp

1. Sau giờ kết thúc, meeting vào `awaiting-feedback`.
2. Leader và mentor/nhà đầu tư có thể gửi feedback riêng.
3. Một feedback tạo kết quả một phía.
4. Feedback tương thích có thể đưa về kết quả thống nhất.
5. Feedback mâu thuẫn mở `outcome-disputed`.

Outcome luôn giữ provenance: claim một phía phải được gắn nhãn, không tự động biến thành sự thật chung và không được trung bình hóa rating/note của hai bên.

Outcome/status và provenance được hiển thị cho cả hai phía. Rating, private feedback comment và feedback evidence chỉ phía viết cùng Admin có quyền xem; meeting note chia sẻ là contract riêng.

Khi feedback mâu thuẫn hoặc hai phía cùng tố nhau no-show, một Admin xem hai submission cùng declared evidence links rồi ghi một kết luận có lý do: `completed`, `no-show` đối với phía được xác định, hoặc `insufficient-evidence`. `significantly-late` chỉ là dữ liệu feedback/report, không tự động trở thành no-show.

Mỗi phía được submit feedback đến hết bảy ngày sau authoritative meeting end. Bản đã submit chỉ được amend trong 24 giờ đầu và không vượt cutoff bảy ngày; mọi version giữ bất biến. Khi approved leader transfer vào pending, hệ thống snapshot/pause thời gian submit/amend còn lại của group tối đa 48 giờ. Claim thành công resume cho leader mới; expiry/cancel resume mà không tạo lời khai thay nhóm từ Admin. Submit/amend compare-and-set feedback version, cutoff và group authority epoch để transfer/cutoff thắng action đến muộn. Accepted mentor/investor giữ historical object-scoped authority qua revoke/sanction đến cutoff; account disable vẫn chặn login. Sau cutoff participant không thể submit/amend, nhưng Admin vẫn được resolve dispute đã mở.

#### Meeting note

- Group và mentor/investor mỗi phía sở hữu một note riêng; không bên nào sửa note của bên kia.
- Mặc định `private-admin`: chỉ phía viết và Admin được xem. Tác giả có thể chọn `shared-counterparty`; version đã chia sẻ không thể thu hồi và phía kia được thông báo.
- Mỗi edit tạo version bất biến. Tác giả được edit trong bảy ngày sau giờ kết thúc, sau đó chỉ được thêm correction append-only đến mốc retention 180 ngày.
- Thành viên roster không có account không nhận note. Admin access/search/export note phải theo scope, có mục đích và audit.

### BP-09 — Báo cáo, sanction và kháng nghị

- Policy report phải có nội dung văn bản.
- Evidence Drive link là tùy chọn, append-only và không được nền tảng xác minh.
- Admin xem lịch sử và đưa quyết định.
- Sanction gồm cảnh cáo, cấm tạm thời hoặc cấm vô thời hạn.
- Cấm là khóa mềm nhưng dừng request/invitation và hủy meeting tương lai theo policy.
- Chủ thể bị cấm vẫn thấy lý do, thời hạn và gửi kháng nghị.
- Gỡ cấm không khôi phục công việc đã hủy.

Sau sanction, account có thể xác thực vào `sanctioned-session` theo đúng context bị cấm. Session này chỉ cho phép xem notice, recovery, gửi/xem appeal, support, logout và đóng historical work đã bắt đầu trong cutoff hợp lệ; nó không cho phép scheduling, proposal access, roster authority, invitation hay tạo work mới. Context khác không bị sanction vẫn authorize độc lập.

Cascade cơ bản khi ban một subject:

- Nếu subject là group, draft/request và dependent invitation dừng với enforcement reason.
- Nếu subject là mentor/investor, chỉ invitation/meeting tham chiếu đúng professional profile bị đóng; group request quay lại candidate selection hoặc waitlist khi còn hợp lệ, không bị withdraw chỉ vì một supply profile.
- Provisioning và confirmed future meeting của subject bị hủy bằng workflow idempotent; Calendar/room/time hold/proposal grant được giải phóng hoặc thu hồi.
- Meeting đã bắt đầu và outcome/feedback/report liên quan vẫn là historical work có quyền đóng luồng theo scope hẹp.
- Counterparty nhận public reason tối thiểu; chi tiết allegation/sanction chỉ tới người có quyền.
- Gỡ hoặc hết ban chỉ khôi phục capability đang còn hợp lệ, không hồi sinh request, invitation, meeting hoặc proposal grant đã đóng.

#### Appeal

- Mỗi sanction version có tối đa một appeal active với trạng thái `submitted`, `under-review`, `decided`.
- Appeal được submit khi sanction còn active và đến 30 ngày sau khi sanction kết thúc/gỡ; indefinite sanction luôn appealable khi còn active.
- Appeal submit idempotent. Appellant chỉ được version-edit/withdraw khi `submitted`; vào `under-review` thì khóa edit. `decided` hoặc withdrawn không được resubmit cùng sanction version; sanction version mới có eligibility riêng.
- Appeal không tạm dừng sanction. Bảy ngày là operational SLO: khi quá hạn, case được đánh dấu overdue, alert/reassign vào Admin/Owner queue và tiếp tục aging; không auto-deny. Một Admin có capability xem template, explanation và evidence được phép rồi quyết định `uphold`, `shorten`, `narrow` hoặc `lift`; appeal không được tăng sanction.
- Evidence có thể làm nặng hơn phải mở allegation mới/amended riêng, không sửa ngầm appeal hiện tại.
- Decision ghi lý do, actor, time, sanction version và gửi notice; gỡ/thu hẹp sanction không hồi sinh work đã đóng.

## 6. Quy tắc thời gian

| Quy tắc | Giá trị khóa học |
|---|---:|
| Horizon đặt lịch | 30 ngày |
| Candidate phản hồi invitation | 36 giờ |
| Lead time slot nhóm đề xuất | 48 giờ |
| Nhóm phản hồi counter-proposal | 12 giờ |
| Lead time slot counter | 24 giờ từ lúc counter |
| Tự hủy | Trước ít nhất 12 giờ |
| Admin đổi mode vì sự cố | Từ 12 giờ đến trước 6 giờ |
| Khóa mode tuyệt đối | 6 giờ cuối |
| Admin xử lý proposal problem | 24 giờ |
| Waitlist | 14 ngày |
| Recovery phải xong | Trước 6 giờ |
| Chọn slot thay thế sau lỗi hệ thống | 24 giờ |
| Proposal link sau meeting | 30 ngày, best effort |
| Submit feedback | Trong 7 ngày sau meeting end |
| Amend feedback | Trong 24 giờ sau submit và không vượt cutoff 7 ngày |
| Chỉnh meeting note | 7 ngày |
| Giữ nội dung note | 180 ngày |
| Submit appeal | Khi sanction active và 30 ngày sau khi kết thúc/gỡ |
| Admin target xử lý appeal | 7 ngày |
| Ordinary session idle / absolute | 24 giờ / 7 ngày |

Mọi deadline dùng thời gian server và timestamp authoritative lưu/so sánh bằng UTC. Bản course cố định hiển thị `Asia/Ho_Chi_Minh` với định dạng `vi-VN`; Calendar projection ghi timezone này rõ ràng.

## 7. Năng lực vận hành

### OC-01 — Cấu hình

Admin quản lý:

- Ma trận ngày/slot và version hiệu lực
- Taxonomy lĩnh vực/chuyên môn/mối quan tâm
- Room pool và capacity
- Organizer/capability trạng thái
- Template/import

### OC-02 — Action queue

Admin cần một hàng đợi hợp nhất nhưng phân loại:

- Hồ sơ chờ duyệt
- Import conflict
- Proposal-link problem
- Provisioning incident
- Late cancellation
- Policy report/enforcement case
- Appeal
- Delivery/support escalation

### OC-03 — Lịch sử chủ thể

Dashboard của group, mentor hoặc investor hiển thị:

- Invitation và response
- Meeting/cancellation/no-show claims
- Feedback/report
- Warning/sanction/appeal
- Timeline hành động admin

### OC-04 — Audit

Audit phải append-only, có actor, actor role/context, thời gian server, nguồn, correlation ID, subject, hành động, lý do và kết quả. Tối thiểu phải ghi nhận:

- Login success/failure, OTP issue/use/lockout, session issue/rotate/revoke và authorization denial
- Admin invite/activation, password/TOTP/recovery, bootstrap và Operator break-glass
- Authority/role, import, roster và leader transfer
- Request/invitation/meeting transition, provisioning, reconciliation và notification delivery
- Fixture create/arm/disarm/cleanup và mọi thay đổi egress allowlist
- Drive-reference submit/access/status, report/sanction/appeal và thay đổi cấu hình
- Audit read/search/export

Chỉ backend/service role chuyên biệt được ghi qua append-only path; quyền đọc/export phải purpose- và scope-bound và bản thân hành động đọc cũng được audit. Nội dung nhạy cảm, OTP/TOTP secret, recovery code, OAuth token và access-bearing URL không được sao chép vào general audit.

### OC-05 — Bill of materials 0 đồng

Trước khi triển khai phải có một bảng dịch vụ có ngày xác minh, chủ tài khoản, bước thiết lập, quota miễn phí, khối lượng demo dự kiến, phần dư an toàn, smoke test, giới hạn cảnh báo và cách dọn dữ liệu. Không được có paid fallback tự động; nếu quota không đủ thì capability liên quan phải fail-closed hoặc chuyển sang phương án miễn phí đã được kiểm chứng.

### OC-06 — Fixture và egress demo

- Fixture chỉ do Deployment Operator tạo bằng deployment-only command bị vô hiệu ngoài course mode; Admin UI không có quyền tạo lifecycle state tùy ý.
- Fixture chỉ target immutable demo cohort riêng, có provenance và nhãn bất biến, không được cascade sang non-fixture subject/resource.
- Fixture bị loại khỏi ordinary KPI, reliability và enforcement history nhưng vẫn chạy state-machine, authorization, validation và audit thật từ seeded state.
- Outbox bên ngoài của fixture mặc định bị chặn. Chỉ một demo cohort cụ thể mới được arm bằng allowlist email/organizer chính xác và phải có bước disarm/cleanup sau buổi demo.
- Không được dùng fixture để vượt qua role approval, authentication hoặc authorization.

### OC-07 — Bù trừ và đối soát tích hợp

Calendar/Meet và room provisioning phải có idempotency key, generation, trạng thái từng bước, retry hữu hạn, compensation và orphan cleanup. Job đối soát phát hiện resource thiếu, thừa hoặc lệch so với meeting authoritative; hệ thống hoặc khôi phục projection an toàn, hoặc mở incident cho Admin thay vì âm thầm xác nhận meeting không dùng được.

### OC-08 — Cleanup và retention bản course

| Loại dữ liệu/tài nguyên | Quy tắc |
|---|---|
| Calendar/Meet và external demo resource | Xóa/hủy trong 24 giờ sau live demo; giữ domain/audit record |
| Fixture domain content | Xóa trong 7 ngày sau final evaluation; giữ non-content tombstone đến mốc audit |
| Canonical proposal URL | Xóa khi hết 30-day post-terminal access |
| Canonical evidence URL | Chỉ bắt đầu đếm 30 ngày sau khi appeal-eligibility cuối cùng hết và mọi appeal terminal; appeal commit thắng cleanup race; giữ internal reference/status tombstone |
| Meeting-note content/version | Giữ 180 ngày rồi xóa/ẩn danh bất khả nghịch |
| Feedback/rating/private comment, report/allegation, sanction/appeal content và ordinary non-fixture domain record | Giữ khi active và đến 180 ngày sau terminal boundary; sau đó xóa/redact/pseudonymize, giữ minimum non-content tombstone |
| General/security audit và test-account identifier | Giữ 180 ngày; sau đó xóa/pseudonymize, chỉ giữ minimum referential tombstone |

Cleanup phải idempotent, có audit, không phá open-case/appeal deadline và được tính vào BOM/quota 0 đồng.

## 8. Phạm vi bản khóa học

### Trong phạm vi

- Landing page tiếng Việt nhận diện FPT bằng bảng màu/hình học nguyên bản, không dùng logo FPT; gồm hero động, vấn đề, cách hoạt động, lợi ích theo vai trò và CTA cuối trang
- Không có khối số liệu trên landing; CTA `Đăng nhập` xuất hiện ở góc phải thanh trên cùng và cuối trang, cùng đưa người dùng tới bộ chọn ba lối vào
- Desktop/laptop light theme
- OTP ordinary users; password + TOTP admin
- CSV và Excel import
- Role approval và leader transfer
- Request, matching, invitation, negotiation
- Online/room provisioning
- Notification/email/Calendar
- Feedback, note, report, sanction, appeal
- Dashboard theo vai trò và admin
- Seeded exception states có nhãn rõ ràng

### Ngoài phạm vi

- Mobile/phone UI và phone QA
- Hạ tầng video call riêng
- Thanh toán/đầu tư, hợp đồng, equity, legal due diligence
- CRM dài hạn
- AI tự quyết định đầu tư
- Tự chấp nhận thay mentor/nhà đầu tư
- Drive file upload/scanning trong ứng dụng
- Ghi âm/transcript/Meet artifact management
- Thay email chính

## 9. Chỉ số nghiệp vụ

Không có KPI production bắt buộc cho chứng chỉ. Hệ thống vẫn thiết kế để đo:

- Tỷ lệ request thành meeting confirmed
- Relevance rate trên suggestion đã được leader đánh giá trong initial result set
- Evaluation coverage của initial result set và fit-explanation coverage
- Tỷ lệ confirmed meeting có ít nhất một feedback
- Thời gian từ request đến confirmed
- Response rate và thời gian phản hồi
- Rejection/cancellation/expiry/no-show claim
- Waitlist/rematch/external resolution
- Thành công phân phòng
- Tuổi case, kết quả sanction/appeal

Dữ liệu fixture bị loại khỏi KPI thật.

## 10. Ràng buộc và phụ thuộc

- Tổng chi phí dịch vụ: 0 đồng.
- Supabase free tier là backend/database target.
- Website dùng free hosting/subdomain.
- Email provider phải có free tier đủ cho demo.
- Google organizer/API phải qua Architecture spike.
- Demo egress chỉ cho tài khoản test allowlist.
- Mọi nội dung do ứng dụng viết dùng tiếng Việt.
- Không dùng logo FPT chính thức.

## 11. Tiêu chí thành công khóa học

### Cổng 2 ngày — Luồng chính trình diễn được

Trong hai ngày đầu, ưu tiên một vertical slice thật từ đăng nhập đến meeting logistics:

1. Admin import/kích hoạt group và supply profile.
2. Người dùng đăng nhập thật bằng đúng cơ chế.
3. Leader tạo request, thấy ranked fit explanation, chọn hoặc đánh dấu suggestion phù hợp/không phù hợp với denominator đúng.
4. Candidate phản hồi và chốt slot + mode.
5. Hệ thống cấp Meet hoặc phòng.
6. Meeting được hiển thị đúng logistics.

### Cổng 1 tuần — Phạm vi khóa học hoàn chỉnh

Bản nộp cuối tuần chỉ đạt khi cổng 2 ngày vẫn hoạt động và:

7. Một trạng thái `awaiting-feedback` được seed có nhãn và nhận feedback thật.
8. Admin nhìn thấy lifecycle trên dashboard tiếng Việt hoàn chỉnh.
9. Không dùng paid service hoặc hidden role bypass.
10. Các luồng import, leader transfer, waitlist/cooldown, proposal problem, hủy/đổi mode, report/sanction/appeal và recovery được chạy thật hoặc trình diễn bằng fixture cô lập có nhãn.
11. Landing đáp ứng đúng cấu trúc, CTA, animation/fallback và ràng buộc desktop đã chốt.
12. BOM 0 đồng, allowlist egress, audit tối thiểu và cleanup demo đều vượt qua gate.

Tất cả thao tác được trình diễn qua chính UI và authorization thật. Fixture chỉ được đặt người dùng vào điểm bắt đầu của state khó chờ bằng thời gian thực (ví dụ `awaiting-feedback`, expiry hoặc recovery incident); từ điểm đó, transition, quyền, validation, notification nội bộ và audit vẫn chạy bằng logic sản phẩm thật. External egress của fixture chỉ chạy khi demo cohort được arm rõ ràng.

## 12. Câu hỏi mở và cổng phụ thuộc

### Cổng phải giải quyết trước Story tương ứng

1. Google central organizer OAuth/API spike có thành công không?
2. Free-tier provider bill of materials và quota có đủ cho demo không?
3. Chính sách retention/audit của trường khi handoff là gì?
4. Contract chia sẻ dữ liệu với tám dự án còn lại là gì?

### Được hoãn sau bản khóa học

- Tích hợp nhân sự/roster chính thức
- Evidence channel bảo mật production
- Production scanner/quarantine
- Chính sách pháp lý/retention đầy đủ
- Mobile

### Cổng handoff/production fail-closed

Bản course deployment không được promote nguyên trạng thành hệ thống của trường và không được tiếp nhận real institutional data cho đến khi owner phía trường phê duyệt data classification, account ownership, retention/deletion/legal hold, support/investigator access, secure document/evidence channel, official roster source, backup/recovery, incident response và contract liên dự án. Production phải dùng môi trường sạch hoặc migration có kiểm soát; trạng thái chưa chốt mặc định là block.

## 13. Quyết định nguồn

- Nhóm là aggregate có tối thiểu hai thành viên active và đúng một leader có quyền; tồn tại đến khi Admin soft-dissolve.
- `group_id` bất biến; Admin được sửa `group_code` có audit và mã cũ không tái sử dụng.
- Import có hai mode khai báo rõ `snapshot`/`delta`; leader submission luôn chờ Admin duyệt.
- Mentor/nhà đầu tư không duy trì lịch rảnh định kỳ.
- 36 giờ phản hồi, 48 giờ lead time, 12 giờ counter response.
- Mentor/nhà đầu tư chọn mode.
- Một feedback đủ tạo kết quả một phía; outcome/status chia sẻ cho hai phía, còn rating/private comment/evidence chỉ tác giả và Admin thấy.
- Một Admin giải quyết outcome dispute thành completed, identified-side no-show hoặc insufficient-evidence.
- Sanction professional profile mặc định không tự lan sang profile còn lại; mở rộng cần sanction riêng có lý do.
- Matching proxy dùng fit explanation, leader relevance feedback và evaluation coverage.
- Course hiển thị `Asia/Ho_Chi_Minh`, lưu/so sánh instant bằng UTC.
- Feedback submit 7 ngày, amend 24 giờ nhưng không vượt cutoff; authority lịch sử đi theo leader active và accepted professional.
- Appeal được submit khi sanction active và 30 ngày sau khi kết thúc; Admin target xử lý 7 ngày, không suspend sanction.
- Ordinary session idle 24 giờ, absolute 7 ngày, tối đa 3 session/account.
- External resource cleanup 24 giờ; fixture 7 ngày; proposal/evidence URL theo 30-day rule; note/audit 180 ngày.
- Admin có quyền xử lý/cấm mềm/kháng nghị trong course scope.
- Proposal/evidence dùng Drive link; không upload file.
- UI desktop/laptop tiếng Việt, light theme, không logo FPT.
- Landing có hero động, không có khối số liệu; CTA `Đăng nhập` ở góc phải thanh trên cùng và cuối trang cùng mở/focus role chooser.
- Demo dùng tài khoản thật, fixture chỉ cho state khó chờ thời gian.
