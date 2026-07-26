# PRD review — UX flow

- Packet: `.geki/review/spec/prd.md-ux-flow.json`
- Artifact: `_bmad-output/prd.md`
- Lens: `ux-flow`
- Packet verified before and after review: valid
- Review basis: artifact content referenced by the packet only

## UX-01 — Generic state sentence is not a testable state contract

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Every actor-facing operation needs an explicit state-to-screen contract covering loading, empty, error, permission denied, expired, and recovery/next action.
- **Evidence:** Section 10 only says that all empty/loading/error/permission/expired/session-expired/fixture states must have Vietnamese copy and a next action. The PRD does not map those states to the workflows in `FR-GRP-03..10`, `FR-MAT-08..10`, `FR-INV-09..10`, `FR-MTG-09..12`, `FR-FBK-01..09`, or `FR-ENF-09..14`.
- **Risk:** Designers and implementers can satisfy the sentence with generic banners while omitting critical recovery screens. Acceptance tests cannot determine what each role sees, which actions are enabled, or where the user goes next.
- **Recommendation:** Add a UX state matrix per major object (`import`, `profile`, `request`, `invitation`, `meeting`, `feedback`, `case/appeal`). For each state, specify actor, headline, minimum explanation, primary/secondary action, disabled actions, deadline display, and destination after action.

## UX-02 — The three-entry login chooser does not resolve multi-context accounts

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Entry-point and active-context selection must be deterministic without exposing account membership before authentication.
- **Evidence:** Section 10 defines three entry choices: Leader, Mentor/Nhà đầu tư, and Admin. `FR-AUTH-02` prohibits pre-auth role disclosure, while `FR-AUTH-08`, `FR-PRO-01`, and `FR-PRO-08` allow an ordinary account to have multiple contexts and require an explicit active context.
- **Risk:** A person who is both mentor and investor—or who also represents a group—has no specified post-OTP path. Wrong-entry behavior may leak roles, create a dead end, or accidentally enter the wrong authority context.
- **Recommendation:** Specify: the entry choice is only an authentication intent; the pre-OTP response remains identical; after successful OTP the app lists only eligible contexts for that entry; zero eligible contexts shows a non-sensitive support/registration path; one enters directly; multiple require explicit selection. Define a persistent context indicator and an explicit context-switch action that re-authorizes every destination.

## UX-03 — Unlimited offered slots lack a usable and accessible interaction model

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The slot editor must support the intentional absence of a business maximum without turning selection, validation, or review into an unbounded visual task.
- **Evidence:** `FR-REQ-02` allows an unlimited number of offered slots; `FR-REQ-03`, `FR-MTG-02`, and `FR-MTG-17` add lead-time, mode, version, and timezone constraints. Section 10 does not define the schedule editor beyond the authenticated shell.
- **Risk:** A dense calendar grid can become unusable by keyboard, at browser zoom, or with many selections. Validation failures may be hard to locate, and users may unknowingly submit duplicated, expired, overlapping, or mode-incompatible slots.
- **Recommendation:** Require a keyboard-operable weekly matrix plus a separate ordered “slot đã chọn” list. Support range/batch selection, per-slot mode availability, clear `Asia/Ho_Chi_Minh` labels, deduplication, validation summary linked to invalid rows, remove/undo, and virtualization or pagination of long selections. Do not add an artificial business cap.

## UX-04 — Long-running and externally provisioned operations have no pending/recovery UI contract

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Async operations must expose a resumable, duplicate-safe UI state until the authoritative terminal result is known.
- **Evidence:** Imports can parse and preview large CSV/XLSX files (`FR-GRP-03..10`), matching can reevaluate (`FR-MAT-08..10`), notifications use an outbox (`FR-NOT-05..08`), and meeting provisioning can retry, compensate, reconcile, and enter recovery (`FR-MTG-04..12`). Section 10 gives no operation-specific pending or retry behavior.
- **Risk:** Users can double-submit, leave a page believing a meeting is confirmed, or receive a generic failure while the server is still processing. Admin recovery and participant-facing status can diverge.
- **Recommendation:** Define distinct `đang xử lý`, `đã xếp hàng`, `cần xử lý`, `thất bại có thể thử lại`, and terminal states. Disable duplicate primary actions, preserve an operation/reference ID, allow safe page leave/return, and reconcile on reload. For meetings, never show “Đã xác nhận” before `FR-MTG-04`; show provisioning progress, participant-safe incident copy, Admin recovery actions, and the six-hour deadline.

