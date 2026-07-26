# PRD — Feasibility/Security Review

- Artifact: `_bmad-output/prd.md`
- Artifact SHA-256: `a8e0476b523b89f085cc0d560d24ed7ff5713515cc964fea5ce4d031049a9d79`
- Review packet: `.geki/review/spec/prd.md-feasibility-security.json`
- Packet hash: `c69b965d8d0894ffd537d5972381c26c33becd8c5ef761840e2e007b613e9e14`
- Lens: feasibility, security, authentication, authorization, concurrency, audit, cost, reliability, testability

## Finding PRDFS-01 — Privileged recovery không định nghĩa proof cho từng failure mode

- **Severity:** High
- **Requirement:** Định nghĩa factor combination và break-glass proof cho mất TOTP, quên password và mất toàn bộ factor.
- **Evidence:** `FR-AUTH-12` tại dòng 109 phát hành recovery codes khi activation. `FR-AUTH-14` tại dòng 111 chỉ nói recovery atomically rotate factor/code set, revoke session và tăng epoch. PRD không nói proof nào được dùng cho TOTP rebind, password reset, sole-Owner lockout, hoặc Deployment Operator ceremony.
- **Risk:** Implementer có thể cho rebind TOTP bằng password đơn, reset password bằng mailbox OTP đơn, hoặc tạo Operator bypass tái sử dụng. Atomic rotation không bảo vệ được account nếu proof admission quá yếu.
- **Recommendation:** Đặt factor matrix cụ thể: ví dụ mất TOTP cần current password + unused recovery code; quên password cần mailbox OTP + current TOTP hoặc unused recovery code; mất toàn bộ factor dùng one-time deployment ceremony gắn target account/recovery epoch, expiry, execution ID và audit/approval evidence. Mọi recovery consume proof và invalidate old epoch atomically.
- **User decision required:** Yes — phê duyệt factor matrix và authority cho sole-Owner break-glass.
- **Confidence:** High

## Finding PRDFS-02 — OTP controls không có giá trị testable

- **Severity:** Medium
- **Requirement:** Đặt default/upper bounds cho OTP lifetime, attempt limit và resend throttle.
- **Evidence:** `FR-AUTH-03` tại dòng 100 yêu cầu OTP “short-lived”, attempt-limited và resend-throttled nhưng không có duration, count, cooldown/window hoặc config authority. Các test không thể phân biệt implementation đạt hay không.
- **Risk:** Threshold quá rộng làm tăng brute-force/replay và email abuse; threshold quá chặt gây lockout demo. Mỗi implementer có thể chọn giá trị khác nhau, làm security acceptance không lặp lại.
- **Recommendation:** Ghi server-authoritative TTL, verification attempts, resend minimum interval, rolling request limit và replacement behavior; cho phép Architecture cấu hình trong upper/lower bounds đã phê duyệt. Thêm boundary/race tests cho expiry, replacement và simultaneous verify.
- **User decision required:** Yes — chốt các bounds hoặc ủy quyền rõ cho Architecture trong một phạm vi cụ thể.
- **Confidence:** High

## Finding PRDFS-03 — “Bounded” import và slot payload không có giới hạn định lượng

- **Severity:** Medium
- **Requirement:** Đặt giới hạn file/row/cell/decompressed payload và số slot/request.
- **Evidence:** `FR-GRP-09` tại dòng 123 yêu cầu parser bounded nhưng không có size/row/cell/decompressed/time limits. `FR-REQ-02` tại dòng 147 nói offered slots không giới hạn nghiệp vụ nhưng technical payload phải bound, cũng không nêu bound. Không có numeric limit nào khác trong PRD.
- **Risk:** XLSX/CSV hoặc request payload lớn có thể cạn memory/CPU/storage trên free tier, kéo dài preview/locking và tạo denial of service. “Không giới hạn nghiệp vụ” có thể bị hiểu là API chấp nhận vô hạn.
- **Recommendation:** Đặt maximum upload bytes, decompressed bytes, sheets, rows, cells, text length, parser duration và slots/request; reject trước expensive normalization. Tách business flexibility khỏi technical pagination/batching và kiểm thử tại limit, limit+1, compressed-bomb và duplicate-heavy cases.
- **User decision required:** Yes — chốt UX/business-visible slot limit; file/parser bounds có thể do Architecture đề xuất và readiness phê duyệt.
- **Confidence:** High

