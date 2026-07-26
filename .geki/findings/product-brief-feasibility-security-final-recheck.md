# Product Brief — Feasibility/Security Final Recheck

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `83faa6aa7c6c57cae6754e436d7050a50680abe0ad5ac3228504615b18b4fa6c`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `c614129a30453cc020edaa2c351f06a879361dfa7cc48f3e49904a835738f7e7`
- Lens: feasibility, security, authentication, authorization, audit, cost, reliability, operability

## Finding PBFSF-01 — Delegated Calendar vừa ở ngoài scope vừa là fallback của course

- **Severity:** High
- **Requirement:** Chốt một scope duy nhất cho per-mentor/per-investor Google Calendar authorization.
- **Evidence:** Dòng 125 đặt “personal Google Calendar authorization” ngoài course MVP. Ngược lại, dòng 544 định nghĩa trạng thái `delegated-enabled`, dòng 546 gọi per-mentor/per-investor authorization là fallback khi central organizer thất bại, và dòng 910 vẫn đặt Google Calendar/Meet creation trong Initial Scope. Dòng 918 chỉ cho phép commit Story khi external Architecture gate pass nhưng không giải quyết mâu thuẫn scope này.
- **Risk:** Nếu central spike thất bại, Architecture không biết được phép xây delegated OAuth hay phải đặt Online thành `unavailable`. Chọn delegated làm tăng consent surface, token custody, revocation và account-departure work ngoài scope; từ chối delegated có thể làm một Initial Scope capability không thể hoàn tất trong một tuần.
- **Recommendation:** Sửa quyết định nguồn thành một trong hai contract: (a) delegated authorization nằm trong course scope nhưng chỉ sau exact-account spike, least scopes, explicit consent, token protection/revocation và cleanup test; hoặc (b) nó ngoài scope tuyệt đối và central failure chuyển capability sang `unavailable`/room-only. Không giữ đồng thời cả hai.
- **User decision required:** Yes — chọn delegated fallback hay room-only khi central organizer không đạt gate.
- **Confidence:** High

## Finding PBFSF-02 — Ordinary OTP session chưa có lifetime và rotation contract

- **Severity:** High
- **Requirement:** Định nghĩa policy session cho leader, mentor và investor, không chỉ policy OTP.
- **Evidence:** Dòng 118–132 định nghĩa entry point, non-enumeration, OTP invariants và việc recovery/revocation làm mất hiệu lực session. Dòng 169 lại quy định rất cụ thể idle/absolute timeout, rotation và expiry cho administrator. Không có timeout, rotation trigger, concurrent-session limit hoặc logout/revocation semantics tương ứng cho ordinary OTP-only session.
- **Risk:** Một OTP an toàn vẫn có thể tạo session tồn tại quá lâu, không rotate hoặc tiếp tục dùng sau khi đóng tab/logout/đổi context. Account đa vai trò và leader transfer làm stale ordinary session đặc biệt nguy hiểm nếu thời hạn và revocation không testable.
- **Recommendation:** Đặt idle và absolute lifetime có giá trị/config source rõ ràng cho ordinary session; quy định rotation, logout, concurrent-session policy và rejection tại request admission. Leader/role transfer, sanction, account disablement và authority/access epoch change phải thắng mọi mutation đang chạy khi commit.
- **User decision required:** Yes — chốt timeout/concurrent-session policy cho ordinary users.
- **Confidence:** High

## Finding PBFSF-03 — “Synthetic demo data” mâu thuẫn với arbitrary Drive evidence

