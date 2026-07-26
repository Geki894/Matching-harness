# BRD — Phản biện Product/Domain cuối

- Artifact: `_bmad-output/brd.md`
- SHA-256: `59de67ffabd18ac6c80de77456bd2596ba2a4367a6640d6ea020304c2cddb1b0`
- Packet: `.geki/review/spec/brd.md-product-domain.json`
- Phạm vi: omission, contradiction, domain, scope/YAGNI, feasibility trong chính artifact của packet

## BRD-PD-F01 — Feedback không có deadline/cutoff nên outcome không có thời điểm ổn định

- Severity: Critical
- Requirement: BP-08 phải quy định submission window, late policy và quyền submit sau role/authority change.
- Evidence: Meeting vào `awaiting-feedback`, một feedback tạo outcome một phía và feedback mâu thuẫn mở dispute (dòng 280–292). Bảng thời gian có cutoff cho cancellation, proposal review, waitlist, recovery và note nhưng không có feedback deadline (dòng 319–339). Danh sách gate chỉ còn Google, BOM, handoff retention và liên dự án (dòng 486–493), nên feedback cutoff không được nhận diện là quyết định còn mở.
- Risk: Outcome/KPI có thể bị thay đổi vô thời hạn; former leader, revoked professional hoặc sanctioned actor có quyền không xác định; dispute có thể mở lại sau khi evidence/retention đã hết.
- Recommendation: Thêm gate product và timing rule cho feedback: normal deadline, late/correction window, authority sau transfer/revocation/sanction, effect lên outcome đã resolve, notification và KPI restatement.
- Needs user decision: Yes.
- Confidence: High (1.00)

## BRD-PD-F02 — Ban cascade chưa phân biệt request do group sở hữu với supply-side subject

- Severity: High
- Requirement: Cascade phải được định nghĩa theo canonical subject (`group`, `mentor`, `investor`) và lifecycle.
- Evidence: BR-02 nói sanction nhắm đúng `subject_entity_type + subject_entity_id` (dòng 83). BP-09 lại nói “Draft/request trước meeting của đúng subject dừng” (dòng 313). Một mentor/investor không sở hữu `MatchingRequest`; request thuộc group, nên câu này không cho biết ban supply-side chỉ withdraw invitation liên quan hay withdraw cả request. Các dòng 314–317 tiếp tục dùng “meeting của subject” nhưng không mô tả request quay về candidate selection thế nào.
- Risk: Ban một mentor có thể làm mất toàn bộ request và candidate khác của group; hoặc ngược lại request tiếp tục giữ một invitation đã bị ban. PRD không có terminal state/reason duy nhất.
- Recommendation: Thêm bảng subject × lifecycle: group ban withdraw request và dependents; mentor/investor ban chỉ đóng invitation/meeting liên quan và trả request về selection/waitlist khi phù hợp; meeting đã bắt đầu giữ historical closure; cleanup và public reason được nêu riêng.
- Needs user decision: No — cần làm rõ contract đã được BR-02 định hướng.
- Confidence: High (0.98)

## BRD-PD-F03 — Appeal nằm trong scope nhưng không có business process

- Severity: Critical
- Requirement: Appeal cần lifecycle, actor, deadline, decision set, evidence boundary và effect lên sanction.
- Evidence: BRD cho phép subject bị ban xem lý do/thời hạn và gửi kháng nghị (dòng 301–309); action queue/dashboard/audit và course scope đều bao gồm appeal (dòng 373, 385, 418), và cổng một tuần yêu cầu flow sanction/appeal được demo (dòng 480). Không có phần nào quy định appeal được gửi khi nào, ai review, sanction có tiếp tục hiệu lực không, kết quả hợp lệ là gì, evidence mới xử lý ra sao hoặc appeal có thể tăng sanction không.
- Risk: PRD phải tự phát minh quyền và state; appeal có thể vô hiệu hóa ban ngay khi submit, bị treo vô hạn, bị reviewer tăng hình phạt trong cùng record hoặc không có outcome testable.
- Recommendation: Thêm BP Appeal riêng với `submitted/under-review/decided`, deadline, reviewer capability, effect trong lúc pending, `uphold/shorten/narrow/lift`, rule không tăng sanction trong cùng appeal, evidence provenance và notification/audit.
- Needs user decision: Yes.
- Confidence: High (1.00)