## Finding PRDFS-04 — Manual link và room ngoài pool chỉ được gọi là “verified”

- **Severity:** High
- **Requirement:** Định nghĩa acceptance contract cho manual online link và out-of-pool room trong recovery.
- **Evidence:** `FR-MTG-10` tại dòng 195 cho Admin dùng `manual verified link` hoặc `out-of-pool room`, nhưng không định nghĩa HTTPS/provider allowlist, per-meeting uniqueness, ownership/access proof, server-fetch prohibition, canonical room ID, interval conflict lock hoặc reservation attestation. `FR-MTG-07` chỉ bảo vệ room allocation thông thường.
- **Risk:** Admin có thể gắn reused/malicious URL, link không có host/access phù hợp, hoặc room ngoài pool bị double-book. Recovery path có thể bypass chính security/reliability invariants của managed provisioning.
- **Recommendation:** Manual link phải HTTPS, provider-allowlisted, unique per meeting, chứng minh organizer/attendee access và không server-fetch arbitrary URL. Room ngoài pool phải có canonical resource ID, same interval conflict guard và authoritative reservation reference/attestation. Mọi check, reason và source được audit trước confirmation.
- **User decision required:** Yes — phê duyệt provider allowlist và nguồn attestation hợp lệ.
- **Confidence:** High

## Finding PRDFS-05 — Không có wrong-recipient containment cho access-bearing logistics

- **Severity:** High
- **Requirement:** Định nghĩa privacy notice, bounce/error visibility và containment khi roster email thuộc sai người thật.
- **Evidence:** `FR-NOT-03` tại dòng 208 gửi Meet link/room logistics cho active roster snapshot; `FR-NOT-05` tại dòng 210 chỉ nói delivery failure không block confirmation; `FR-NOT-08` tại dòng 213 chỉ allowlist course egress. PRD không có correction/report-abuse path, wrong-recipient incident, retry fence, guest/access revocation hoặc resource rotation.
- **Risk:** Một roster typo vẫn có thể gửi Meet link và guest list cho người không dự kiến. Retry có thể tiếp tục leak; sửa roster sau đó không thu hồi URL/event đã gửi. Chỉ allowlist demo không giải quyết containment trong logic sản phẩm.
- **Recommendation:** First non-account message phải có minimal source/privacy notice và signed non-enumerating correction/report-abuse path. Confirmed wrong recipient atomically fences retries/future delivery, tracks guest/access revocation, và nếu không chứng minh revocation thì rotate/fence compromised meeting resource trước khi giữ `confirmed`.
- **User decision required:** No — đây là containment bắt buộc cho dữ liệu mà PRD đã cho phép gửi.
- **Confidence:** High

## Finding PRDFS-06 — Meeting state machine mâu thuẫn với provisioning recovery

- **Severity:** High
- **Requirement:** Sửa state model để biểu diễn recovery incident, replacement và transition sau meeting end.
- **Evidence:** `FR-MTG-09`–`FR-MTG-12` tại dòng 194–197 yêu cầu `provisioning-failed`, recovery incident, no-fault cancellation và replacement meeting. Nhưng section 6.3 dòng 279–285 ghi `provisioning → confirmed | provisioning-failed → awaiting-feedback ...`, có thể đọc là `provisioning-failed` đi vào feedback, và không có recovery states/transitions. `confirmed → awaiting-feedback` cũng không được biểu diễn rõ.
- **Risk:** Stories/API/database có thể implement state graph khác nhau; worker có thể đưa failed meeting vào feedback hoặc bỏ mất accepted pairing/recovery deadline. Test fixture và audit transition không có canonical expected graph.
- **Recommendation:** Tách `Meeting` và `ProvisioningRecoveryIncident` state machines. Ghi rõ `provisioning → confirmed | provisioning-failed | cancelled`, `confirmed --meeting_end--> awaiting-feedback`, incident retry/recovered/awaiting-reschedule/closed-failed, và replacement tạo meeting ID mới. Liệt kê guards/idempotent terminal transitions.
- **User decision required:** No — đây là sửa contradiction với FR hiện có.
- **Confidence:** High

