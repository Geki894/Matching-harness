# Product Brief — Phản biện Product/Domain cuối

- Artifact: `_bmad-output/product-brief.md`
- SHA-256: `83faa6aa7c6c57cae6754e436d7050a50680abe0ad5ac3228504615b18b4fa6c`
- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Phạm vi: omission, contradiction, domain, scope/YAGNI, feasibility trong chính artifact của packet

## PB-PD-F01 — Course timezone vừa “đã chốt” vừa “còn là product decision”

- Severity: Critical
- Requirement: Một deployment phải có đúng một policy timezone authoritative cho display và Calendar projection.
- Evidence: Course constraint cố định `Asia/Ho_Chi_Minh`, lưu/so sánh instant bằng UTC và render toàn bộ thời gian theo timezone đó (dòng 31). Phần Reservation Integrity lại nói việc course dùng timezone trường hay participant-local display “remains a product decision” (dòng 721). Open Questions và decision ledger tiếp tục ghi timezone đã resolved là `Asia/Ho_Chi_Minh` (dòng 961 và 1074).
- Risk: PRD/Architecture có thể triển khai hai contract khác nhau; cùng slot/deadline được hiển thị khác nhau, Calendar projection lệch timezone, hoặc test boundary không có expected result duy nhất.
- Recommendation: Xóa câu “remains a product decision” ở dòng 721 và giữ một contract: course display/Calendar dùng `Asia/Ho_Chi_Minh`, authoritative instant dùng UTC. Participant-local display chỉ được mở lại bằng change-control rõ ràng.
- Needs user decision: No.
- Confidence: High (1.00)

## PB-PD-F02 — Contract tạo MatchingRequest thiếu input `supported meeting modes`

- Severity: High
- Requirement: Request phải thu thập mọi dữ liệu được dùng để tính tập mode có thể finalise.
- Evidence: Danh sách Request Information chỉ có project/topic, domain, description, proposal link, participant type và slots (dòng 420–429); không có supported meeting modes. Tuy nhiên final acceptance lấy giao của mode do group khai báo trên request, slot-version và deployment capability (dòng 529–534), entity `MatchingRequest` cũng chứa supported meeting modes (dòng 570), và demo acceptance yêu cầu leader khai báo supported modes (dòng 795).
- Risk: UI/API tạo request có thể không thu thập mode consent của group, buộc PRD suy đoán default, làm intersection rỗng hoặc cho mentor/investor chọn một mode group chưa chấp nhận.
- Recommendation: Thêm `supported meeting modes` vào Request Information, nêu yêu cầu ít nhất một mode, nguồn/version của capability và hành vi khi mode đã chọn bị deployment disable trước invitation/final acceptance.
- Needs user decision: No.
- Confidence: High (0.99)

## PB-PD-F03 — Feedback có thể mở lại outcome vô thời hạn vì chưa có cutoff

- Severity: Critical
- Requirement: Feedback/outcome lifecycle phải có submission window, late-submission policy và authority-after-role-change trước khi PRD được coi là testable.
- Evidence: Một feedback đủ đóng workflow và feedback mâu thuẫn gửi sau đó mở lại `outcome-disputed` (dòng 660–665). Artifact thừa nhận feedback deadline, late cutoff, authority sau role change và moderation vẫn là PRD decisions (dòng 672), nhưng các quyết định này không xuất hiện như câu hỏi/gate chưa giải quyết trong Open Questions. `sanctioned-session` còn dựa vào “normal cutoff” để cho phép historical closure (dòng 876), trong khi cutoff chưa tồn tại.
- Risk: Outcome và KPI có thể bị thay đổi nhiều tháng sau meeting; former leader/revoked profile có thể hoặc không thể submit tùy implementation; sanctioned-session không có boundary; retention/appeal/enforcement không biết snapshot nào authoritative.
- Recommendation: Thêm gate product bắt buộc trước Story feedback: deadline thường, late grace/correction, quyền sau transfer/revocation/sanction, effect lên already-resolved outcome và notification/KPI restatement. Chỉ sau quyết định đó mới chốt transition table.
- Needs user decision: Yes.
- Confidence: High (1.00)

## PB-PD-F04 — Owner và Deployment Operator có workflow lớn nhưng không nằm trong user/stakeholder model

- Severity: High
- Requirement: Mọi actor có authority hoặc acceptance-critical workflow phải được nhận diện như stakeholder/persona với goal, boundary và success path.
- Evidence: Primary Users chỉ liệt kê group representative, mentor, investor và university administrator (dòng 95–110). Artifact sau đó dành các workflow riêng cho Owner, owner grant/transfer/recovery và Deployment Operator break-glass (dòng 134–189), đồng thời fixture course chỉ được tạo bằng deployment/operator command (dòng 804). Không có phần stakeholder nào mô tả ai hiện giữ Operator authority, ai chấp nhận recovery thành công hoặc handoff authority sang trường.
- Risk: PRD có thể bỏ sót màn hình/CLI ceremony, operational ownership, acceptance tests và support runbook cho bootstrap/recovery/fixture; hoặc gom Owner vào Admin dù privilege matrix cố ý tách hai vai trò.
- Recommendation: Bổ sung stakeholder map cho Owner, ordinary Admin, Deployment Operator và course evaluator/acceptor; nêu entry surface, authority boundary, operating owner hiện tại/handoff và outcome họ chịu trách nhiệm.
- Needs user decision: Yes — cần chỉ định owner vận hành/acceptance hiện tại và sau handoff.
- Confidence: High (0.96)

## PB-PD-F05 — Full Initial Scope trong một tuần không có scope-reduction rule khi gate ngoài thất bại

- Severity: High
- Requirement: Kế hoạch course-bound phải tách must-pass live slice, fixture/test-acceptable scope và stretch, đồng thời nêu effect của external gate failure lên acceptance.
- Evidence: Artifact là một individual AI-assisted build, có một tuần và target nội bộ hai ngày (dòng 23–24). Initial Scope bao trùm auth/privileged activation, import, matching, Calendar/Meet, room, notifications, cancellation, notes, feedback, enforcement, appeals, dashboards và audit (dòng 896–916); toàn bộ vẫn được target trong cửa sổ một tuần (dòng 918). Calendar exact-account OAuth, quota, host/concurrency vẫn là Architecture gate (dòng 28, 552–558), nhưng artifact không định nghĩa capability nào được hạ thành fixture/test/room-only hoặc bỏ khỏi final acceptance khi gate không đạt.
- Risk: External tenant/quota failure có thể làm thất bại toàn bộ submission dù core matching-room value chạy; ngược lại team có thể dành phần lớn tuần cho break-glass, enforcement, reconciliation và edge cases trước khi luồng chính ổn định.
- Recommendation: Tạo scope tiers và exit criteria: live must-pass, implemented-but-seeded/tested, và stretch. Với từng gate Google/email/free-tier, ghi fallback, story bị block và điều kiện final demo vẫn được chấp nhận.
- Needs user decision: Yes — ưu tiên/cắt giảm scope khi gate ngoài thất bại.
- Confidence: High (0.95)

## Tóm tắt

- Material findings: 5
- Critical: 2
- High: 3
- Needs user decision: 3
- Residual risk: Review này chỉ dùng Product Brief của packet hiện tại và không thay thế review UX, security, architecture hoặc readiness.
