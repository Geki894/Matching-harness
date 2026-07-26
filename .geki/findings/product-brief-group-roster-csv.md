# Focused Review — Group Roster CSV

- Packet: `.geki/review/spec/product-brief.md-group-roster-csv.json`
- Verification: passed
- Scope: roster authority, leader invariant and transfer, external identities, non-login attendees, and school-sheet compatibility

## GRC-01 — Official imports and leader submissions have no source-precedence rule

- Severity: High
- Requirement: The authoritative roster revision must be distinguishable from a non-authoritative proposal, and lower-trust submissions must not overwrite it implicitly.
- Evidence: An administrator may import an official roster, while a prospective leader may submit a roster that grants no access until approval. Both then enter the same preview of creates, updates, deactivations, and transfers, but the brief defines no source metadata, precedence, or restriction on which existing records a leader submission may propose changing.
- Risk: An administrator can accidentally approve a leader-supplied file as a replacement for the official roster, deactivating members or transferring leadership without evidence from the school source.
- Confidence: High
- Suggested correction: Persist source type, submitter, academic context, source hash, and approval evidence on every roster revision. Treat a leader upload as a proposed diff against a named authoritative revision; it must not propose deactivation or leadership transfer of an existing approved group unless the administrator explicitly promotes those individual changes with the required evidence.
- Needs user decision: Yes — define the evidence and precedence policy for official roster changes versus group-submitted corrections.

## GRC-02 — A prospective-leader submission is not bound to its claimant

- Severity: High
- Requirement: A non-authoritative submission must identify who submitted it and how that person relates to the proposed group and leader row.
- Evidence: A “prospective group leader” may upload a roster, but the brief does not require an authenticated verified submitter, require the submitter email to match the proposed active `leader` row, or define a sponsor/delegation exception.
- Risk: Any user can submit a plausible roster naming themselves or another address as leader, shifting the entire authenticity burden to an administrator viewing CSV data.
- Confidence: High
- Suggested correction: Require an authenticated, verified submitter and display their immutable account identity beside the proposed leader identity. Require a match to the proposed leader row for the MVP, or route mismatches through an explicitly labeled sponsor/delegation workflow. Approval must remain separate from submission.
- Needs user decision: Yes — decide whether anyone other than the proposed leader may submit a roster and what evidence permits it.

## GRC-03 — The exactly-one-leader invariant is not tied to the resulting group state

- Severity: High
- Requirement: Every active group must have exactly one active leader after the complete change set is applied, regardless of import mode.
- Evidence: The template requires one normalized `leader`, but the workflow may be delta or snapshot and may permit row-level partial success. The brief does not say that validation evaluates the post-import roster—existing rows plus proposed changes—or that the leader demotion and promotion form one indivisible per-group operation.
- Risk: A delta can add a second leader without removing the first, and a partial batch can commit the demotion but fail the promotion, leaving zero active leaders and inconsistent application authority.
- Confidence: High
- Suggested correction: Validate the exactly-one-active-leader invariant on each group's resulting state under the locked base revision. Treat every leader transfer and all rows required to preserve that invariant as one atomic per-group unit even if unrelated groups use row-level partial success.
- Needs user decision: No — this is necessary to satisfy the stated invariant.

## GRC-04 — Roster leadership and activated representative authority are conflated

- Severity: High
- Requirement: The system must represent an official leader row separately from whether that person has claimed and activated an application account.
- Evidence: Imported assignments begin unclaimed and bind only after identity evidence succeeds, but the MVP is also described as authorizing exactly one representative account per group. Transfers require the old authority to be revoked atomically with activation of a verified new account.
- Risk: An official roster can name a new leader who has not registered yet. The import then must either reject the authoritative roster, retain application authority for a person who is no longer leader, or leave the group without an authorized representative—none of which is modeled.
- Confidence: High
- Suggested correction: Separate `roster_leader` from representative grant state such as `unclaimed`, `active`, and `blocked`. Define a staged transfer policy for an unclaimed target and make the group’s temporary ability to create or manage requests observable.
- Needs user decision: Yes — decide whether the former representative keeps limited authority until the new leader claims, authority is suspended immediately, or an administrator appoints an interim representative.

## GRC-05 — “Direct” school-roster import contradicts the merged-cell rule