## Finding PRDFS-07 — Audit coverage không có event schema tối thiểu

- **Severity:** Medium
- **Requirement:** Định nghĩa fields và outcome semantics bắt buộc cho audit events.
- **Evidence:** `FR-ADM-05` tại dòng 256 liệt kê category được audit; `FR-ADM-06` và `NFR-08` yêu cầu redaction/append-only/purpose-bound access. PRD không yêu cầu actor/account/context, subject, server time, correlation/idempotency ID, reason, result/failure code, source metadata hoặc supersession link trên từng event.
- **Risk:** Hai implementation đều có thể “audit auth/provisioning” nhưng một bên không đủ dữ liệu điều tra race, denied authorization, retry hoặc Operator action. Thiếu safe schema cũng khuyến khích copy raw payload/URL vào audit.
- **Recommendation:** Đặt common audit envelope và event-specific safe fields; yêu cầu success/failure/denial, stable actor/subject IDs, entry point/assurance/context, server timestamp, correlation/idempotency, reason/result và supersession. Authentication, recovery, fixture/egress, Drive access, reconciliation, enforcement và audit-read events cần acceptance examples/redaction tests.
- **User decision required:** No — đây là testability contract cho audit đã nằm trong scope.
- **Confidence:** High

## Finding PRDFS-08 — Zero-cost gate chưa có pass/fail checklist

- **Severity:** Medium
- **Requirement:** Biến external free-tier BOM gate thành acceptance artifact cụ thể.
- **Evidence:** `NFR-01` tại dòng 335 yêu cầu runtime 0 đồng, không paid fallback. External gate 3 tại dòng 393 chỉ ghi “Free-tier BOM/quota/smoke test” cho providers, không yêu cầu exact account owner, plan/prerequisites, hard/rate limits, bounded rehearsal/live volume, retry headroom, pre-demo quota check, idle/suspension behavior hoặc cleanup.
- **Risk:** Một provider được gọi là free nhưng cần verified domain/payment method/trial credit hoặc hết quota sau rehearsal. Gate có thể được đánh pass bằng ước lượng không tái lập và demo vẫn fail.
- **Recommendation:** BOM phải dated và ghi exact provider/account owner, plan, setup, hard/rate/storage/egress limits, reserved demo volume, retry margin, alert threshold, smoke result, cleanup/reset và pre-demo check. Thiếu capacity làm capability fail-closed; không auto-upgrade/paid fallback.
- **User decision required:** No — checklist này operationalize NFR chi phí hiện có.
- **Confidence:** High

## Finding PRDFS-09 — `terminal` trong retention matrix chưa được định nghĩa theo class

- **Severity:** Medium
- **Requirement:** Map terminal boundary và cleanup action cho từng domain class.
- **Evidence:** Section 12 dòng 374–384 giữ note/feedback/report/sanction/appeal và “ordinary domain content” đến 180 ngày sau `terminal`. PRD không định nghĩa terminal timestamp cho long-lived group, indefinite sanction, reopened outcome, amended allegation, withdrawn/decided appeal hoặc domain record có nhiều lifecycle liên kết.
- **Risk:** Cleanup worker có thể xóa quá sớm khi outcome/case reopen, hoặc giữ vô hạn group/sanction không có terminal. Một generic timestamp không đủ để resolve retention race và referential tombstone.
- **Recommendation:** Tạo typed retention matrix: class, terminal event, reopen/supersession effect, retention timestamp, deletion/redaction/pseudonymization result và minimum tombstone. Cleanup compare-and-set lifecycle/retention version; indefinite active records không được coi terminal nhưng phải có policy review path.
- **User decision required:** Yes — phê duyệt terminal semantics cho long-lived/indefinite records.
- **Confidence:** High

## Review conclusion

Chín finding trên là các omission/contradiction material trong đúng revision đã hash. Không có finding nào dựa trên reasoning hoặc findings của artifact nguồn.