## BRD-PD-F04 — Provision professional role quá mỏng so với scope role approval

- Severity: High
- Requirement: Mentor/investor activation phải có lifecycle và terminal/re-entry rules đủ cho PRD.
- Evidence: BP-02 chỉ nêu self-register hoặc bulk import rồi nói profile chỉ được matching sau khi Admin duyệt và active (dòng 158–165). Course scope có role approval (dòng 414), trong khi admin dashboard/action/audit kỳ vọng pending approvals và role revocation (dòng 360–385). BRD không định nghĩa draft/submitted/rejected/revoked states, required evidence, imported preapproval versus individual review, rejection reason, reopen/resubmit hoặc dual mentor/investor approval.
- Risk: Self-registration và import có thể tạo authority khác nhau; rejected user có thể resubmit vô hạn hoặc không bao giờ; revoked profile vẫn xuất hiện trong matching; một approval có thể vô tình kích hoạt cả hai professional contexts.
- Recommendation: Thêm role-assignment state model và hai activation paths, field/evidence minimum, admin decision/reason, rejection/reopen, revocation, dual-profile independence và matching eligibility.
- Needs user decision: Yes — cần chốt re-entry/reopen và bulk-preapproval semantics.
- Confidence: High (0.97)

## BRD-PD-F05 — Matching relevance được thu thập nhưng không nằm trong success metrics

- Severity: High
- Requirement: BO-01 phải trace được từ objective sang acceptance và metric.
- Evidence: BO-01 yêu cầu kết nối đúng chuyên môn (dòng 30–32). BP-04 ghi `relevant/not-relevant`, relevance rate và evaluation coverage (dòng 199). Decision source cũng gọi đây là matching proxy (dòng 518). Tuy nhiên metric list chỉ có conversion, feedback, time, response, terminal outcomes, waitlist, room và case/sanction (dòng 434–445); cổng hai ngày chỉ yêu cầu “chọn ứng viên” (dòng 466–471).
- Risk: Dashboard/acceptance có thể bỏ hoàn toàn proxy vừa được định nghĩa; sản phẩm vẫn “đạt” khi ranking kém miễn có người được chọn và meeting được tạo.
- Recommendation: Thêm relevance rate, evaluation coverage và explanation coverage vào Section 9; cổng hai ngày phải kiểm tra ranked candidate có fit explanation và feedback được ghi đúng denominator.
- Needs user decision: No.
- Confidence: High (0.99)

## BRD-PD-F06 — Cổng một tuần vẫn là feasibility/YAGNI risk không có rule giảm scope

- Severity: High
- Requirement: Final course gate phải tách live must-pass, seeded/test-acceptable và stretch; external gate failure phải có effect rõ.
- Evidence: Cổng hai ngày yêu cầu vertical slice import–auth–request–matching–provisioning (dòng 462–471). Cổng một tuần thêm feedback, dashboard, import, leader transfer, waitlist/cooldown, proposal problem, cancel/mode change, sanction/appeal, recovery, landing, BOM, audit, egress và cleanup (dòng 473–484). Google OAuth/API và free-tier BOM vẫn là gate chưa giải quyết (dòng 490–491), nhưng BRD không nói final acceptance thay đổi thế nào nếu một gate fail. OC-06 còn cho “operator/admin” tạo fixture (dòng 396) mà chưa chốt fixture creation là deployment-only hay product-admin capability.
- Risk: Một external dependency có thể làm toàn bộ submission fail dù room-only core value hoạt động; fixture có thể biến thành hidden admin bypass; team phải triển khai quá nhiều safety/exception domains trong cùng một tuần mà không có thứ tự cắt giảm.
- Recommendation: Xác định ba tier scope và fallback matrix cho Google/email/quota. Chỉ deployment/operator command được seed state; Admin có thể dùng seeded record qua authorization thật nhưng không được tạo arbitrary lifecycle state từ product UI. Chốt tiêu chí final khi online unavailable nhưng room flow hợp lệ.
- Needs user decision: Yes — scope tier, fallback acceptance và fixture authority.
- Confidence: High (0.95)

## Tóm tắt

- Material findings: 6
- Critical: 2
- High: 4
- Needs user decision: 4
- Residual risk: Review này chỉ dùng BRD của packet hiện tại và không thay thế review UX, security, architecture hoặc readiness.