- Severity: High
- Requirement: The accepted input contract must either handle common school-sheet grouping safely or clearly require a normalized export before upload.
- Evidence: The brief says an administrator may import an official school roster directly and that one-member-per-row matches common university sheets, but it rejects blank `group_code` cells produced when merged spreadsheet cells are exported to CSV.
- Risk: Real school exports will fail despite the direct-import claim, encouraging administrators to hand-edit authoritative data or use uncontrolled fill-down transformations that can attach members to the wrong group.
- Confidence: High
- Suggested correction: Either remove the direct-import claim and require conversion to the downloadable canonical template, or provide a staged school-sheet adapter with explicit column mapping, previewed fill-down, hard group boundaries, and rejection of ambiguous leading/inter-group blanks. Never silently fill blank keys in the canonical CSV parser.
- Needs user decision: Yes — choose canonical-template-only import or a separately governed school-sheet adapter.

## GRC-06 — External key and member uniqueness scopes are incompatible with multi-course rosters

- Severity: High
- Requirement: Group and member conflict keys must be scoped to the institutional context in which uniqueness is guaranteed.
- Evidence: The schema includes `subject_code` and `cohort_or_class`, but `group_code` cannot be reused and member email/student ID require unspecified uniqueness rules. School rosters commonly repeat group labels across subjects or terms, and one student may appear in more than one course roster.
- Risk: Legitimate rows can be rejected as duplicates, or identically labeled groups from different subjects can be merged into one authorization boundary.
- Confidence: High
- Suggested correction: Introduce an immutable roster/course-offering identity and define the external group key as a scoped composite or institution-issued globally unique value. Scope member uniqueness to the intended domain—typically within a group or offering—while detecting contradictory identities without assuming a person can occur only once globally.
- Needs user decision: Yes — decide whether one application group is course-offering-specific or a longer-lived project that spans subjects and terms.

## GRC-07 — Repeated group-level fields have no consistency rule

- Severity: High
- Requirement: All rows grouped into one roster must resolve to one unambiguous set of group metadata.
- Evidence: `group_name`, `project_name`, `subject_code`, `supervisor`, and `cohort_or_class` appear on every member row, but only `group_code` is explicitly required to repeat. The brief does not define behavior when those values are blank or disagree within a group.
- Risk: Row order or parser behavior can silently choose one member's value, producing an incorrect project, supervisor, or course association and misleading the approval preview.
- Confidence: High
- Suggested correction: Classify fields as group-level or member-level. Require normalized group-level values to be identical across all rows for a group in the canonical format, show any disagreement as a group-blocking conflict, and use explicit fill-down only in the separate adapter described in GRC-05.
- Needs user decision: No — ambiguous group metadata must not be applied.

## GRC-08 — Non-login roster emails do not satisfy the stated attendee-verification rule

- Severity: High
- Requirement: The system must define what evidence permits a non-account member email to receive a Calendar invitation.
- Evidence: Authentication says the organizer invites “verified attendee email addresses,” while roster members need no accounts and external addresses may be accepted merely because they appear in an approved source. No mailbox-verification or invitation-consent step exists for those members.
- Risk: Calendar and meeting details can be sent to a mistyped, stale, reused, or third-party external address, while the implementation cannot satisfy the claimed verified-email invariant.
- Confidence: High
- Suggested correction: Distinguish account-verified, institution-roster-approved, and leader-entered attendee addresses. For non-account external members, require an explicit verification/opt-in flow before invitation, or narrow the MVP to inviting only the verified representative. Display the trust state during attendee selection.
- Needs user decision: Yes — decide whether an approved roster is sufficient evidence for external invitations or mailbox verification is mandatory.

## GRC-09 — Member-attendee selection and later roster changes have no meeting snapshot rule

- Severity: High
- Requirement: A meeting must persist its selected attendee set and define how roster deactivation or email correction affects pending and confirmed invitations.
- Evidence: Active roster rows derive member count and may be selected as attendees, but request information has no attendee selection/count. The brief does not say whether Calendar attendees and room capacity use all active members or a meeting-specific subset, nor what happens if a selected member is deactivated or corrected after provisioning.
- Risk: Room capacity can be calculated from the wrong population; a roster edit can silently change confirmed attendees; or removed members can retain Calendar invitations while replacements are never notified.
- Confidence: High
- Suggested correction: Create a meeting-specific attendee selection from eligible active roster members, snapshot member identity and delivery address at confirmation, and use that selection for room capacity. Require an explicit, audited reconciliation operation for later roster changes rather than silently mutating a confirmed meeting.
- Needs user decision: Yes — define who may select attendees and whether post-confirmation roster changes automatically remove, replace, or preserve existing invitees.
