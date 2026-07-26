# Phản biện lại BRD — Feasibility/Security

- Artifact: `_bmad-output/brd.md`
- Artifact SHA-256: `42c75abefea8c8ef550a36841a0d5a96d468433609511b92637d00f6cb9da690`
- Review packet: `.geki/review/spec/brd.md-feasibility-security.json`
- Packet hash: `32a252be00ed39a59c78eca3d6121232d62cf7d95c2521ded0d2e21089520bf4`
- Lens: feasibility, security, authentication, authorization, audit, cost, reliability, operability

## Finding BRFSR-01 — Cổng demo phụ thuộc vào các quyết định chưa chốt

- **Severity:** High
- **Requirement:** Chốt các quyết định nghiệp vụ bắt buộc trước deadline của cổng 2 ngày và 1 tuần, thay vì chỉ gắn chung là “trước Story tương ứng”.
- **Evidence:** Cổng 2 ngày bắt buộc import/kích hoạt group, đăng nhập và chốt slot/mode tại dòng 393–400. Tuy nhiên timezone vẫn mở ở dòng 419, vòng đời/quy tắc group mở ở dòng 422 và semantics import snapshot/delta mở ở dòng 426. Cổng 1 tuần bắt buộc feedback, report/sanction/appeal và recovery tại dòng 406–409, trong khi visibility của feedback và propagation của sanction vẫn mở ở dòng 423–424.
- **Risk:** Các Story nằm trên critical path không thể có acceptance criteria ổn định. Triển khai trước khi chốt có thể tạo timestamp sai, import vô tình deactive roster, authorization group không nhất quán, lộ feedback hoặc áp sanction sai subject; triển khai sau khi chốt có nguy cơ làm trễ chính cổng mà BRD đặt ra.
- **Recommendation:** Gắn mỗi câu hỏi mở với owner, deadline và danh sách Story bị block. Chốt timezone, group invariant và import mode trước vertical slice 2 ngày; chốt feedback visibility và sanction propagation trước các luồng tuần cuối. Một Story bị gate không được dùng behavior tạm do implementer tự chọn.
- **User decision required:** Yes — cần các quyết định nghiệp vụ tại dòng 419, 422–424 và 426.
- **Confidence:** High

## Finding BRFSR-02 — OTP và session của người dùng thường chưa có security contract

- **Severity:** High
- **Requirement:** Định nghĩa vòng đời OTP và session cho leader, mentor và investor.
- **Evidence:** Dòng 125 và 135 chỉ yêu cầu chứng minh mailbox bằng OTP; dòng 341 ghi “OTP ordinary users”; dòng 396 yêu cầu đăng nhập thật. BRD không quy định entropy, purpose binding, lưu trữ server-side, thời hạn, single-use nguyên tử, giới hạn thử, resend throttle, chống enumeration, thay thế OTP cũ, session lifetime, rotation hoặc revocation.
- **Risk:** OTP có thể bị brute-force, replay hoặc dùng chéo mục đích; resend có thể kéo dài cửa sổ tấn công; phản hồi khác nhau có thể làm lộ account/roster; session cũ có thể giữ quyền sau leader transfer, role revocation hoặc sanction.
- **Recommendation:** Yêu cầu OTP ngẫu nhiên mật mã, purpose/account-bound, chỉ lưu dạng được bảo vệ, hết hạn ngắn, atomically single-use, attempt-limited, resend-throttled và invalidated khi dùng/thay thế. Thông báo pre-auth phải non-enumerating. Định nghĩa session idle/absolute expiry, rotation và revocation theo account/authority epoch; mọi mutation phải revalidate session và authority hiện hành khi commit.
- **User decision required:** No — đây là contract an toàn tối thiểu để thực hiện cơ chế đã chọn.
- **Confidence:** High

## Finding BRFSR-03 — Account đa ngữ cảnh chưa có ranh giới authorization thực thi

