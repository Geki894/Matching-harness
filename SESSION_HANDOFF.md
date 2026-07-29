# Mentor Booking — Bàn giao phiên làm việc

_Cập nhật: 29/07/2026_

## Đọc phần này trước khi làm

- Thư mục dự án chính: `D:\Year2026\Summer2026\Harness\matching`
- Làm trực tiếp trên nhánh `main`; **không tạo worktree phụ**.
- Không chạy Geki Loop, state machine, review packet, readiness, sync, dashboard hoặc gate tự động.
- Có thể đọc `.geki/spec/epics`, `.geki/spec/stories` và `_bmad-output` như tài liệu backlog/nghiệp vụ; không coi chúng là workflow phải kích hoạt.
- Mọi thay đổi file dùng `apply_patch`. Giữ nguyên các thay đổi không liên quan.

## Trạng thái Git

- Code ứng dụng và Epic 2 đã có trên GitHub ở commit `cee47d8` (`fix: finalize matching workflow reliability`).
- Local `main` đang đi trước `origin/main` hai commit tài liệu:
  - `10f497a chore: disable Geki loops for course delivery`
  - Commit thêm file bàn giao này (nếu đã được tạo/commit bởi phiên hiện tại).
- Không push các commit tài liệu còn lại nếu chưa có người dùng cho phép rõ ràng.

## Quy tắc làm việc đã chốt

1. Làm theo từng lát chức năng hoàn chỉnh, không lặp quy trình test/gate dài dòng.
2. Chỉ hỏi người dùng khi thiếu quyết định nghiệp vụ thật sự hoặc cần quyền/kết nối ngoài dự án.
3. Sau một batch:
   - chỉ UI: format/lint/typecheck và Playwright của hành trình bị ảnh hưởng;
   - migration/RPC: một lần reset Supabase local và pgTAP liên quan;
   - milestone: chạy full suite một lần.
4. Không reset database hoặc chạy lại toàn bộ suite chỉ vì đoán mò. Khi hạ tầng lỗi, xác định nguyên nhân rồi sửa đúng chỗ.
5. UI và thông báo bằng tiếng Việt, desktop/laptop-first, phong cách hiện đại phù hợp FPT nhưng không dùng logo FPT.
6. Demo dùng dữ liệu giả an toàn; không lộ Supabase secret/credential vào browser. Egress thật phải fail-closed hoặc fake adapter.
7. Không tự nâng cấp dependency, không dùng dịch vụ trả phí, không làm mobile app trong scope này.

## Các skill đã được chỉnh để tránh lặp lại Geki

Các skill dưới `.agents/skills` đã được chỉnh tại commit `10f497a`:

- `geki-run`, `geki-resume`, `geki-readiness`, `geki-review`, `geki-verify`, `geki-sync`, dashboard/help/status/correct-course/spec-review/spec: legacy-disabled; không được dùng để điều phối code.
- `geki-frontend`: checklist UI demo-first, không tạo artifact/gate/worktree.
- `geki-database-postgres`: chỉ migration cho dữ liệu/ràng buộc bền vững; không hardening suy đoán.
- `geki-testing`: batch-first; chọn kiểm thử nhỏ nhất đủ chứng minh batch vừa sửa.

Các skill này chỉ là checklist thực dụng, không phải quy trình Geki.

## Epic 1 — Hoàn thành

Đã hoàn thành nền tảng:

- Landing page và môi trường demo.
- OTP/session cho nhóm, mentor, nhà đầu tư.
- Admin password + TOTP, kích hoạt bằng invitation, recovery code và cổng quản trị bảo vệ session.
- Audit append-only, idempotency, quota/rate-limit nền tảng.
- Trust-root/Owner, recovery có hỗ trợ Admin và demo fixture controls.

## Epic 2 — Hoàn thành và đã push

Phạm vi Epic 2: từ matching request đến cuộc gặp đã xác nhận phòng/online.

