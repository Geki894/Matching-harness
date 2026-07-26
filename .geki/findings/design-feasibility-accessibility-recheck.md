# DESIGN — Feasibility/Accessibility Recheck

- Artifact: `_bmad-output/DESIGN.md`
- Artifact SHA-256: `5e43847f94e29213b6aae1c871f63e5a70f014886938c6b59be5697820b098d2`
- Review packet: `.geki/review/spec/DESIGN.md-feasibility-accessibility-recheck.json`
- Packet hash: `aa2f5b03cb97d4b61378d29be64db56527211570c227e7331e77fc3b02629a8c`
- Lens: feasibility/accessibility recheck
- Result: **2 material findings remain**

## Finding DFAR-01 — Performance budget chưa có reproducible device profile

- **Severity:** Medium
- **Requirement:** Định nghĩa hardware hoặc standardized throttling profile cho hero performance acceptance.
- **Evidence:** Dòng 147 đặt LCP ≤2.5 giây và không có hero-attributable long task >50ms trên “laptop tham chiếu 1366×768, Chrome/Edge hiện hành”. Viewport 1366×768 không mô tả CPU, RAM, GPU, power mode, network/cache hoặc browser version. Dòng 150 yêu cầu performance smoke nhưng không chốt profile chạy.
- **Risk:** Cùng implementation có thể pass trên laptop mạnh và fail trên laptop demo; kết quả không tái lập giữa developer, CI và evaluator. LCP cold-load cũng thay đổi mạnh theo cache/network nếu test setup không cố định.
- **Recommendation:** Ghi exact course laptop model/spec hoặc một CI/browser throttling profile được version hóa: browser version/channel, CPU slowdown, network latency/bandwidth, cold cache, power mode và number of runs/percentile. Lưu trace/result làm acceptance evidence; target viewport chỉ là một dimension riêng.
- **User decision required:** No — Architecture/QA có thể chọn và ghi profile, miễn dùng nhất quán.
- **Confidence:** High

## Finding DFAR-02 — Screen-reader semantics chưa có AT compatibility test gate

- **Severity:** Medium
- **Requirement:** Chọn ít nhất một supported desktop browser/screen-reader pairing và thêm component/journey acceptance.
- **Evidence:** Dòng 213–214 quy định screen-reader announcements, ARIA grid metadata và AT fallback; dòng 221 yêu cầu table caption. Tuy nhiên Visual QA dòng 388–397 chỉ có keyboard-only, zoom, reduced motion, copy và state tests; không có NVDA/JAWS/VoiceOver pairing, announcement transcript hoặc virtualized-grid AT test.
- **Risk:** ARIA markup có thể hợp lệ tĩnh nhưng không được hỗ trợ như dự kiến trong browser/AT thực tế; focus/announcement có thể mất khi rerender, batch select hoặc virtualize. Keyboard pass không chứng minh screen-reader usability.
- **Recommendation:** Chốt tối thiểu một Windows pairing phù hợp course environment, ví dụ NVDA + Chrome/Edge, cùng supported versions. Test matrix/grid navigation, selected-count/invalid reason announcement, virtualized/fallback mode, dialog focus restore, live regions, sortable table và chart-table alternative; lưu checklist/transcript hoặc automated accessibility evidence nơi khả thi.
- **User decision required:** Yes — chọn supported browser/AT pairing cho course QA.
- **Confidence:** High

## Closed areas

Color pairing, 200% zoom reflow, asset manifest/license gate, matrix semantics, safe URL display và privileged consequence-modal states đã có contract cụ thể trong revision này; không còn material finding ở các phần đó.
