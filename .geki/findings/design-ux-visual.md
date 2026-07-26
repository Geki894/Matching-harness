# DESIGN review — UX visual

- Packet: `.geki/review/spec/DESIGN.md-ux-visual.json`
- Artifact: `_bmad-output/DESIGN.md`
- Lens: `ux-visual`
- Packet verified before and after review: valid
- Review basis: artifact content referenced by the packet only

## DES-01 — The proposed palette does not define accessible foreground/background pairs

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Every text, icon, border, and focus token needs an allowed foreground/background pairing that meets its WCAG role.
- **Evidence:** Section 2.1 assigns `#F26F21` to primary CTA and active accent and Section 2.3 permits a blue/orange focus ring, but no foreground colors are specified. Calculated contrast against white is approximately 2.97:1 for `#F26F21`, below 4.5:1 for normal text and marginally below 3:1 for a non-text focus indicator. `#B86B00` is 4.08:1 on white; `#68788D`, `#1976D2`, and `#198754` also fall below 4.5:1 when placed on the declared `#F6F8FB` canvas.
- **Risk:** A literal token implementation can make the primary CTA, warning copy, muted copy, links/success text on canvas, or focus indicator fail the stated WCAG 2.2 AA target.
- **Recommendation:** Define semantic pairs, not standalone colors: primary background/foreground/hover/focus, warning text/surface/border, success text/surface/border, link on each allowed surface, and muted text on canvas/card. Preserve FPT orange as fill/accent only with a verified dark foreground, or introduce a darker orange for text/focus. Include automated contrast assertions for every pair.

## DES-02 — Fixed sidebar and fixed-width drawer conflict with the 200% zoom requirement

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** At 200% browser zoom, navigation, primary content, drawer content, and primary actions must remain reachable without overlapping or forcing whole-page two-dimensional scrolling.
- **Evidence:** Section 3.2 fixes the sidebar at 248px and the detail drawer at 420–480px. It only permits controlled horizontal scroll for matrices/tables. At 200% zoom on the 1366px target, the effective CSS viewport is roughly 683px, leaving insufficient space for sidebar + drawer + content. Section 10 nevertheless requires that no CTA be hidden.
- **Risk:** The drawer can cover content/actions, the sidebar can consume most usable width, and users may need to scroll horizontally across the whole application rather than within the intended data region.
- **Recommendation:** Add zoom/narrow-effective-viewport behavior: collapsible/overlay sidebar with persistent accessible menu control; replace the side drawer with a full-page detail or full-width dialog below a tested threshold; keep actions inside the visible region; contain horizontal scroll only within labeled matrix/table wrappers. Add exact 200% screenshots and keyboard tests at 1366×768.

## DES-03 — Weekly matrix state “available” can falsely imply professional availability

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The matrix must visually distinguish administratively enabled proposal slots from confirmed availability or reservation.
- **Evidence:** Section 6.4 defines cell states as “available, selected, invalid, unavailable, conflict.” The product workflow lets a group propose slots; offered slots are not reservations, and the professional decides at invitation time. The design supplies no visible legend or wording that disambiguates “available.”
- **Risk:** Leaders can believe the mentor/investor is free at a displayed time, and professionals can interpret a selected slot as already held. This undermines the core scheduling model.
- **Recommendation:** Rename the group-side base state to `Có thể đề xuất`; label selected cells `Đã chọn để đề xuất`; reserve `Xung đột` for an authoritative known conflict; add a persistent legend and concise statement that slots are not reserved until acceptance and resource confirmation. Use different vocabulary for Admin room availability.

## DES-04 — Interactive component states are not tokenized

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Buttons, links, fields, navigation, chips, rows, and selectable cells need visually consistent default, hover, active, focus-visible, selected, disabled, pending, error, and read-only states.
- **Evidence:** Section 2 defines base colors/type/shape, while component sections mostly define static structure. There are no interaction-state tokens or rules for foreground/border/surface changes, disabled contrast, selected + focus coexistence, or pending versus disabled.
- **Risk:** Stories can invent incompatible states, selected elements may become indistinguishable from focus, disabled controls may look actionable, and destructive/primary hierarchy may drift across screens.
- **Recommendation:** Add a component-state token table and minimum visual anatomy for primary/secondary/destructive buttons, text links, inputs/selects, sidebar items, table rows, chips, tabs, and matrix cells. Require focus-visible to remain distinct from selected/error state and never remove explanatory text for disabled actions.

