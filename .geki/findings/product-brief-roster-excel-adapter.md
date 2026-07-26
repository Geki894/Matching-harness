# Focused Review — Roster Excel Adapter

- Packet: `.geki/review/spec/product-brief.md-roster-excel-adapter.json`
- Verification: passed
- Scope: canonical contract, workbook parsing, mapping, merged/hidden/active content, normalization, and approval binding

## REA-01 — The approved change set is not bound to the complete Excel transformation

- Severity: High
- Requirement: Approval must identify the exact workbook bytes and every deterministic transformation that produced the canonical rows.
- Evidence: The preview is bound to a “normalized file hash,” schema version, base roster revision, and operations. Excel output additionally depends on worksheet selection, column mapping, merged-cell fill-down choices, parser/adapter version, and normalization rules, but those inputs are not included in the stated binding.
- Risk: The same workbook hash can produce different canonical rows under a different sheet or mapping, and a mapping/parser change can invalidate what the administrator believed they approved.
- Confidence: High
- Suggested correction: Bind the immutable change set to the raw workbook SHA-256, selected worksheet relationship ID and name, workbook/sheet visibility metadata, exact mapping, explicit fill-down decisions, adapter/parser version, canonical schema version, and canonical row-output hash. Confirmation must rederive or verify all of them before applying.
- Needs user decision: No — this is required for approval integrity.

## REA-02 — The administrator is not explicitly required to approve the adapter transformation

- Severity: High
- Requirement: The approving administrator must see and approve the mapping/provenance that produced the canonical values, especially for a leader-submitted workbook.
- Evidence: The uploader selects the worksheet, confirms mapping, and reviews normalized rows. A later administrator approves the validated change set, but the brief does not require that approver to see the selected source cells, mapping, fill-downs, warnings, or differences from the uploaded workbook.
- Risk: A prospective leader can map a convenient column to `member_role`, omit an unfavorable sheet, or accept a questionable fill-down; the administrator may then approve plausible canonical rows without seeing how they were derived.
- Confidence: High
- Suggested correction: Make the transformation manifest part of the administrator approval view. Show workbook/sheet identity, source-to-target mapping, source cell/range provenance, filled values, ignored columns/rows/sheets, warnings, and canonical output. Approval must cover that manifest and the resulting roster operations as one immutable change set.
- Needs user decision: No — lower-trust submissions cannot rely on uploader-only transformation confirmation.

## REA-03 — Formula-cell handling permits ambiguous reliance on cached values

- Severity: High
- Requirement: Mapped canonical fields must have a deterministic policy for formula cells that does not trust workbook-calculated caches.
- Evidence: The adapter does not execute formulas, but says required values must “resolve to permitted plain cell values under the final parser policy.” An `.xlsx` formula may carry a stale or attacker-chosen cached result even when no calculation is performed.
- Risk: The preview can import a value that is neither the visible current calculation nor a trustworthy literal, including a fabricated leader, email, status, or group code.
- Confidence: High
- Suggested correction: Reject formula cells in every mapped or fill-down source field for the MVP, regardless of cached result. If formula support is later required, require an explicit materialization step that creates a new literal-only canonical artifact and show both the formula source and materialized value before approval.
- Needs user decision: No — accepting cached formula values is incompatible with the stated untrusted/no-execution boundary.

## REA-04 — File extension alone does not enforce the active-content exclusions

- Severity: High
- Requirement: The server must inspect the OOXML package and fail closed on disallowed workbook parts and relationships.
- Evidence: The brief accepts `.xlsx` and rejects `.xlsm`, macros, embedded executable content, and external connections, but an OOXML package can be mislabeled or contain unexpected relationships, embedded objects, external links, OLE parts, or nonstandard content types despite its filename.
- Risk: A parser may ignore dangerous parts while another scanning, preview, or export component processes them, or external-link metadata can leak information and alter displayed values.
- Confidence: High
- Suggested correction: Validate ZIP and OOXML signatures/content types, allowlist required workbook parts and relationship types, and reject any VBA project, OLE/embedded package, external link/connection, DDE-style reference, or unexpected executable content before cell parsing. Never “sanitize then continue” without producing and hashing a new inert artifact.
- Needs user decision: No — the brief already excludes this content.

## REA-05 — Hidden-content warnings have no import disposition

