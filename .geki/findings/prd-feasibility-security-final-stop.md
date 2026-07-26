# PRD — Final Selection-set Stop-check

- Artifact: `_bmad-output/prd.md`
- Artifact SHA-256: `2b50b8bcd7257cc260f49cebe068230e538e472c286edf668fd0ed421227eb37`
- Review packet: `.geki/review/spec/prd.md-feasibility-security.json`
- Packet hash: `044243086c456c39d20993db7689ffc2e1c0cdf185905e566b3a835f13b02b91`
- Scope: chỉ server-side draft selection set/request-body refinement
- Result: **1 material finding remains**

## Finding PRDFSTOP-01 — Bounded batch và freeze race chưa testable

- **Severity:** Medium
- **Requirement:** Đặt batch limits và state/CAS rules cho mọi mutation của `slot_selection_set`.
- **Evidence:** `FR-REQ-02` tại dòng 152 đã định nghĩa server-side draft set, owner/request draft, schedule version, monotonic version, content hash và final submit bằng ID + expected version/hash rồi atomic revalidate/freeze. Tuy nhiên “idempotent bounded batches” không có maximum IDs/bytes/operations; 256 KB chỉ được gắn rõ với final-submit body. Requirement cũng không nói mutation sau `frozen` bị reject, hay freeze và in-flight batch update serialize thế nào.
- **Risk:** Batch endpoint có thể nhận payload lớn và tái tạo resource-exhaustion/transport ambiguity ban đầu. Update commit sau freeze có thể làm frozen content khác content hash đã final-submit; hoặc silently mất user selection.
- **Recommendation:** Đặt maximum IDs và encoded bytes/batch, maximum active draft sets/account/request và expiry/cleanup. Mỗi add/remove batch phải gửi expected set version, re-authorize owner/request/schedule scope và CAS `mutable`; freeze CAS cùng state/version/hash và thắng mọi earlier-started update chưa commit. Mutation vào `frozen|expired` bị reject với current version/hash; thêm limit/limit+1 và update-vs-freeze race tests.
- **User decision required:** No — Architecture có thể chọn numeric batch/storage bounds trong free-tier capacity; PRD cần yêu cầu chúng trở thành recorded config và acceptance evidence.
- **Confidence:** High

## Closed aspects

- Server-side draft representation đã loại yêu cầu gửi toàn bộ slot IDs trong final body.
- Ownership binding, schedule version, monotonic version, content hash, expected version/hash và atomic final revalidation/freeze đã được nêu.
- Finding còn lại chỉ giới hạn ở batch bound và mutation/freeze race semantics.