- `S02.1`: cấu hình ma trận slot, quỹ phòng và dữ liệu demo.
- `S02.2`: nhóm tạo/lưu draft yêu cầu: đề tài, ngành, mô tả và link proposal Google Drive tùy chọn.
- `S02.3`: nhóm chọn slot cụ thể trong horizon 30 ngày; slot đề xuất phải cách thời điểm gửi ít nhất 48 giờ.
- `S02.4`: matching theo loại người cần tìm và lĩnh vực; hiển thị tối đa 5 ứng viên.
- `S02.5`: một lời mời hoạt động tại một thời điểm; phản hồi 36 giờ; nhận/từ chối/counter-proposal; nhóm có 12 giờ trả lời counter; cooldown/opt-out; proposal problem report có version/idempotency.
- `S02.6`: mentor/nhà đầu tư chọn online/trực tiếp; nhóm xác nhận phòng; meeting lifecycle; cấp link/fallback/recovery; trang `/cuoc-hop` để mentor/nhà đầu tư xem cuộc gặp đã xác nhận và hủy theo chính sách.

Các sửa reliability cuối Epic 2:

- Idempotency dùng `lease_expires_at`, không dùng thời điểm tạo lease.
- Egress terminal (rejected/bounced) đóng invitation chưa gửi, trả request về chọn ứng viên và không phạt cooldown ứng viên.
- Candidate không thể gửi counter lặp lại để kéo dài deadline.
- Proposal problem report dùng expected phase version + idempotency.
- `npm run test:e2e` dùng runner local có thể nạp environment Supabase local, reset/seed fixture trước hành trình browser; sửa lỗi lịch/phòng rỗng khi Playwright không có server credential.

## Bằng chứng kiểm thử gần nhất

Trước khi push `cee47d8`:

- Database: 11 file, **183/183 pgTAP pass**.
- Build, format, lint, typecheck, unit, integration, API và client-secret scan: pass.
- Playwright: **16/16 pass**.

Lưu ý: Supabase local là PostgreSQL/Supabase thật chạy toàn bộ migration. Chỉ fixture/demo data và fake egress là disposable, không phải một “DB fake” cần đem lên production.

## Bước tiếp theo: Epic 4 trước

Chưa bắt đầu Epic 3.

Metadata cấp Epic có dependency vòng `E03 <-> E04`; đừng dùng nó làm blocker. Thứ tự thực dụng theo Story là:

1. **Bắt đầu E04 S04.1**: template CSV/XLSX, parser, preview, validation và báo lỗi rõ group/team/sheet/dòng.
2. Tiếp E04 S04.2, S04.3, S04.4, S04.5, S04.7.
3. Sau nền roster, làm E03 S03.1–S03.6.
4. E03 S03.7–S03.8 và E04 S04.6 chờ roster + delivery flow ổn định.

Trước khi code E04, đọc:

- `.geki/spec/epics/E04.json`
- các Story `S04.1` trở đi trong `.geki/spec/stories`
- tài liệu nghiệp vụ liên quan trong `_bmad-output`

Đọc để nắm nghiệp vụ chính xác, không để kích hoạt Geki workflow.

## Nghiệp vụ cốt lõi không được làm sai

- Nhóm là một thực thể; chỉ Leader đăng nhập/quản lý, nhưng roster thành viên được lưu để gửi thông báo.
- Admin import CSV/XLSX, phải có template tải về và lỗi xác định được team/dòng cần sửa.
- Mentor/nhà đầu tư có thể nhận, từ chối có lý do hoặc đề xuất slot khác; không ép họ khai báo lịch rảnh hằng tuần.
- Nhóm chọn tất cả slot thật sự tham gia được trong 30 ngày; invitation 36 giờ và slot ban đầu cách lúc gửi tối thiểu 48 giờ.
- Mentor/nhà đầu tư là bên chốt online/trực tiếp. Online ưu tiên Meet khi khả dụng; trực tiếp kiểm tra phòng; hết phòng thì đề xuất online.
- Nhóm hủy trước ít nhất 12 giờ, nêu lý do; hủy muộn do Admin xử lý.
- Kết quả meeting có trạng thái rõ ràng, feedback/note; dashboard Admin theo dõi báo cáo, vi phạm, non-response, cảnh cáo/soft-ban và kháng nghị.

## Lệnh kiểm thử hữu ích

Chỉ chạy theo batch vừa sửa:

```powershell
npm run test:database
npm run test:e2e
```

Khi thay UI/logic nhỏ, ưu tiên script/test file bị ảnh hưởng thay vì full suite. `npm run test:e2e` cần Supabase local đang chạy và sẽ reset/seed fixture disposable.

