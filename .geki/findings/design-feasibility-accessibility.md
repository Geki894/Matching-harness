# DESIGN — Feasibility/Accessibility Review

- Artifact: `_bmad-output/DESIGN.md`
- Artifact SHA-256: `82d74a6ed8855a0874b24eb76911731117ec373213519a793140b9ad3114b11b`
- Review packet: `.geki/review/spec/DESIGN.md-feasibility-accessibility.json`
- Packet hash: `059a852b7a07cfba0d33597276c9d0d703a74a4b9b4d7a5fc0c31307a0946449`
- Lens: zero-cost, performance, accessibility, desktop zoom, asset policy, component testability, security-sensitive UI

## Finding DFA-01 — Semantic color tokens không có foreground pairing đạt AA

- **Severity:** High
- **Requirement:** Định nghĩa và kiểm thử foreground/background pair cho CTA, warning, muted text và focus ring.
- **Evidence:** Dòng 25 dùng `#F26F21` cho Primary CTA/active accent; dòng 33 dùng `#68788D` cho muted text; dòng 38 dùng `#B86B00` cho warning; dòng 40 tuyên bố WCAG 2.2 AA. Tính theo WCAG contrast: orange/white ≈2.97:1, warning/white ≈4.08:1, muted/canvas `#F6F8FB` ≈4.24:1. Các pair này không đạt 4.5:1 cho normal text; orange cũng dưới 3:1 cho focus indicator/large text.
- **Risk:** CTA text, deadline warnings, helper text hoặc focus ring có thể fail AA dù implementer dùng đúng token. “Có icon/text cue” không sửa contrast của chính text/indicator.
- **Recommendation:** Thêm `on-*` tokens và approved pair matrix cho text, icon, border, focus, surface; đổi shade hoặc foreground để normal text ≥4.5:1 và focus/non-text indicator ≥3:1 trên adjacent colors. Automated contrast tests phải kiểm tra mọi semantic variant, hover, disabled, selected và error state.
- **User decision required:** No — điều chỉnh token/pairing để đáp ứng requirement AA đã chốt.
- **Confidence:** High

## Finding DFA-02 — Fixed shell/drawer chưa có reflow contract ở 200% zoom

- **Severity:** High
- **Requirement:** Định nghĩa layout transformation ở 200% zoom cho shell, forms và detail drawer; chỉ matrix/table mới được dùng two-dimensional scroll có chủ đích.
- **Evidence:** Dòng 68 giữ sidebar fixed 248px, dòng 71 dùng drawer 420–480px, dòng 72 chỉ cho horizontal scroll ở matrix/table. Dòng 264 yêu cầu 200% zoom không che CTA. Ở 1366px zoom 200%, CSS viewport xấp xỉ 683px; sidebar + drawer + padding đã vượt viewport trước khi có main content.
- **Risk:** CTA/modal controls có thể nằm ngoài viewport, focus di chuyển tới content không nhìn thấy, hoặc toàn application tạo horizontal page scroll. Điều này vi phạm reflow cho workflow không phải data grid và làm keyboard/screen-reader navigation khó theo dõi.
- **Recommendation:** Chốt breakpoint theo available CSS width/zoom: sidebar collapse thành menu/drawer, detail drawer chuyển full-page hoặc modal sheet, content là một cột và sticky regions không che focus target. Chỉ matrix/table container được scroll hai chiều với label/hint và sticky headers. QA phải test 1366×768 ở 200% bằng keyboard và long Vietnamese copy.
- **User decision required:** Yes — chọn collapsed-sidebar và full-page/detail-sheet behavior ở zoom cao.
- **Confidence:** High

## Finding DFA-03 — Hero performance chỉ có implementation hints, không có budget

- **Severity:** Medium
- **Requirement:** Đặt measurable load/runtime budget và reference environment cho animated hero.
- **Evidence:** Dòng 95–112 giới hạn animation vào SVG/CSS transform/opacity/stroke-dash, pause offscreen và có static fallback. Section 13 chỉ liệt kê visual QA; không có LCP, JS/SVG bytes/node count, long-task, frame/CPU budget, browser/reference laptop hoặc automated performance check.
- **Risk:** Một SVG nhiều nodes/filter hoặc orchestration script lớn vẫn dùng transform/opacity nhưng làm chậm LCP/input, tiêu CPU/GPU hoặc drop frames trên target laptop. “Runtime failure” fallback có thể không bao giờ được test kích hoạt.
- **Recommendation:** Đặt target browser/laptop và budgets cho LCP, attributable long tasks, animation JS/asset bytes, SVG complexity và offscreen CPU. Static/reduced-motion/failure branches phải có automated screenshot/interaction checks; performance smoke chạy cold-load và background/foreground resume.
- **User decision required:** No — đây là acceptance contract cho intent “performant” hiện có.
- **Confidence:** High

## Finding DFA-04 — Free asset gate và provenance chưa đủ để quyết định font/image hợp lệ