## DES-05 — Status-chip variants are not mapped to domain statuses

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Each domain status must have one canonical label, icon, semantic tone, and non-judgmental visual treatment.
- **Evidence:** Section 6.1 defines only generic variants (`neutral`, `info`, `warning`, `success`, `danger`, `fixture`). The application contains pending, expired, one-sided reported outcome, disputed, no-show allegation, sanction, appeal, overdue, provisioning failure, and simulated-data states. Section 7 warns against presenting report counts as guilt but provides no mapping for these statuses.
- **Risk:** The same state can appear with different colors/icons across dashboards, while allegations or disputes can be rendered as definitive danger/guilt. Color semantics can also collide: orange is simultaneously brand primary and warning-adjacent.
- **Recommendation:** Add a canonical status map. Treat allegations, disputes, and pending review as neutral/info/warning with provenance text; reserve danger for confirmed destructive/error conditions; distinguish brand accent from warning; specify labels/icons for fixture and terminal states. Require the same mapping in chip, timeline, table, email badge, and chart legend.

## DES-06 — Dashboard chart design lacks a semantic series and comparison system

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Charts need reusable series colors, patterns/markers, axis/legend rules, empty/insufficient-data states, and a defined relation to text/table alternatives.
- **Evidence:** Sections 1 and 7 rely on data visualization, and Section 7.3 requires chart alternatives and denominators. The token set includes only brand/status colors; it does not define categorical/sequential palettes, overlap rules, pattern/marker cues, hover/focus behavior, or how fixture data is visually excluded.
- **Risk:** Admin charts can use status colors as arbitrary series colors, become inaccessible or misleading, and visually imply conclusions from small denominators or fixture data.
- **Recommendation:** Define a small color-blind-safe chart palette separate from status colors, plus marker/pattern alternatives, axis/grid/label tokens, minimum denominator annotation, `không đủ dữ liệu` state, fixture exclusion badge, keyboard-accessible data table toggle, and consistent number/date formatting.

## DES-07 — Long consequence dialogs have no overflow or action-placement contract

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Consequence confirmations must remain understandable and operable at 768px height, 200% zoom, and with long Vietnamese content.
- **Evidence:** Section 6.7 requires affected objects, notifications, reason, and destructive action in one modal. Sections 10 and 13 require 200% zoom and long-copy QA, but the modal specification does not define maximum height, internal scrolling, heading/summary persistence, action placement, or error-focus behavior.
- **Risk:** The final destructive action or cancellation action can be pushed offscreen; nested page/modal scrolling can trap keyboard users; validation errors in the reason field can be missed.
- **Recommendation:** Specify a viewport-bounded dialog with one scroll region, sticky or always-reachable action footer, visible consequence summary, focusable error summary, no nested horizontal scrolling, and a full-page confirmation fallback at the zoom threshold from `DES-02`.

## DES-08 — Truncated external URLs lack a complete inspection and copy treatment

- **Severity:** Medium
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** A shortened display of an unverified external URL must still let an authorized user inspect the real destination before opening it.
- **Evidence:** Section 8 requires a “canonical display rút gọn” and warning but does not specify full-host visibility, accessible name, tooltip/focus disclosure, or a safe copy action.
- **Risk:** Different or malicious-looking destinations can appear identical after truncation; keyboard and screen-reader users may be unable to inspect the complete target before opening it.
- **Recommendation:** Always show the normalized host and file identifier prefix, provide an explicit `Xem địa chỉ đầy đủ` disclosure and `Sao chép liên kết` action for authorized viewers, expose the full destination in the accessible description without placing it in general logs, and use `Mở trong tab mới` with an external-site warning.
