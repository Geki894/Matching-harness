# PRD — Feasibility/Security Recheck

- Artifact: `_bmad-output/prd.md`
- Artifact SHA-256: `167adcbc703d1b97ca848637a9b75dfa0b2852bc3b382616ea58aa0190a1af34`
- Review packet: `.geki/review/spec/prd.md-feasibility-security.json`
- Packet hash: `e3da5fbbda7aecf4d57ab2d0bda431c86cfac084a17790d0ac15723faa3c1386`
- Scope: recheck PRDFS-01..09; ngoài phạm vi chỉ critical
- Result: **1 material finding remains**

## Finding PRDFSR-01 — “All eligible slots” có thể vượt request-body limit

- **Severity:** Medium
- **Requirement:** Làm cho technical slot maximum và 256 KB transport bound đồng thời khả thi, testable.
- **Evidence:** `FR-REQ-02` tại dòng 152 định nghĩa technical maximum là toàn bộ deduplicated eligible slot-version IDs trong horizon 30 ngày, đồng thời giới hạn request body 256 KB. PRD không giới hạn số slot-version mà schedule version có thể tạo, không chứng minh toàn bộ tập luôn fit 256 KB, và không có batching/server-side selection-set contract.
- **Risk:** Một schedule hợp lệ nhưng granular có thể tạo tập IDs lớn hơn transport limit. UI buộc phải cắt business choice trái requirement, API phải nhận payload vượt bound, hoặc client/server chọn khác tập slot. Boundary test không có expected behavior.
- **Recommendation:** Chọn một contract: (a) đặt maximum slot-version count/encoded bytes trên schedule version để toàn bộ tập luôn fit; hoặc (b) tạo server-side selection-set/filter token và submit theo reference; hoặc (c) cho batching có atomic finalization và immutable aggregate hash. `limit`/`limit+1` phải có acceptance test.
- **User decision required:** Yes — chọn cap business-visible hay server-side/batched representation.
- **Confidence:** High

## Remediation status

- **PRDFS-01 PASS:** `FR-AUTH-15/16` định nghĩa factor matrix và one-time sole-Owner ceremony.
- **PRDFS-02 PASS:** `FR-AUTH-03` có TTL, verify/resend counts và replacement behavior.
- **PRDFS-03 PARTIAL:** File/parser bounds đã cụ thể tại `FR-GRP-09A`; slot payload còn finding trên.
- **PRDFS-04 PASS:** `FR-MTG-10A` ràng buộc HTTPS host, uniqueness, access proof, no server-fetch và room attestation/conflict lock.
- **PRDFS-05 PASS:** `FR-NOT-09/10` có privacy/correction path và wrong-recipient containment/rotation.
- **PRDFS-06 PASS:** Section 6.3 tách meeting/recovery transitions và cấm `provisioning-failed` đi thẳng feedback.
- **PRDFS-07 PASS:** `FR-ADM-07` định nghĩa common audit envelope và safe failure/denial events.
- **PRDFS-08 PASS:** `NFR-11` định nghĩa dated exact-account BOM/pass-fail checklist.
- **PRDFS-09 PASS:** Section 12 map typed retention anchors, reopen/version CAS và actions theo class.

## Residual risk

Các remediation đã PASS vẫn cần Architecture/Story hiện thực transaction, storage, parser và cleanup primitives cùng automated boundary/race tests. Recheck không xác nhận implementation.