- **Severity:** High
- **Requirement:** Xác định course deployment có cấm evidence chứa dữ liệu thật hay không.
- **Evidence:** Dòng 802 và quyết định 84 tại dòng 1027 mô tả live course demo dùng synthetic business data. Tuy nhiên dòng 766 cho phép reporter paste arbitrary Google Drive evidence link; quyết định 108 tại dòng 1051 nói fixture-only evidence không bắt buộc. Cảnh báo/acknowledgement chỉ công bố rủi ro, không đảm bảo nội dung là synthetic hoặc không chứa dữ liệu cá nhân/nhạy cảm.
- **Risk:** Course deployment có thể tiếp nhận allegation/evidence thật qua URL chuyển tiếp được, không scan, không xác minh quyền, và không thu hồi được từ người đã copy link. Điều này phá vỡ security premise dùng synthetic data và kéo retention, reporter protection, legal hold cùng incident response production vào bản course.
- **Recommendation:** Chọn rõ một trong hai: bắt buộc evidence synthetic/approved-demo-only và validate bằng policy/fixture cohort; hoặc cho phép dữ liệu thật nhưng phải đưa restricted evidence channel, access/retention/deletion và reporter-protection controls vào scope trước khi nhận link. Warning không thay thế data classification gate.
- **User decision required:** Yes — synthetic-only evidence hay secure real-evidence path.
- **Confidence:** High

## Finding PBFSF-04 — Post-demo cleanup xung đột với retention 180 ngày và audit chưa chốt

- **Severity:** Medium
- **Requirement:** Tách rõ dữ liệu nào bị xóa sau demo, dữ liệu nào phải giữ 180 ngày và retention nào áp dụng cho audit/test-account identifiers.
- **Evidence:** Dòng 70 yêu cầu deterministic post-demo Calendar/data cleanup; dòng 804 yêu cầu deterministic fixture cleanup. Dòng 683 và 687 lại giữ meeting-note versions/content đến 180 ngày rồi mới xóa/anonymize, trong khi dòng 785 và câu hỏi 17 tại dòng 960 để general audit retention chưa quyết định. BOM zero-cost ở dòng 32 phải tính cả database/storage.
- **Risk:** Cleanup rộng có thể xóa note/audit trước retention contract; cleanup hẹp có thể để lại email test thật, audit identifiers, reports hoặc Drive references vô thời hạn trên free-tier project. Không thể chứng minh quota/chi phí và privacy lifecycle nếu hai tập dữ liệu không được phân loại.
- **Recommendation:** Lập cleanup/retention matrix cho live-demo records, fixtures, external Calendar resources, notes, reports/evidence references và general/security audit. Fixture cleanup không được âm thầm phá referential/audit tombstone; live test identifiers cần thời hạn course rõ ràng. BOM phải chứng minh free-tier capacity trong toàn retention window.
- **User decision required:** Yes — chốt course audit retention và phạm vi post-demo deletion.
- **Confidence:** High

## Finding PBFSF-05 — Handoff gates cục bộ chưa tạo thành global no-promotion gate

- **Severity:** High
- **Requirement:** Cấm promote course deployment hoặc tiếp nhận real institutional data cho đến khi toàn bộ handoff controls được phê duyệt.
- **Evidence:** Dòng 17 yêu cầu tích hợp tương lai với hệ sinh thái. Dòng 548 yêu cầu organizer identity do trường quản lý khi production; dòng 766/855 yêu cầu restricted evidence channel khi handoff; dòng 957 và 960 vẫn để mở data contract với tám dự án và audit retention/investigator role. Artifact chỉ block từng capability riêng lẻ, không tuyên bố toàn course environment fail-closed đối với production promotion.
- **Risk:** Một demo chạy được có thể bị coi là handoff-ready trong khi account ownership, retention/deletion/legal hold, investigator/support access, roster source, backup/recovery, incident response và cross-project sharing vẫn chưa có contract.
- **Recommendation:** Thêm institutional handoff gate: không real institutional data, không production traffic và không promote nguyên trạng cho đến khi university owner phê duyệt data classification, account ownership, retention/deletion/legal hold, secure document/evidence, investigator/support access, official roster source, backup/recovery, incident response và inter-project contract. Dùng môi trường sạch hoặc migration có kiểm soát.
- **User decision required:** No — trạng thái chưa quyết định phải mặc định block production.
- **Confidence:** High

## Kết luận phạm vi

File này chỉ ghi năm omission/contradiction còn material trong đúng revision đã hash. Các external dependency đã có pass/fail gate cụ thể không bị lặp lại thành finding chung chung.
