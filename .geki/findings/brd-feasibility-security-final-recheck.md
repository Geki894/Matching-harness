# BRD — Feasibility/Security Final Recheck

- Artifact: `_bmad-output/brd.md`
- Artifact SHA-256: `59de67ffabd18ac6c80de77456bd2596ba2a4367a6640d6ea020304c2cddb1b0`
- Review packet: `.geki/review/spec/brd.md-feasibility-security.json`
- Packet hash: `79375f2386afdf06f675b354d60b757fb48a4c8a3888faae7bd2261a18994c0e`
- Lens: feasibility, security, authentication, authorization, audit, cost, reliability, operability

## Finding BRFSF-01 — Recovery code được dùng nhưng chưa bao giờ được provision

- **Severity:** High
- **Requirement:** Định nghĩa issuance, acknowledgement, storage và replacement lifecycle của administrator recovery codes.
- **Evidence:** Dòng 169–171 đưa invitee đến password + TOTP activation nhưng không tạo recovery codes. Dòng 172–174 lại giả định đã có recovery code chưa dùng, revoke code khi thu hồi, thay code set khi recovery và chỉ hiển thị code set mới một lần.
- **Risk:** Admin có thể hoàn tất activation nhưng không có factor recovery mà workflow sau đó yêu cầu. Implementer có thể tự thêm đường hiển thị/lưu code không nhất quán, lưu plaintext, hiển thị lại hoặc không atomically invalidate code set cũ.
- **Recommendation:** Thêm bước activation phát hành đúng một recovery-code set sau TOTP proof, chỉ hiển thị plaintext một lần và bắt buộc acknowledgement trước activation hoàn tất. Lưu verifier được bảo vệ; consume atomically theo recovery epoch; replacement/recovery invalidate toàn bộ set cũ và mọi race loser.
- **User decision required:** No — đây là prerequisite nội tại của recovery flow đã được chọn.
- **Confidence:** High

## Finding BRFSF-02 — Sanction làm mất session nhưng người bị sanction vẫn phải đăng nhập để appeal

- **Severity:** High
- **Requirement:** Định nghĩa một authentication/authorization state bị giới hạn cho notice, recovery và appeal sau sanction.
- **Evidence:** Dòng 123 nói sanction làm mất hiệu lực session/authority epoch tương ứng. Dòng 308 lại yêu cầu chủ thể bị cấm vẫn thấy lý do, thời hạn và gửi kháng nghị. BRD không định nghĩa cách account bị sanction xác thực lại, capability nào còn được phép, hay cách ngăn session đó truy cập request, proposal, scheduling và dữ liệu ngoài subject bị sanction.
- **Risk:** Nếu sanction chặn toàn bộ login thì quyền notice/appeal không thực hiện được. Nếu session cũ vẫn dùng được thì stale authority có thể tiếp tục scheduling hoặc mở proposal. Với account đa context, sanction một group/profile còn có thể vô tình khóa hoặc mở quyền của context khác.
- **Recommendation:** Định nghĩa `sanctioned-session` hoặc assurance state tương đương: cho phép authentication/recovery, sanction notice, object-scoped appeal/status, support và logout; chỉ cho phép đóng historical work đã bắt đầu khi policy nói rõ. Mọi capability tạo work mới, proposal access, roster authority và scheduling của subject bị sanction phải bị deny server-side; context không bị sanction vẫn authorize độc lập.
- **User decision required:** No — contract này làm khả thi quyền appeal đã ghi sẵn.
- **Confidence:** High

## Finding BRFSF-03 — CSV/XLSX import trên critical path chưa có untrusted-file security contract

- **Severity:** High
- **Requirement:** Định nghĩa giới hạn upload và safe parsing cho CSV/XLSX trước cổng 2 ngày.
- **Evidence:** Dòng 138–143 cho phép Admin/leader upload CSV/XLSX, normalize và partial success; dòng 163 dùng cùng cơ chế cho professional import. Cổng 2 ngày bắt buộc Admin import/kích hoạt tại dòng 462–466. BRD không giới hạn kích thước, row/cell count, decompressed size, encoding, formula/macro/external-link content, parser timeout, hoặc quarantine/cleanup của file tạm.
- **Risk:** XLSX là ZIP/OOXML có thể gây decompression bomb, embedded/macro/external-link exposure hoặc parser resource exhaustion. CSV có thể chứa formula injection hay encoding/shape gây ambiguity. Một upload độc hại có thể làm cạn free-tier compute/storage hoặc ảnh hưởng admin export/preview ngay trên critical path.
- **Recommendation:** Yêu cầu size/row/cell/decompressed limits, streaming/bounded parsing, timeout và deterministic temp cleanup. Chỉ chấp nhận literal text trong field nghiệp vụ; reject macro/OLE, external relationships/connections, DDE/formula và unexpected OOXML parts. Bind preview/confirmation vào source hash, parser/schema version và expiry; mỗi conflict component commit atomic/idempotent.
- **User decision required:** No — đây là boundary an toàn cho input type đã chọn.
- **Confidence:** High

