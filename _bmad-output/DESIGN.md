# Mentor Booking — Visual and Interface Design Specification

## 0. Siêu dữ liệu

- Trạng thái: đã phản biện và ổn định cho Architecture/Epic/Story; exact component versions được pin khi scaffold
- Nguồn: [`EXPERIENCE.md`](EXPERIENCE.md), [`prd.md`](prd.md)
- Target canvas: 1366×768 và lớn hơn
- Theme: light only
- Visual direction: FPT-inspired, không dùng logo/official mark

## 1. Design concept

**Concept:** `Kết nối đúng người, đúng thời điểm`.

Ngôn ngữ thị giác dùng các node dự án, đường kết nối và điểm hội tụ thành lịch hẹn. Cảm giác cần đạt: năng lượng startup, học thuật hiện đại, có dữ liệu nhưng thân thiện.

Không dựng biểu tượng giả giống logo FPT. Nhận diện đến từ palette cam/xanh dương/xanh lá, geometry, campus/startup copy và data visualization.

## 2. Design tokens

### 2.1 Color

| Token | Giá trị đề xuất | Dùng cho |
|---|---|---|
| `--orange-brand` | `#F26F21` | Decorative FPT-inspired accent; không dùng cho chữ trắng/focus ring |
| `--orange-action` | `#B8470A` | Primary CTA/link trên nền trắng với foreground trắng |
| `--orange-action-hover` | `#9A3A07` | Primary hover/pressed |
| `--orange-50` | `#FFF4EC` | Warm surface |
| `--blue-700` | `#114B8B` | Heading, navigation |
| `--blue-link` | `#0B57A4` | Link/info trên nền trắng/canvas |
| `--green-text` | `#0E5A36` | Success/confirmed text |
| `--green-50` | `#ECF8F1` | Success surface |
| `--ink-950` | `#132238` | Primary text |
| `--ink-700` | `#3D4F66` | Secondary text |
| `--ink-muted` | `#526276` | Muted text trên canvas/card |
| `--line-200` | `#DDE4EC` | Border/divider |
| `--surface` | `#FFFFFF` | Card/background |
| `--canvas` | `#F6F8FB` | App background |
| `--danger-600` | `#C9362B` | Destructive/error |
| `--warning-text` | `#7A4600` | Deadline/warning text |
| `--warning-surface` | `#FFF4D6` | Deadline/warning surface |

Approved foreground/background pairs:

| Trường hợp | Foreground | Background | Minimum |
|---|---|---|---|
| Primary button | `#FFFFFF` | `#B8470A` (`#9A3A07` hover) | 4.5:1 |
| Link/focus | `#0B57A4` | `#FFFFFF` hoặc `#F6F8FB` | 4.5:1 text; 3:1 indicator |
| Muted copy | `#526276` | `#FFFFFF` hoặc `#F6F8FB` | 4.5:1 |
| Warning | `#7A4600` | `#FFF4D6` | 4.5:1 |
| Success | `#0E5A36` | `#ECF8F1` | 4.5:1 |
| Danger button | `#FFFFFF` | `#C9362B` | 4.5:1 |

Mọi semantic color phải có icon/text/pattern cue. Automated contrast assertions kiểm tra default, hover, selected, disabled, focus và error; không dùng màu brand như semantic warning.

### 2.2 Typography

- Font UI: `Be Vietnam Pro` nếu self-host/free asset gate pass; fallback `Inter`, system sans-serif.
- Display: 48/56 landing hero; 32/40 page title.
- Heading: 24/32, 20/28, 16/24.
- Body: 16/24; dense table 14/20; helper 13/18.
- Không dùng font weight dưới 400 cho body.

### 2.3 Shape và spacing

- 4px base grid.
- Page gap 24px; card padding 20–24px.
- Radius: 12px controls/cards, 18px feature cards, pill chỉ cho status/filter.
- Shadow nhẹ, không glassmorphism khó đọc.
- Focus ring 3px, offset 2px, dùng `#0B57A4` hoặc high-contrast inverse; focus không trùng selected/error.

### 2.4 Interaction state tokens

Mọi button, link, field, nav item, row, chip, tab và matrix cell có: `default`, `hover`, `active`, `focus-visible`, `selected`, `disabled`, `pending`, `error`, `read-only`.

- `selected` dùng surface + icon/check + text; `focus-visible` là ring độc lập nên có thể đồng thời xuất hiện.
- `disabled` vẫn đạt contrast cho explanatory label và luôn có adjacent reason; không chỉ giảm opacity.
- `pending` giữ nguyên kích thước, khóa double-submit nhưng không được trình bày như permission-disabled.
- Destructive chỉ dùng danger treatment sau consequence preview; brand primary không đồng nghĩa destructive.
- Field error có border + icon + message; read-only có label rõ và vẫn copy được khi được phép.

