# BRD — Feasibility/Security Stop-check

- Artifact: `_bmad-output/brd.md`
- Artifact SHA-256: `e2f196e3e7b553c6269eef6ca6885464febd8ca96d93b760eaa22c27906a7d82`
- Review packet: `.geki/review/spec/brd.md-feasibility-security.json`
- Packet hash: `c029738537b2caf4f3caf70c230b7fbb17a8db53f08ebea61bfe65b187b80611`
- Scope: feedback 7d/amend 24h, historical authority, appeal timing, ordinary sessions, cleanup/retention

## Finding BRSTOP-01 — Pending leader transfer có thể làm mất feedback window

- **Severity:** High
- **Requirement:** Định nghĩa authority và deadline behavior khi group tạm thời không có active leader.
- **Evidence:** Dòng 156–158 cho transfer claim 48 giờ, representative mutation fail-closed và time-sensitive work chuyển Admin. Dòng 302 chỉ cho leader active tại thời điểm action có group-side historical authority trong cửa sổ submit bảy ngày/amend 24 giờ. Không nêu Admin có thể submit/amend hay deadline pause; cũng không nêu atomic boundary giữa feedback action, transfer epoch và cutoff.
- **Risk:** Group có thể mất quyền feedback dù vẫn còn business window, hoặc Admin tạo claim không đúng provenance. Former leader action có thể commit sau transfer/cutoff nếu chỉ kiểm tra authority khi request bắt đầu.
- **Recommendation:** Chốt không-pause, support-mediated submission có actor/provenance riêng, hoặc bounded pause. Mọi submit/amend compare-and-set server cutoff, feedback version và current group authority epoch; transfer và cutoff thắng action muộn.
- **User decision required:** Yes — chọn behavior trong pending transfer.
- **Confidence:** High

## Finding BRSTOP-02 — Appeal bảy ngày chỉ là target, chưa có overdue/terminal policy

- **Severity:** Medium
- **Requirement:** Định nghĩa escalation, resubmission và terminal closure sau khi appeal quá SLA.
- **Evidence:** Dòng 334 giới hạn một active appeal mỗi sanction version. Dòng 335–338 cho cửa sổ submit và Admin target quyết định trong bảy ngày, nhưng không nêu overdue escalation/reassignment, withdrawal, hay có được submit appeal mới sau `decided` trong phần còn lại của eligibility window.
- **Risk:** Appeal có thể treo vô hạn dưới sanction đang áp dụng. Không rõ resubmission có thể tạo vòng lặp hay bị cấm hoàn toàn; evidence cleanup ở dòng 439 chờ appeal đóng nên overdue state kéo dài retention không giới hạn.
- **Recommendation:** Giữ one-active invariant, thêm idempotent submit/state-version guard, withdrawal và rule resubmit rõ ràng. Quá bảy ngày phải escalate/reassign với owner và aging; không auto-deny nhưng phải có terminal decision/withdrawal path.
- **User decision required:** Yes — chốt resubmit và overdue escalation policy.
- **Confidence:** High

## Finding BRSTOP-03 — Max ba ordinary sessions chưa có fourth-login/race contract

- **Severity:** Medium
- **Requirement:** Định nghĩa atomic admission/eviction cho session thứ tư.
- **Evidence:** Dòng 123 đặt idle 24 giờ, absolute bảy ngày và tối đa ba session/account; dòng 124 yêu cầu revocation thắng concurrent mutation. Không nêu login thứ tư bị reject hay session nào bị revoke, hoặc serialize thế nào khi nhiều login đồng thời race với logout-all/sanction.
- **Risk:** Hệ thống có thể tạm tạo hơn ba session hoặc để session mới sống sau all-device logout/revocation. Behavior khác nhau giữa implementer gây logout khó dự đoán và làm acceptance không testable.
- **Recommendation:** Chọn reject-new hoặc atomically revoke oldest theo server issuance order; enforce dưới account session epoch/lock. Login commit rechecks account/role/access epoch và logout-all/security change thắng login bắt đầu trước.
- **User decision required:** Yes — chọn reject-new hay revoke-oldest.
- **Confidence:** High

## Finding BRSTOP-04 — Retention trigger không bảo vệ late appeal và thiếu các content class

- **Severity:** High
- **Requirement:** Neo evidence retention vào cuối appeal eligibility và mở rộng matrix cho sensitive domain content.
- **Evidence:** Dòng 439 xóa canonical evidence URL 30 ngày sau khi case và mọi appeal đóng; dòng 335/361 vẫn cho appeal đến 30 ngày sau sanction end/lift. Khi case đóng nhưng chưa có appeal, deletion clock có thể chạy trước một late appeal hợp lệ. Bảng 434–441 không có hàng cho feedback/private comment, report/allegation text, sanction/appeal explanation hoặc ordinary non-fixture domain records.
- **Risk:** Late appeal có thể mất evidence reference trước khi được xét; pending appeal có thể giữ dữ liệu vô hạn. Content không có retention rule có thể tồn tại vĩnh viễn dù OC-08 tuyên bố cleanup deterministic.
- **Recommendation:** Chỉ bắt đầu 30-day evidence cleanup sau khi appeal eligibility cuối cùng hết và mọi appeal terminal. Thêm retention/delete-redact-pseudonymize-tombstone rule cho feedback, report/allegation, sanction/appeal và ordinary domain records; cleanup compare-and-set retention/appeal state để appeal mới thắng deletion race.
- **User decision required:** Yes — chốt retention cho các content class còn thiếu.
- **Confidence:** High

## Stop result

Bốn finding trên là residual material trong năm policy được yêu cầu. Không có finding ngoài phạm vi stop-check.