## Finding BRFSF-04 — Fixture vừa “bị loại khỏi enforcement” vừa được dùng demo sanction/appeal

- **Severity:** High
- **Requirement:** Phân biệt rõ fixture không ảnh hưởng dữ liệu thật với việc fixture vẫn chạy enforcement logic trong cohort cô lập.
- **Evidence:** Dòng 396 cho phép operator/admin tạo fixture; dòng 397 nói fixture bị loại khỏi `enforcement`. Dòng 480 lại cho phép report/sanction/appeal và recovery được trình diễn bằng fixture; dòng 484 yêu cầu transition, authorization, validation và audit thật từ seeded state.
- **Risk:** Nếu “bị loại khỏi enforcement” nghĩa là enforcement logic không chạy, cổng 1 tuần chỉ trình diễn màn hình giả. Nếu enforcement logic chạy như bình thường, một Admin có thể seed sanction/recovery state tác động real account, meeting, email/Calendar hoặc ordinary enforcement history. Việc cho cả application Admin tạo fixture cũng mở capability tạo state phi nghiệp vụ nếu path không bị khóa theo environment/cohort.
- **Recommendation:** Chốt rằng fixture chỉ bị loại khỏi ordinary KPI/reliability/enforcement history, không bỏ qua state-machine logic. Fixture command phải deployment-only hoặc permission riêng bị vô hiệu ngoài course mode; chỉ target immutable demo cohort; không được cascade sang non-fixture subject/resource; external outbox mặc định chặn; mọi create/arm/disarm/cleanup được audit riêng.
- **User decision required:** Yes — quyết định Admin application role có được tạo fixture hay chỉ Deployment Operator.
- **Confidence:** High

## Finding BRFSF-05 — Course data boundary không cấm evidence thật

- **Severity:** High
- **Requirement:** Xác định rõ proposal/evidence của course deployment có bắt buộc synthetic hay không.
- **Evidence:** Dòng 26 chỉ nói dữ liệu nghiệp vụ “chủ yếu” là giả. Dòng 189 dùng proposal `Anyone with the link - Viewer`; dòng 304 cho phép evidence Drive link append-only, không verify. Dòng 498–500 hoãn secure evidence, scanner/quarantine và policy legal/retention đầy đủ. Global handoff gate ở dòng 503–505 chỉ cấm “real institutional data”, không rõ có cấm dữ liệu cá nhân/thương mại thật do người demo paste vào link hay không.
- **Risk:** Course deployment có thể xử lý proposal/allegation/evidence thật bằng URL chuyển tiếp được, không scan và không thu hồi được, dù production controls đang được hoãn. “Không phải institutional data” không đồng nghĩa là không nhạy cảm hoặc được phép xử lý.
- **Recommendation:** Thêm course gate bắt buộc synthetic/approved-demo proposal và evidence, kèm cảnh báo platform không xác minh/revoke Drive permission. Nếu cho phép dữ liệu thật ở bất kỳ nguồn nào, secure channel, access, retention/deletion, reporter protection và incident response không thể hoãn.
- **User decision required:** Yes — synthetic-only course data hay secure real-data path.
- **Confidence:** High

## Finding BRFSF-06 — Demo cleanup chưa tương thích với note/audit retention

- **Severity:** Medium
- **Requirement:** Định nghĩa cleanup/retention matrix cho fixture, live-demo records, notes, external resources và audit.
- **Evidence:** Meeting note giữ version/correction đến 180 ngày tại dòng 294–299 và bảng thời gian dòng 337. OC-06 yêu cầu disarm/cleanup sau demo tại dòng 396–398; cổng 1 tuần yêu cầu cleanup demo pass tại dòng 475–482. Retention/audit của trường vẫn mở tại dòng 492, trong khi audit chứa identifier của real test accounts và external operations tại dòng 378–388.
- **Risk:** Cleanup rộng có thể phá 180-day note contract hoặc xóa audit cần đối soát; cleanup hẹp có thể giữ email thật, Drive reference, report và security audit vô thời hạn trên free-tier project. Không có retention matrix thì BOM storage/quota và privacy lifecycle đều không testable.
- **Recommendation:** Phân loại riêng fixture data, live-demo domain records, note content/versions, report/evidence references, Calendar resources và general/security audit. Nêu trigger, retention, delete/anonymize/tombstone result và referential effect cho từng loại. BOM phải chứng minh free-tier capacity trong toàn thời gian giữ; cleanup gate phải test đúng matrix thay vì một lệnh xóa chung.
- **User decision required:** Yes — chốt course audit retention và việc live-demo note có giữ đủ 180 ngày hay bị xóa theo demo reset.
- **Confidence:** High

## Kết luận phạm vi

File này chỉ ghi sáu omission/contradiction còn material trong revision BRD đã hash. Các control đã có contract rõ như zero-cost BOM, Calendar/room compensation, audit event inventory và production fail-closed gate không bị lặp lại thành finding chung.