## UX-05 — Accessibility requirements are too broad for the densest controls

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Accessibility behavior must be specified for navigation, forms, calendars, data tables, charts, dialogs, notifications, and validation—not only visual focus and color.
- **Evidence:** `NFR-04` mentions focus, reduced motion, pause/replay, readable contrast, and non-color status cues. `NFR-10` allows browser zoom, while Section 10 fixes a left sidebar and the product includes schedule matrices, Admin queues, tables, charts, OTP/TOTP forms, and modal-like destructive actions.
- **Risk:** The app may technically show focus yet remain unusable with screen readers, 200% zoom, or keyboard-only operation. Fixed navigation and wide tables can hide content or trap focus at the stated laptop target.
- **Recommendation:** Make WCAG 2.2 AA the course-demo acceptance target for app-authored UI. Add requirements for semantic landmarks/headings, skip link, accessible names/descriptions, error association and summary, live regions for async results, focus placement/restoration, dialog focus containment, table headers/captions, chart text alternatives, calendar keyboard model, and visible content at 200% zoom using controlled horizontal scrolling where reflow is intentionally not provided.

## UX-06 — Deadline and expiry behavior is not expressed in user-facing terms

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Every timed state must show a consistent absolute deadline, relative countdown, timezone, expiry consequence, and next valid action.
- **Evidence:** Section 7 contains at least fifteen timing rules. `FR-INV-11` says deadline wins at `now >= deadline`; `FR-MTG-13..15`, `FR-FBK-07..09`, and `FR-ENF-11..13` introduce cutoffs that change available actions. The UX summary only requires generic expired-state copy.
- **Risk:** Users can misread “còn 12 giờ,” attempt an action at the boundary, or not understand why a button disappeared. This is especially harmful for 36-hour invitations, 12-hour counters/cancellations, the six-hour recovery boundary, feedback cutoff, and appeals.
- **Recommendation:** Define one deadline component with Vietnamese absolute date/time, `Asia/Ho_Chi_Minh`, server-derived relative time, and a refresh-at-boundary behavior. Each workflow must specify the disabled action and replacement action after expiry. On a boundary race, show the authoritative new state and preserve entered text where safe.

## UX-07 — Vietnamese content and role terminology are not governed enough to prevent mixed-language UI

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** App-authored copy needs a canonical Vietnamese terminology and error-message contract.
- **Evidence:** Metadata and `NFR-09` require Vietnamese and prohibit raw enums/provider errors, but the requirements repeatedly use UI-adjacent English terms such as `Leader`, `candidate`, `request`, `counter-propose`, `proposal problem`, `profile`, `sanction`, `snapshot`, and `delta`. Section 10 also labels the entry as “Leader.”
- **Risk:** Screens produced by different Stories can mix English and Vietnamese, confuse the distinction between mentor and investor, or expose internal/provider vocabulary in errors and statuses.
- **Recommendation:** Add a content glossary mapping every role, object, action, status, and error category to approved Vietnamese labels. Keep internal enum values out of UI. Specify the allowed exceptions (`Mentor Booking`, `FPT`, `Google Meet`, `Google Calendar`, email/URL/technical values, imported/user content, and unavoidable third-party surfaces).

## UX-08 — Destructive and authority-changing actions do not state their consequences before confirmation

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Irreversible or broad-impact actions must preview scope and consequences before the final mutation.
- **Evidence:** The PRD requires group soft dissolution (`FR-GRP-15`), leader transfer (`FR-GRP-12..14`), request withdrawal (`FR-REQ-10`), cancellation/late cancellation (`FR-MTG-13..16`), profile revoke (`FR-PRO-06`), and sanctions (`FR-ENF-03..08`). Reason fields and audit exist, but no confirmation-summary requirements are defined.
- **Risk:** A validly authorized user can unintentionally close dependent work, cancel future meetings, revoke sessions, notify recipients, or make shared content immutable without understanding the blast radius.
- **Recommendation:** Require a consequence summary before commit: affected entity, meetings/invitations closed, notifications sent, authority/session changes, recoverability, required reason, and effective time. Use explicit action labels instead of generic “Xác nhận”; restore focus and announce the result after completion.