- **Severity:** Medium
- **Requirement:** Định nghĩa asset manifest và pass/fail gate cho font, imagery và generated assets.
- **Evidence:** Dòng 44 dùng `Be Vietnam Pro` nếu self-host/free asset gate pass, fallback Inter/system. Dòng 329 yêu cầu provenance và dòng 330 cấm paid dependency, nhưng không định nghĩa approved source, license/redistribution/self-host permission, attribution, modification, generated-asset record hoặc repository artifact.
- **Risk:** Team có thể tải font/image từ nguồn không cho redistribution, hotlink external asset, hoặc không thể chứng minh zero-cost/license tại demo/handoff. Font fallback có metric khác làm vỡ layout/zoom QA.
- **Recommendation:** Asset manifest ghi file/hash, source URL/owner, license/version, attribution, allowed modification/redistribution, repository path và fallback. Self-host only after license check; subset Vietnamese glyphs và kiểm tra layout bằng cả primary/fallback. Generated asset lưu prompt/tool/date/provenance theo policy dự án.
- **User decision required:** Yes — xác nhận nguồn/font license hoặc chốt system-font-only fallback.
- **Confidence:** High

## Finding DFA-05 — Slot matrix keyboard contract chưa đủ cho accessible grid test

- **Severity:** Medium
- **Requirement:** Định nghĩa semantic grid, navigation keys, announcements và virtualization behavior.
- **Evidence:** Dòng 154–159 chỉ nói day/slot cells, roving tabindex + Space toggle và selected side panel virtualized. Dòng 263 nói matrix có keyboard instruction/announced state. Không nêu `grid/row/gridcell` semantics, row/column headers, arrow/Home/End behavior, focus persistence khi filter/virtualize, `aria-rowcount`, invalid/conflict reason hoặc batch-selection announcement.
- **Risk:** Implementer có thể tạo một tập button/checkbox dùng được bằng chuột nhưng screen reader không hiểu coordinates/state; focus có thể mất khi list virtualized hoặc batch update; conflict/invalid chỉ được truyền bằng màu.
- **Recommendation:** Viết component keyboard/AT contract: roles/labels/headers, one tab stop, arrow/Home/End/Page keys, Space selection, stable active cell, selected count/live announcement, invalid/conflict reason và virtualization metadata. Test với keyboard + ít nhất một browser/screen-reader pairing, dense data, rerender và undo.
- **User decision required:** No — đây là testability detail cho matrix đã chọn.
- **Confidence:** High

## Finding DFA-06 — URL display rút gọn có thể che host/path nhạy cảm

- **Severity:** High
- **Requirement:** Bảo đảm external-link UI luôn lộ verified host/type và không tạo phishing ambiguity.
- **Evidence:** Dòng 240 yêu cầu URL field có warning và “canonical display rút gọn”, không log URL. Không có rule phần nào được truncate, host nào luôn hiện, Unicode/punycode display, copy/open confirmation hoặc distinction giữa stored canonical URL và safe display.
- **Risk:** Truncation có thể che domain giả, query/access token hoặc khác biệt giữa Drive/Meet URL được kỳ vọng và URL thực. Admin/candidate có thể mở link độc hại trong khi UI trông hợp lệ; hiển thị full access-bearing URL lại có thể leak qua screen/share.
- **Recommendation:** Luôn hiển thị normalized ASCII/punycode host và resource type; truncate chỉ path giữa, không che scheme/host hoặc security status. Copy/open dùng protected action, external warning và `noopener/noreferrer`; không render access token/query. Invalid/unverified host phải có distinct blocking/error state.
- **User decision required:** No — đây là security-sensitive rendering rule.
- **Confidence:** High

## Finding DFA-07 — Consequence modal thiếu step-up/stale-preview states cho privileged actions

- **Severity:** Medium
- **Requirement:** Định nghĩa UI states khi destructive/security action cần re-auth, preview stale hoặc commit bị authority race từ chối.
- **Evidence:** Dòng 176–182 định nghĩa modal summary, reason, destructive CTA và safe cancel. Screen inventory dòng 314 có Admin/Owner security. DESIGN không có password+TOTP step-up state, immutable preview/version indicator, stale/reload state, double-submit/pending lock, session-expired return path hoặc success/failure focus/live-region behavior cho privileged mutation.
- **Risk:** UI có thể xác nhận một preview đã đổi, gửi trùng action, mất required reason sau step-up, hoặc hiển thị success dù server từ chối do authority/session epoch. Người dùng có thể lặp destructive action khi pending feedback không rõ.
- **Recommendation:** Consequence component contract phải nhận immutable target/change-set summary + version/hash, giữ reason qua bounded step-up, disable duplicate submit, xử lý stale/permission/session expiry bằng explicit next action, và chỉ announce success sau authoritative commit. Thêm component/integration tests cho step-up required, stale preview, concurrent revocation, server rejection và retry-safe failure.
- **User decision required:** No — đây là UI contract cho security-sensitive actions đã có.
- **Confidence:** High

## Review conclusion

Bảy finding trên là omission/contradiction material trong đúng DESIGN revision đã hash. Không có finding nào dựa trên reasoning của artifact nguồn.