- **Severity:** High
- **Requirement:** Tách rõ active role/group context và kiểm tra authorization server-side cho account có nhiều vai trò.
- **Evidence:** Dòng 74 cho phép một người vừa thuộc roster vừa có account ở ngữ cảnh chuyên môn/quản trị; dòng 76 giới hạn một active group, cấm tự phê duyệt và tự match; dòng 81 cho phép cùng người có cả mentor và investor profile. BRD không yêu cầu context selector, session context, object-scoped policy, hiển thị context hiện hành hoặc revalidation khi commit đồng thời.
- **Risk:** Một request được xác thực ở role này có thể bị thực hiện lên object của role khác; admin/professional có thể tự phê duyệt hoặc tự match qua đường API; hai grant leader chạy đồng thời có thể vượt giới hạn một active group; sanction/notification/audit có thể gắn sai professional profile.
- **Recommendation:** Mỗi lệnh phải mang actor account, active role, active group/profile context và object scope; UI phải hiển thị context hiện hành, còn server phải authorize độc lập với UI. Các thao tác approval, matching, leader transfer và sanction phải revalidate identity/role/authority epoch cùng transaction/lock tại commit. Không cho implicit cross-context action.
- **User decision required:** No — quy tắc cấm đã có; thiếu phần thực thi bắt buộc.
- **Confidence:** High

## Finding BRFSR-04 — Admin recovery chưa xác định proof và tính một lần

- **Severity:** High
- **Requirement:** Định nghĩa chính xác proof, epoch, expiry và hậu quả của mọi đường recovery/rebind đặc quyền.
- **Evidence:** Dòng 142–145 định nghĩa bootstrap, invitation, MFA transfer và revocation. Dòng 146 cho phép “recovery code dùng một lần hoặc TOTP rebind có xác minh” và nghi thức Operator cho sole Owner, nhưng không nêu proof nào cho rebind, cách phát hành/acknowledge recovery-code set, expiry/replay protection của nghi thức Operator, hoặc việc recovery có rotate toàn bộ factor và revoke toàn bộ session hay không.
- **Risk:** “Có xác minh” có thể bị hiện thực bằng password đơn yếu hoặc session cũ; recovery code có thể tái dùng do race; Operator ceremony có thể trở thành bypass lặp lại; account bị chiếm vẫn giữ session hoặc factor cũ sau recovery.
- **Recommendation:** Chốt một recovery epoch duy nhất. Mỗi recovery atomically consume factor bắt buộc, rotate credential/factor và toàn bộ recovery-code set, tăng epoch, revoke session cũ, audit kết quả và phát hành đúng một session/code set mới. Operator ceremony phải target đúng account/epoch, có execution ID một lần, expiry, reason/approval evidence, bounded re-enrollment và không cấp authority trực tiếp.
- **User decision required:** Yes — cần chốt factor tối thiểu cho TOTP rebind và bằng chứng/authority cho sole-Owner Operator recovery.
- **Confidence:** High

## Finding BRFSR-05 — Drive link công khai chưa có data boundary cho bản khóa học

- **Severity:** High
- **Requirement:** Quyết định rõ bản khóa học chỉ dùng proposal/evidence tổng hợp hay phải đưa secure document channel vào phạm vi ngay.
- **Evidence:** Dòng 26 chỉ nói dữ liệu nghiệp vụ “chủ yếu” là giả. Dòng 155–160 dùng `Anyone with the link - Viewer` dựa trên cam kết của leader. Dòng 251 cho phép evidence link không được nền tảng xác minh. Secure evidence channel, scanner/quarantine và policy đầy đủ lại được hoãn tại dòng 430–433.
- **Risk:** Proposal, allegation hoặc evidence thật có thể bị chia sẻ bằng URL chuyển tiếp được, không scan và không thu hồi được từ người đã copy link. Ẩn link trong ứng dụng không thay đổi quyền trên Drive; một bản demo có thể vô tình xử lý dữ liệu cá nhân/thương mại thật mà không có control production.
- **Recommendation:** Với course deployment, bắt buộc proposal và evidence là synthetic, có nhãn/cảnh báo và không chứa dữ liệu thật. Định nghĩa ai được xem link ở từng trạng thái invitation/meeting, thông báo rõ platform không xác minh và không thể thu hồi URL đã copy, không server-fetch URL tùy ý, và chỉ ghi internal reference an toàn trong general audit. Nếu dữ liệu thật được phép, secure evidence/document channel không thể tiếp tục hoãn.
- **User decision required:** Yes — xác nhận synthetic-only hoặc đưa secure channel vào scope.
- **Confidence:** High

## Finding BRFSR-06 — Delegated OAuth và manual recovery resource chưa có acceptance gate an toàn