## 3. Desktop layout

### 3.1 Landing

- Max content width 1200px.
- Header 72px, logo text `Mentor Booking` dạng wordmark chữ đơn giản, không official mark.
- Hero min-height khoảng 640px ở 1366×768.

### 3.2 App shell

- Sidebar 248px ở effective viewport đủ rộng.
- Top bar 64px.
- Content padding 24px; max width theo workflow, không buộc center hẹp cho table.
- Right detail drawer 420–480px cho review nhanh; full page cho task phức tạp.
- 200% zoom cho phép horizontal scroll có chủ đích ở matrix/table.

Khi effective CSS viewport dưới 960px (bao gồm 1366×768 ở 200% zoom):

- sidebar thu thành menu overlay mở bằng button luôn thấy được; đóng bằng Escape và trả focus;
- detail drawer chuyển thành full-page detail route hoặc full-width dialog, không phủ main content;
- form/card thành một cột, action nằm trong visible flow; không có whole-page horizontal scroll;
- chỉ matrix/table wrapper có scroll hai chiều, có tên, hướng dẫn và sticky headers không che focus.

Đây là reflow phục vụ zoom/accessibility trên laptop, không phải cam kết giao diện điện thoại.

## 4. Landing page

### 4.1 Section order

1. Navigation + top-right `Đăng nhập`
2. Hero animated
3. Vấn đề
4. Cách hoạt động
5. Lợi ích theo vai trò
6. Role chooser + final `Đăng nhập`

Không có statistics section.

### 4.2 Hero copy

- Eyebrow: `NỀN TẢNG KẾT NỐI KHỞI NGHIỆP`
- H1: `Đưa dự án đến đúng người có thể giúp nó tiến xa`
- Supporting text: kết nối nhóm với mentor/nhà đầu tư, thống nhất lịch và resource trong một luồng.
- Primary CTA: `Đăng nhập`
- Secondary anchor: `Xem cách hoạt động`

### 4.3 Hero animation

Original SVG/CSS scene:

1. Project cards/nodes xuất hiện bên trái.
2. Mentor/investor nodes xuất hiện bên phải.
3. Fit lines sáng theo domain.
4. Candidate card hội tụ vào giữa.
5. Slot chips xếp thành timeline.
6. Kết thúc bằng meeting confirmation card.

Rules:

- Chỉ transform/opacity/stroke-dash.
- Không flashing; không phụ thuộc animation để đọc nội dung.
- Pause khi offscreen/document hidden.
- Visible `Tạm dừng/Phát lại`.
- `prefers-reduced-motion` và runtime failure dùng static end state.
- SVG decorative `aria-hidden`; equivalent text nằm ngoài graphic.
- Cold-load trên laptop tham chiếu 1366×768, Chrome/Edge hiện hành: LCP ≤2.5 giây; không có long task do hero >50ms sau khi interactive.
- Animated SVG/CSS + orchestration ≤120KB compressed, ≤150 rendered SVG/DOM nodes và tối đa 2 animation timeline đồng thời.
- Khi offscreen/document hidden, animation không phát sinh loop CPU; resume không tạo layout shift.
- QA tự động chụp static, reduced-motion và forced-runtime-failure; performance smoke chạy cold-load và background/foreground resume.
- Performance acceptance dùng Chromium/Chrome + Lighthouse phiên bản được pin trong lockfile/evidence, desktop preset được version hóa, viewport 1366×768, cold cache, không extension, power mode AC; chạy 5 lần và lấy median. Raw Lighthouse report ghi browser/tool version, CPU/network throttling parameters và được lưu cùng acceptance evidence để tái lập trên CI/máy demo.

## 5. Navigation và shell

### 5.1 Sidebar

- Header product wordmark + active role label.
- Items có icon 20px, label, active rail 3px.
- Bottom: help, account.
- Admin queue items có count badge nhưng không dùng đỏ cho mọi việc.

### 5.2 Top bar

- Breadcrumb/page title
- Context switcher
- Notification
- Account menu
- Fixture badge khi toàn page thuộc demo cohort

## 6. Core components

### 6.1 Status chip

Variant: neutral, info, warning, success, danger, fixture. Luôn có icon + label; tooltip chỉ bổ sung, không chứa thông tin bắt buộc.

Canonical mapping dùng giống nhau trong chip, timeline, table, email badge và chart legend:

| Domain state | Nhãn | Tone |
|---|---|---|
| pending/reviewing | `Đang chờ xử lý` | info |
| invitation/counter expired | `Đã hết hạn` | neutral |
| one-sided claim | `Do một phía báo cáo` | info + provenance |
| disputed/alleged no-show | `Có thông tin chưa thống nhất` | warning; không dùng guilt/danger |
| confirmed/completed | `Đã xác nhận` / `Đã hoàn tất` | success |
| provisioning/recovery | `Cần hỗ trợ kỹ thuật` | warning |
| no-fault cancelled | `Đã hủy do tài nguyên` | neutral |
| sanction committed/destructive failure | `Đang bị đình chỉ` / `Không thể hoàn tất` | danger |
| appeal overdue | `Quá hạn xử lý` | warning |
| fixture | `Dữ liệu mô phỏng phục vụ demo` | fixture + pattern |

### 6.2 Deadline block

- Absolute time nổi bật
- Relative line
- Consequence text
- Warning surface khi dưới threshold; không đổi layout gây nhảy.

### 6.3 Candidate card

- Avatar/initial, name, role, organization
- Expertise chips
- `Vì sao phù hợp`
- Reliability supporting label
- Primary `Chọn người này`
- Secondary `Bỏ qua`

### 6.4 Weekly slot matrix

- Column day, row slot.
- Group-side cell states: `Có thể đề xuất`, `Đã chọn để đề xuất`, `Không hợp lệ`, `Không được cấu hình`, `Xung đột đã biết`. Không dùng `Rảnh`/`Available` vì hệ thống không thu lịch rảnh định kỳ của Mentor/Nhà đầu tư.
- Legend cố định ghi `Khung giờ chỉ là đề xuất; chưa được giữ chỗ cho tới khi người được mời chấp nhận và tài nguyên họp được xác nhận`.
- Admin room matrix dùng vocabulary riêng: `Phòng khả dụng`, `Đã giữ`, `Đã cấp`, `Xung đột`.
- Semantics `role=grid` với row/column headers, một tab stop; Arrow di chuyển, Home/End tới biên hàng, Ctrl+Home/End tới biên grid, PageUp/PageDown chuyển tuần, Space toggle.
- Active cell ổn định qua rerender/filter; screen reader nghe ngày, giờ bắt đầu/kết thúc, state, lý do invalid/conflict và selected count.
- Nếu virtualize, giữ `aria-rowcount`, `aria-colcount`, `aria-rowindex`, `aria-colindex`; có fallback danh sách/bảng phân trang đầy đủ cho assistive technology.
- Side panel `Khung giờ đã chọn`, virtualized.
- Batch select day/range và undo toast có live announcement; focus không mất sau batch/undo.

### 6.5 Data table

- Sticky header; sortable/filterable.
- Caption cho screen reader.
- Row selection không chỉ checkbox không nhãn.
- Empty state trong table container có CTA.
- Detail drawer giữ filter/scroll state.

### 6.6 Timeline

- Actor avatar/icon, event, provenance, time.
- Internal/private event visual khác public event.
- Correction/supersession link rõ.

### 6.7 Consequence modal

- Title dùng động từ cụ thể.
- Summary affected objects và notifications.
- Required reason.
- Destructive CTA mô tả action.
- Cancel là safe default.
- Max-height theo viewport, đúng một vùng scroll dọc; heading/consequence summary và action footer luôn reachable, không nested horizontal scroll.
- Error summary focusable; khi đóng trả focus về trigger. Dưới reflow threshold dùng full-page confirmation.
- Preview chứa target, exact change-set, revision/hash và expiry. Step-up giữ reason có giới hạn nhưng commit luôn tải/revalidate preview mới.
- Submit có idempotency key, khóa double-submit và chỉ announce success sau authoritative commit.
- `Preview đã cũ`, `Quyền vừa bị thu hồi`, `Phiên hết hạn`, `Server từ chối` đều có next action rõ, updated summary và không tự retry destructive action.

### 6.8 Chart system

- Categorical palette color-blind-safe tách khỏi status colors: blue `#0B57A4`, teal `#087E8B`, purple `#6B4FA1`, brown `#8A5A00`; series còn có marker/pattern riêng.
- Axis/grid/label dùng ink/line tokens; legend luôn ghi đơn vị và denominator.
- Dưới denominator tối thiểu do metric định nghĩa, hiển thị `Không đủ dữ liệu để kết luận`, không phóng đại chart.
- Fixture bị loại khỏi số liệu mặc định và có badge nếu được bật xem.
- Mọi chart có `Xem bảng dữ liệu`, keyboard focus/tooltip tương đương, định dạng số/ngày `vi-VN`.

## 7. Role dashboards

### 7.1 Leader

Top row:

- Dự án đang hoạt động
- Yêu cầu đang xử lý
- Cuộc họp sắp tới
- Vấn đề cần xử lý

Main:

- Request lifecycle timeline
- Candidate/next action
- Upcoming logistics
- Activity

### 7.2 Mentor/Investor

Top:

- Lời mời sắp hết hạn
- Cuộc họp sắp tới
- Trạng thái hồ sơ

Main:

- Invitation inbox prioritized by deadline
- Upcoming meeting
- Profile completeness/interests

### 7.3 Admin

Top:

- Queue cần xử lý
- Provisioning incidents
- Room occupancy
- Appeal overdue

Main:

- Unified queue table
- Response/reliability chart
- Room/capability health
- Recent enforcement timeline

Charts phải có table/text alternative và denominator.

## 8. Forms

- Label luôn visible, không dùng placeholder thay label.
- Required marker + text explanation.
- Helper/error đặt dưới field, error summary đầu form.
- Multi-step form giữ draft/progress.
- URL field hiển thị external-link warning và canonical display rút gọn, không log URL.
- External URL luôn hiện normalized ASCII/punycode host và resource type; không bao giờ ellipsize scheme/host/security status. Chỉ path giữa được rút gọn, query/token không render.
- Viewer được phép có `Xem địa chỉ đầy đủ`, `Sao chép liên kết`, `Mở trong tab mới`; disclosure/focus cung cấp canonical target và cảnh báo site ngoài. Open dùng `noopener,noreferrer`.
- Host invalid/unverified có treatment riêng và confirmation; UI không gọi URL tùy ý là `đã xác minh`.
- OTP inputs hỗ trợ paste, autocomplete phù hợp, không auto-submit bất ngờ.
- TOTP/recovery UI không bao giờ hiển thị lại secret/code plaintext sau acknowledgement.

## 9. Async, empty và error states

- Skeleton giữ cấu trúc.
- Button pending giữ width và có label `Đang...`.
- Operation reference hiển thị ở support detail, không bắt user nhớ raw ID.
- Retry chỉ hiện khi idempotent/safe.
- Permission denied: không tiết lộ object.
- Expired state thay action cũ bằng action hợp lệ kế tiếp.
- Provider error map sang message tiếng Việt ổn định + safe support code.

## 10. Accessibility

- WCAG 2.2 AA.
- Skip link tới main content.
- Landmark navigation/main/aside.
- One H1/page.
- Live regions cho async và deadline transition.
- Dialog trap/restore focus.
- Table header/caption; chart text/table.
- Matrix có instruction cho keyboard và announced state.
- 200% zoom không che CTA; controlled scroll có label/hint.
- Minimum target size 24×24 CSS px, ưu tiên 40px control height.

## 11. Motion

- Landing: promotional sequence duy nhất.
- App: 120–200ms functional transitions.
- Reduced motion loại translate/scale lớn, giữ opacity nhẹ hoặc instant.
- Không animate chart từ 0 nếu gây mất context; update có label.

## 12. Screen inventory

### Public/auth

- Landing
- Role chooser
- Ordinary email/OTP
- Admin password/TOTP
- Context selector
- Session expired

### Leader

- Dashboard
- Project/request stepper
- Candidate results
- Invitation/counter
- Meeting detail
- Feedback/note
- Roster/import/transfer

### Professional

- Dashboard
- Profile draft/review states
- Invitation detail
- Slot/mode selection
- Meeting detail
- Feedback/note
- Sanction/appeal

### Admin/Owner

- Dashboard/queue
- Import mapper/preview/result
- Professional review
- Schedule matrix/room pool
- Meeting incident/recovery
- Subject history
- Case/sanction/appeal
- Admin/Owner security

## 13. Visual QA

- 1366×768, 1440×900, 1920×1080.
- 100%, 125%, 200% zoom.
- Keyboard-only core journeys.
- Screen reader gate: Windows 11 + NVDA stable + Chrome stable; exact versions được ghi trong evidence. Checklist/transcript bắt buộc cho grid arrow/Space/batch/invalid announcement, virtualized và fallback mode, dialog focus restore, live region deadline/async, sortable table và chart→data-table.
- Reduced motion and animation failure.
- Long Vietnamese copy, long names/emails.
- Empty, dense, error, permission, expired, fixture.
- Light theme only.

## 14. Asset policy

- Không dùng official FPT logo.
- Mỗi asset có manifest: repository path, SHA-256, source URL/owner, license+version, attribution, quyền modification/redistribution/self-host, ngày nhập và fallback.
- Generated asset ghi prompt, tool/model, ngày và người tạo; không hotlink runtime.
- `Be Vietnam Pro` chỉ self-host sau license gate và Vietnamese subset/layout test. Nếu gate chưa pass, dùng system sans-serif; `Inter` cũng phải qua cùng gate.
- QA chạy primary/fallback font để bắt layout shift và long-copy overflow.
- Không dùng paid asset/runtime dependency.
- Illustration export ưu tiên SVG; raster chỉ khi cần, nén và có alt/decorative treatment.

## 15. Câu hỏi mở

Không có design decision course-blocking. Exact component library/framework được quyết định trong Architecture nhưng phải giữ token/behavior contract này.
