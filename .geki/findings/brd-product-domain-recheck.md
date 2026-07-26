# Phản biện độc lập BRD — Product/Domain

- Artifact: `_bmad-output/brd.md`
- SHA-256: `42c75abefea8c8ef550a36841a0d5a96d468433609511b92637d00f6cb9da690`
- Packet: `.geki/review/spec/brd.md-product-domain.json`
- Lens: value, stakeholder, domain rules, scope/YAGNI, feasibility
- Phạm vi bằng chứng: chỉ BRD được packet hợp lệ trỏ tới

## BRD-RC-01 — Mô tả account của thành viên nhóm tự mâu thuẫn

- Severity: High
- Requirement: Phải tách rõ “không có authority trong ngữ cảnh group” khỏi “không có application account”.
- Evidence: Bảng stakeholder định nghĩa thành viên nhóm là người “không có tài khoản ứng dụng” (dòng 60). BR-01 lại nói roster membership không bắt buộc account và cùng người đó vẫn có thể có account ở ngữ cảnh chuyên môn/quản trị khác (dòng 74). BP-01 tiếp tục dùng câu “không được cấp quyền đăng nhập nghiệp vụ” (dòng 127), có thể được hiểu là cấm login toàn account thay vì chỉ không cấp quyền group.
- Risk: PRD có thể vô hiệu hóa account mentor/admin hợp lệ chỉ vì cùng human xuất hiện trong roster, hoặc ngược lại cấp nhầm group authority cho một account chỉ vì email khớp roster.
- Recommendation: Chuẩn hóa một rule duy nhất: roster member không cần account và roster membership không cấp group authority; nếu human có account ở context khác thì account đó vẫn hoạt động nhưng không có quyền group trừ khi là leader đang active.
- Needs user decision: No.
- Confidence: High (0.99)

## BRD-RC-02 — Leader transfer nằm trong scope và acceptance nhưng không có business lifecycle

- Severity: Critical
- Requirement: Leader transfer phải có actor, trạng thái, deadline, quyền trong lúc chờ, kết quả thành công/thất bại và ảnh hưởng lên work đang mở.
- Evidence: BR-01 chỉ nói chuyển leader không chuyển ownership dữ liệu (dòng 75). BP-01 chỉ mô tả provision leader ban đầu và kết thúc bằng một leader active (dòng 120–129). Tuy nhiên leader transfer được liệt kê trong scope (dòng 343) và bắt buộc phải chạy thật hoặc demo bằng fixture ở cổng một tuần (dòng 409). Bảng thời gian không có deadline cho transfer (dòng 258–278), và danh sách cổng chỉ gộp sửa mã/giải thể group mà không nêu transfer claim (dòng 422).
- Risk: PRD phải tự đoán liệu leader cũ còn quyền trong lúc chờ, ai có thể hủy/thay lời mời, transfer hết hạn ra sao, pending invitation/meeting có bị đóng băng hay không, và có thể tồn tại hai leader đồng thời hay không.
- Recommendation: Thêm một BP riêng cho leader transfer: người khởi tạo/phê duyệt, target claim, deadline server, fail-closed authority trong lúc pending, resend/cancel/replace, success atomically revoke–activate, expiry, và xử lý request/invitation/meeting đang nhạy thời gian.
- Needs user decision: Yes.
- Confidence: High (1.00)

## BRD-RC-03 — Counter-proposal và late cancellation thiếu terminal rules

- Severity: High
- Requirement: Mọi quyết định có deadline phải nêu đủ action hợp lệ, precedence tại deadline và trạng thái sau accept/reject/timeout.
- Evidence: Candidate có thể counter-propose và group có 12 giờ phản hồi (dòng 174–176), nhưng BRD không nói group được accept/reject theo cách nào, original slots có mở lại không, timeout đóng invitation với reason gì, hay khi nào chọn candidate tiếp theo. Cooldown có nhắc `group counter-response timeout` (dòng 184) nhưng không định nghĩa terminal transition. Tương tự, bên trong 12 giờ người dùng “phải gửi LateCancellationRequest” (dòng 233–234), nhưng không nói meeting vẫn giữ nguyên cho đến khi Admin approve, Admin có thể deny ra sao, hay race với meeting start được xử lý thế nào.
- Risk: Hai implementation có thể tạo lifecycle khác nhau; một hệ thống có thể tự hủy ngay khi gửi request, mở lại slot cũ, hoặc tính timeout thành lỗi candidate dù BRD không chủ ý.
- Recommendation: Bổ sung decision table cho counter-proposal và late cancellation, gồm actor, accept/reject/deny, exact deadline, winner tại boundary, terminal state/reason, notification, reliability/cooldown attribution và resource effects.
- Needs user decision: Yes.
- Confidence: High (0.98)

## BRD-RC-04 — `outcome-disputed` là dead-end và meeting note chỉ tồn tại trong scope/timer

- Severity: Critical
- Requirement: Feedback dispute và meeting note cần ownership, visibility, deadline và terminal/resolution workflow đủ để PRD kiểm thử.
- Evidence: BP-08 chỉ dừng tại việc feedback mâu thuẫn mở `outcome-disputed` (dòng 240–246); không có actor giải quyết, evidence được xem, quyết định hợp lệ, deadline hay state kết thúc. Cổng mở chỉ hỏi visibility của feedback (dòng 423), không hỏi resolver/evidence/classification. “Note” nằm trong scope (dòng 347) và có thời gian chỉnh 7 ngày, giữ 180 ngày (dòng 275–276), nhưng BRD không định nghĩa ai sở hữu note, bên kia có thấy không, edit/correction/version hoạt động thế nào hoặc note liên quan feedback ra sao.
- Risk: PRD không thể xác định quyền đọc/ghi, kết thúc tranh chấp, retention effect hay acceptance tests; dữ liệu riêng tư có thể bị chia sẻ quá mức hoặc outcome bị treo vô thời hạn.
- Recommendation: Tách hai contract: (1) feedback/outcome dispute state machine với resolver, evidence boundary, decision provenance và cutoff; (2) meeting-note model với owner per side, visibility options, edit/version/correction rules và hành vi khi hết 7/180 ngày. Thêm các quyết định còn thiếu vào gate register.
- Needs user decision: Yes.
- Confidence: High (1.00)