- **Severity:** High
- **Requirement:** Định nghĩa security/capability checks trước khi bật `delegated-enabled`, manual link hoặc room ngoài pool.
- **Evidence:** Dòng 210 chỉ nói “xem xét” delegated authorization nếu central organizer thất bại; dòng 220 có trạng thái `delegated-enabled`. Dòng 225 cho phép Admin gắn manual link “đã kiểm tra” hoặc room ngoài pool “có attestation”, nhưng không định nghĩa scope OAuth, token custody/revocation, organizer departure, provider allowlist, link ownership/uniqueness/access, hay authoritative reservation/conflict guard cho room ngoài pool.
- **Risk:** Token OAuth quá quyền hoặc không được thu hồi có thể cấp quyền Calendar lâu dài; account rời hệ thống làm meeting mất host. Manual URL có thể trỏ tới provider không chấp nhận, link dùng chung, tài nguyên không thuộc người tổ chức hoặc URL độc hại. Room ngoài pool có thể bị double-book vì đứng ngoài guard của pool.
- **Recommendation:** Chỉ bật delegated sau exact-account spike với least scopes, explicit consent, encrypted token storage, revocation/account-departure handling và cleanup test. Manual link phải là HTTPS, thuộc provider allowlist, unique per meeting, chứng minh ownership/access cho attendee mix và không được server-side fetch URL tùy ý. Room ngoài pool phải có canonical ID, interval conflict lock và reservation reference/attestation có nguồn gốc được audit.
- **User decision required:** Yes — nếu central spike thất bại, quyết định phê duyệt delegated contract hay đặt Online thành `unavailable`.
- **Confidence:** High

## Finding BRFSR-07 — Audit tối thiểu bỏ sót chính các sự kiện authentication và demo-control

- **Severity:** Medium
- **Requirement:** Bổ sung event inventory và authorization cho việc đọc/export audit.
- **Evidence:** Dòng 317 yêu cầu audit authority/role, import/roster, workflow transition, provisioning, notification, enforcement và config; chỉ backend/service role được ghi và Admin đọc “theo phạm vi”. Danh sách không yêu cầu login success/failure, OTP issue/use/lockout, session issue/rotate/revoke, MFA/recovery/bootstrap, fixture create/arm/disarm/cleanup, Drive-reference access, hoặc chính hành vi đọc/search/export audit.
- **Risk:** Brute-force, account takeover, misuse của Operator, arm egress sai và truy cập hồ sơ nhạy cảm có thể không để lại bằng chứng. “Theo phạm vi” không đủ để ngăn Admin duyệt audit/report ngoài nhu cầu; service role quá rộng có thể sửa/xóa audit nếu append-only chỉ là quy ước ứng dụng.
- **Recommendation:** Bổ sung các sự kiện authentication/session/recovery/bootstrap, fixture/egress, Drive access và audit read/search/export. Dùng append-only writer path bị giới hạn ở database, actor/subject ổn định, safe source metadata và result code; mọi quyền đọc/export phải purpose- và scope-bound, được audit, với nội dung bí mật/redacted không bao giờ đi vào general stream.
- **User decision required:** No — đây là mức audit tối thiểu cho các capability đã nằm trong scope.
- **Confidence:** High

## Finding BRFSR-08 — Chưa có hard gate ngăn course deployment thành production

- **Severity:** High
- **Requirement:** Tách rõ course-demo readiness và institutional-production readiness bằng một no-promotion/no-real-data gate.
- **Evidence:** Dòng 420–421 để mở retention/audit handoff và contract chia sẻ với tám dự án. Dòng 430–433 hoãn official roster integration, secure evidence, scanner/quarantine và policy pháp lý/retention đầy đủ. Trong khi đó dòng 26 chỉ nói dữ liệu “chủ yếu” là giả và BRD không tuyên bố deployment khóa học không được tiếp nhận dữ liệu thật hoặc được promote nguyên trạng.
- **Risk:** Một demo chạy được có thể bị hiểu là sẵn sàng bàn giao, rồi nhận roster, proposal, report hoặc evidence thật trước khi có data ownership, lawful/authorized use, retention/deletion, investigator access, secure document handling, incident response và cross-project contract.
- **Recommendation:** Thêm institutional handoff gate fail-closed: cấm real data và cấm promote course environment cho đến khi university owner phê duyệt data classification, account ownership, retention/deletion/legal hold, investigator/support access, secure evidence, roster source, backup/recovery, incident response và contract liên dự án. Production phải dùng môi trường sạch hoặc migration có kiểm soát.
- **User decision required:** No — các policy cụ thể cần stakeholder quyết định, nhưng trạng thái chưa chốt phải mặc định block production.
- **Confidence:** High

## Kết luận phạm vi review

Tám finding trên là các omission/risk còn lại trong đúng artifact và lens của packet. Không có finding nào dựa trên findings cũ hoặc yêu cầu thay đổi ngoài phạm vi BRD hiện tại.