- Severity: High
- Requirement: The adapter must define whether hidden content is excluded, included, or blocks import; a warning alone is insufficient.
- Evidence: Hidden rows and columns are flagged, but the brief does not address hidden or very-hidden worksheets, filtered-out rows, outline-collapsed rows, hidden columns used by formulas, or whether any flagged content contributes canonical records.
- Risk: Records can be imported without appearing in the visible normalization review, or legitimate visible rows can depend on hidden values that the approver cannot assess.
- Confidence: High
- Suggested correction: Enumerate all worksheets with visibility state and all hidden/filtered/collapsed source regions. For the MVP, reject mapped data from hidden or very-hidden sheets and hidden rows/columns; do not import filtered-out records implicitly. Require the uploader to create a visible literal-only sheet or make an explicit, administrator-visible inclusion choice under a defined policy.
- Needs user decision: Yes — decide whether hidden records are always rejected or may be explicitly included after disclosure.

## REA-06 — Worksheet selection is not defined for non-tabular and deceptively similar sheets

- Severity: High
- Requirement: Exactly one explicitly identified worksheet and one bounded table/range must be the source of a normalization attempt.
- Evidence: The uploader selects a worksheet “when more than one data sheet exists,” but “data sheet” is undefined. The brief does not define behavior for chart sheets, empty/cover/instruction sheets, duplicate visible data sheets, hidden sheets, multiple tables on one sheet, or identical worksheet names after normalization.
- Risk: Automatic selection can parse the wrong sheet or combine unrelated tables, while a later workbook edit can make a previously implicit choice resolve differently.
- Confidence: High
- Suggested correction: Always enumerate and require explicit selection of one visible worksheet plus a bounded source table/range, even when only one candidate is detected. Bind the stable OOXML worksheet relationship ID, displayed name, and selected range to the transformation manifest.
- Needs user decision: No — explicit source selection is needed for deterministic normalization.

## REA-07 — Merged-cell fill-down has no testable group-boundary algorithm

- Severity: High
- Requirement: Fill-down must operate only from a known merge anchor over an explicit member-row range and must never infer a group across ambiguity.
- Evidence: The adapter proposes bounded fill-down inside a “visibly identified group block,” but the brief does not define how a block begins/ends, how overlapping merges are handled, whether blank separator rows terminate a block, or how multiple group-level columns with different merge extents are reconciled.
- Risk: A value from one group can be propagated into another group's rows, changing group ownership or leader authority while still producing syntactically valid canonical CSV.
- Confidence: High
- Suggested correction: Define a deterministic supported-layout grammar. Require aligned merge ranges for all group-level fields, derive member rows only within those exact ranges, reject overlaps/misaligned extents/leading blanks, and record each filled canonical cell's source anchor. Any heuristic inference outside that grammar must block normalization.
- Needs user decision: Yes — choose the specific school-sheet layouts the adapter guarantees to support.

## REA-08 — Excel scalar coercion can corrupt identifiers before canonical validation

- Severity: High
- Requirement: Identifier and email fields must preserve exact text and reject values whose original text cannot be recovered.
- Evidence: The adapter flags unsupported cell types but does not define handling for numeric student IDs, leading zeros, scientific notation, dates, booleans, rich text, hyperlinks, Excel's 15-digit numeric precision limit, or differences between stored and formatted/displayed values.
- Risk: Distinct student IDs can collapse, leading zeros can disappear, and the preview can display a formatted value different from the underlying canonical value used for identity binding.
- Confidence: High
- Suggested correction: Define allowed scalar types per canonical field. Require IDs, codes, roles, statuses, names, and emails to originate as literal strings; reject numeric/date/boolean/formula cells for identity fields rather than coercing them. Show source cell address, raw type/value, displayed value, and normalized value whenever they differ.
- Needs user decision: No — lossy coercion cannot safely feed authorization records.

## REA-09 — Workbook resource limits are applied too late

- Severity: High
- Requirement: Parser safety limits must be enforced before and during OOXML decompression and worksheet traversal, not only after canonical rows exist.
- Evidence: Generic file-size and row limits appear under roster validation, but `.xlsx` is a ZIP package whose compressed size can hide excessive uncompressed data, entry counts, shared strings, styles, relationships, or enormous declared worksheet dimensions.
- Risk: A small uploaded workbook can exhaust memory/CPU or trigger parser denial of service before ordinary size/row validation runs.
- Confidence: High
- Suggested correction: Enforce compressed size, total and per-entry uncompressed size, compression ratio, entry count, XML depth/entity policy, shared-string/style counts, worksheet dimensions, cell count, merge count, and parse-time limits before normalization. Abort safely with no partial preview or persisted authority changes.
- Needs user decision: No — concrete thresholds belong in architecture/configuration, but the pre-parse safety boundary is mandatory.