## BRD-RC-05 — Ban cascade “theo policy” chưa đủ để bảo vệ aggregate không liên quan

- Severity: High
- Requirement: Hệ quả sanction phải cụ thể theo `group`, `mentor`, `investor` và theo lifecycle hiện tại.
- Evidence: BR-02 định nghĩa sanction có canonical subject và cascade theo đúng subject (dòng 82). BP-09 lại nói chung rằng ban “dừng request/invitation và hủy meeting tương lai theo policy” (dòng 248–256), không phân biệt group ban với supply-side ban, pending với accepted invitation, meeting đã bắt đầu với meeting tương lai, hoặc warning với ban. Gate chỉ giữ câu hỏi propagation giữa hai professional profiles (dòng 424), không chốt cascade cơ bản cho từng subject.
- Risk: Ban mentor có thể vô tình withdraw toàn bộ request của group và các candidate khác; ban group có thể không đóng đủ work phụ thuộc; meeting đã bắt đầu có thể bị retroactive cancel; resource/proposal access có thể bị bỏ sót.
- Recommendation: Thêm bảng cascade theo subject × lifecycle: warning, request, pending/accepted invitation, provisioning, confirmed future meeting, meeting đã bắt đầu, proposal grant, resource cleanup, notification và behavior khi lift/appeal. Giữ riêng quyết định cross-profile propagation.
- Needs user decision: Yes — cascade cơ bản phải được chốt; cross-profile propagation đã được ghi nhận là gate.
- Confidence: High (0.97)

## BRD-RC-06 — BO-01 chưa có success signal dù matching-quality proxy đang là gate

- Severity: High
- Requirement: Mục tiêu “kết nối đúng chuyên môn” phải có measure hoặc acceptance proxy traceable.
- Evidence: BO-01 yêu cầu danh sách đủ điều kiện và lý do phù hợp rõ ràng (dòng 30–32), nhưng bộ chỉ số chỉ đo conversion, feedback completion, time, response, terminal outcomes, waitlist, room và enforcement (dòng 363–374). Cổng 2 ngày chỉ yêu cầu leader “chọn ứng viên” (dòng 395–400), không yêu cầu kết quả ranked có relevance hoặc explanation đạt tiêu chí. BRD thừa nhận proxy chất lượng matching chưa được chọn (dòng 425).
- Risk: Sản phẩm có thể vượt toàn bộ success criteria dù ranking hầu như ngẫu nhiên, miễn là người dùng vẫn chọn ai đó và tạo được meeting.
- Recommendation: Giữ proxy là quyết định PRD-blocking và thêm placeholder metric/acceptance gắn BO-01: eligibility precision tối thiểu, explanation coverage, explicit relevance feedback hoặc proxy khác có cohort/denominator rõ.
- Needs user decision: Yes — chọn proxy.
- Confidence: High (0.98)

## BRD-RC-07 — Cổng một tuần tạo scope-feasibility risk nhưng không có đường cắt giảm

- Severity: High
- Requirement: Một kế hoạch course-bound phải phân biệt must-pass, seed/test-acceptable và stretch, đồng thời có hành vi khi external gate không đạt.
- Evidence: Cổng hai ngày yêu cầu vertical slice thật gồm import, auth, request, matching, negotiation và provisioning (dòng 391–400). Cổng một tuần tiếp tục bắt buộc feedback, admin dashboard, import, leader transfer, waitlist/cooldown, proposal problem, cancel/mode change, report/sanction/appeal, recovery, landing animation, BOM, audit, allowlist và cleanup (dòng 402–411). Trong khi đó Google capability và free-tier quota vẫn là gate chưa giải quyết (dòng 417–418), nhưng tiêu chí cuối không định nghĩa capability nào được fail-closed, thay thế bằng room, seed/test, hay bỏ khỏi submission khi gate thất bại.
- Risk: Scope có nhiều domain và integration độc lập hơn khả năng hấp thụ của một iteration một tuần; một external spike thất bại có thể làm toàn bộ “bản nộp chỉ đạt khi…” không đạt dù core value đã chạy. Nhóm cũng không có rule để tránh đầu tư vào break-glass, sanction, recovery và reconciliation trước khi core flow ổn định.
- Recommendation: Chốt tier rõ ràng: must-pass live core, must-exist nhưng có thể seed/test, và stretch. Với từng external gate, ghi fallback và ảnh hưởng acceptance cụ thể; nếu không có fallback miễn phí đã kiểm chứng, giảm scope thay vì để tiêu chí “hoàn chỉnh” nhưng bất khả thi.
- Needs user decision: Yes — ưu tiên/cắt giảm scope.
- Confidence: High (0.95)

## Tóm tắt

- Material findings: 7
- Critical: 2
- High: 5
- Needs user decision: 6
- Residual risk: Đây là phản biện product/domain trên đúng BRD của packet hiện tại; không thay thế review UX, security, architecture hoặc readiness.
