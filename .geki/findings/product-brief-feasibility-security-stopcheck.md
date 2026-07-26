# Product Brief — Feasibility/Security Stop-check

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `b53555c27d6cf70c2129694d104f67ee5029a2b439715050e8e165bc3d9b3f53`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `e8532989e72840f1efdac5b6d91de93118811bbd5ce1852cf3256ceb9aae5aac`
- Scope: feedback 7d/amend 24h, historical authority, appeal timing, ordinary sessions, cleanup/retention

## Finding PBSTOP-01 — Pending leader transfer có thể làm mất feedback window

- **Severity:** High
- **Requirement:** Xác định authority và cutoff behavior khi group không có active leader trong 48-hour transfer window.
- **Evidence:** Dòng 375 nói representative mutations fail-closed trong lúc transfer pending và time-sensitive work chuyển Admin hỗ trợ. Dòng 682 chỉ cho active leader submit/amend feedback trong bảy ngày, amend 24 giờ và chuyển remaining authority cho leader mới sau transfer thành công. Không có rule cho Admin submit/amend thay group, pause deadline, hoặc preserve một submission đang race với transfer/cutoff.
- **Risk:** Feedback/amendment window có thể hết trong khi không ai có group-side authority. Nếu Admin tự nhập thay, provenance có thể biến lời Admin thành lời group; nếu action cũ commit sau epoch swap, former leader vẫn thay đổi historical outcome.
- **Recommendation:** Chọn một contract rõ: deadline không pause và group chấp nhận mất window; hoặc Admin chỉ ghi một support-mediated, actor-attributed submission; hoặc pause có giới hạn. Submission/amendment phải compare-and-set server cutoff, feedback version và current group authority epoch; transfer/cutoff thắng action đến muộn.
- **User decision required:** Yes — chọn behavior trong pending transfer.
- **Confidence:** High

## Finding PBSTOP-02 — Appeal có SLA mục tiêu nhưng không có bounded resolution

- **Severity:** High
- **Requirement:** Định nghĩa uniqueness, overdue escalation và terminal closure cho appeal.
- **Evidence:** Dòng 899 cho submit appeal khi sanction active hoặc trong 30 ngày sau end/lift và Admin “targets” quyết định trong bảy ngày; overdue chỉ được hiển thị, không suspend sanction. Artifact không giới hạn số appeal active cho cùng sanction version, không nêu reassignment/escalation hoặc closure khi Admin không quyết định.
- **Risk:** Một subject có thể tạo appeal trùng/lặp hoặc appeal nằm pending vô hạn. Indefinite sanction tiếp tục áp dụng không có bounded review, còn cleanup evidence ở dòng 804 chờ mọi appeal đóng nên retention cũng có thể bị giữ vô hạn.
- **Recommendation:** Cho tối đa một active appeal mỗi sanction version, idempotent submit, state/version guard và quy tắc resubmit sau decision. Sau bảy ngày phải escalate/reassign và tiếp tục aging; không auto-deny, nhưng cần owner và terminal decision/withdrawal workflow để appeal không treo vô hạn.
- **User decision required:** Yes — chốt retry/resubmit và overdue escalation policy.
- **Confidence:** High

## Finding PBSTOP-03 — Giới hạn ba ordinary sessions chưa có admission rule nguyên tử

- **Severity:** Medium
- **Requirement:** Quy định behavior của login thứ tư và race giữa các login/logout/revocation.
- **Evidence:** Dòng 139 đặt idle 24 giờ, absolute bảy ngày và tối đa ba active sessions/account, có current/all-device logout và epoch revocation. Không nêu login thứ tư bị từ chối hay revoke session nào, cũng không yêu cầu serialize concurrent logins với logout-all hoặc security change.
- **Risk:** Hai login đồng thời có thể tạo hơn ba session; eviction tùy implementer có thể đăng xuất thiết bị mới/đang dùng không dự đoán được. Login race với logout-all hoặc sanction có thể tạo session sống sau revocation.
- **Recommendation:** Chọn reject-new hoặc atomically revoke session cũ nhất theo server issuance time; thực thi dưới account session epoch/lock. Login commit phải recheck account/role/access epoch và logout-all/security revocation phải thắng mọi login bắt đầu trước đó.
- **User decision required:** Yes — chọn reject-new hay revoke-oldest.
- **Confidence:** High

## Finding PBSTOP-04 — Evidence cleanup có thể chạy trước late appeal và matrix bỏ sót domain content

- **Severity:** High
- **Requirement:** Tính appeal eligibility window vào retention trigger và bao phủ toàn bộ sensitive domain content.
- **Evidence:** Dòng 799–806 xóa evidence URL 30 ngày sau khi case và mọi appeal đóng. Dòng 899 vẫn cho nộp appeal đến 30 ngày sau sanction end/lift. Nếu case đã đóng và chưa có appeal, cleanup clock có thể chạy song song với cửa sổ tạo appeal tương lai. Matrix cũng không đặt retention cho feedback/rating/private comment, report/allegation text, sanction/appeal explanation và ordinary non-fixture domain records.
- **Risk:** Evidence URL có thể bị xóa đúng lúc late appeal hợp lệ cần tham chiếu; hoặc pending/late appeal giữ dữ liệu vô hạn. Các content class không có hàng retention có thể tồn tại vô hạn dù matrix tuyên bố deterministic.
- **Recommendation:** Evidence cleanup bắt đầu chỉ sau khi appeal eligibility window cuối cùng hết và mọi appeal đã terminal, rồi mới cộng 30 ngày. Thêm hàng riêng cho feedback, report/allegation, sanction/appeal content và ordinary domain records với delete/redact/pseudonymize/tombstone result; cleanup worker phải compare-and-set retention state để appeal mới thắng deletion race.
- **User decision required:** Yes — chốt retention của các content class còn thiếu.
- **Confidence:** High

## Stop result

Bốn finding trên là residual material trong năm policy được yêu cầu. Không có finding ngoài phạm vi stop-check.
