# Roster Excel Adapter Rerun

- Packet: `.geki/review/spec/product-brief.md-roster-excel-adapter-rerun.json`
- Verification: passed
- Result: Two high-confidence omissions remain beyond the explicit open decisions.

## REAR-01 — Canonical mapping cardinality and derived-field rules are undefined

- Severity: High
- Requirement: Every required canonical field must be populated exactly once by an approved source column or an explicitly declared adapter-generated value.
- Evidence: The adapter displays source-column-to-canonical-field mapping, but the brief does not prohibit two source columns from targeting one canonical field, one source column from populating unrelated fields, or required fields from being omitted. It also does not define how adapter metadata such as `schema_version` is supplied when a school workbook has no matching column.
- Risk: A syntactically populated canonical row can derive identity or authority fields from the wrong column, while the manifest still records the mapping and the ordinary value validator may not detect the semantic duplication.
- Confidence: High
- Suggested correction: Require a total mapping for all mandatory canonical targets, with each target mapped exactly once. Prohibit source-column reuse across unrelated targets. Allow generated constants or derived values only through versioned adapter rules shown in the manifest and approval preview; never infer a missing authority-bearing field.
- Needs user decision: No — this is required to preserve the canonical contract.

## REAR-02 — OOXML validation does not explicitly reject XML entities or ambiguous ZIP entries

- Severity: High
- Requirement: Allowed OOXML parts must still be parsed with entity expansion disabled and resolved from an unambiguous, traversal-safe package namespace.
- Evidence: The adapter allowlists content types and relationships and enforces general XML/resource limits, but the brief does not prohibit DTD/external-entity declarations, duplicate ZIP entries resolving to the same normalized part name, absolute/traversal paths, or conflicting case-normalized part names.
- Risk: An otherwise allowlisted workbook can trigger XML external-entity access, expansion denial of service, or parser-dependent selection of one of several conflicting workbook or worksheet parts. The approved canonical output could then differ across libraries or environments.
- Confidence: High
- Suggested correction: Reject DTD and all external/general entity declarations, disable entity resolution in every XML parser, canonicalize package part names, reject absolute/traversal paths and duplicate normalized names, and require one unambiguous part for every allowlisted relationship target before normalization.
- Needs user decision: No — this is a fail-closed parser invariant, not a product-policy choice.

## Rerun Disposition

Hidden/filtered-content treatment and the exact supported merged-sheet layouts are explicit open decisions and are not duplicated here. The prior findings on transformation binding, administrator provenance review, formulas, active content, sheet/range selection, scalar coercion, and pre-parse limits are represented in the revised artifact. No other qualifying omission was found; residual implementation and policy risk remain.
