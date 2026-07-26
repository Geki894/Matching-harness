# Focused Review — Representative and CSV Authorization

- Packet: `.geki/review/spec/product-brief.md-representative-csv-authorization.json`
- Verification: passed
- Scope: group authority, representative transfer, identity conflicts, CSV provisioning, atomicity, attendees, and proposal/meeting continuity

## RCA-01 — The import does not define snapshot versus delta semantics

- Severity: High
- Requirement: Every import must state whether it is a complete roster replacement or an explicit set of row-level changes.
- Evidence: The preview includes proposed creates, updates, and deactivations, and the template contains `status`, but the brief does not say whether an omitted group is deactivated, whether only explicit inactive rows deactivate, or whether mixed create/update/deactivate files are valid.
- Risk: Uploading an incomplete class list can unintentionally revoke many representatives, while treating every file as a delta can leave withdrawn or dissolved groups active.
- Confidence: High
- Suggested correction: Declare an import mode in the file/change set. For the MVP, prefer explicit delta operations and never infer deactivation from row omission. If full-snapshot replacement is supported, label it separately, show omitted active groups as destructive changes, and require a second explicit confirmation.
- Needs user decision: Yes — choose delta-only, snapshot-only, or two deliberately separate workflows.

## RCA-02 — A validated preview can become stale before confirmation

- Severity: High
- Requirement: Confirmation must apply exactly the reviewed change set against the assignment revision it was validated against.
- Evidence: Validation and preview occur before a later confirmation step, but the brief defines no change-set identifier, source-file hash, base roster revision, expiry, revalidation, or behavior when another administrator changes assignments in between.
- Risk: Concurrent imports or a manual transfer can make the preview false, causing lost updates, duplicate representatives, or authority to be restored after revocation.
- Confidence: High
- Suggested correction: Persist an immutable server-side change set containing the normalized file hash, schema version, proposed operations, and base assignment revision. On confirmation, use compare-and-swap or revalidate under the same transaction; reject stale change sets and require a fresh preview. Give confirmation an idempotency key so retries cannot apply twice.
- Needs user decision: No — this is required to make the stated preview-and-confirm workflow trustworthy.

## RCA-03 — “Atomic or partial failure” leaves the authority boundary undefined

- Severity: High
- Requirement: The import must have one explicit commit model and a defined boundary between authoritative state and asynchronous side effects.
- Evidence: Step 6 says the import “applies atomically or produces a deterministic partial-failure policy defined in the PRD,” which leaves mutually exclusive consistency models open.
- Risk: A failed batch can leave some groups transferred and others unchanged while the administrator assumes rollback. Notification or audit failure can also be confused with assignment-commit failure.
- Confidence: High
- Suggested correction: Choose all-or-nothing transactionality for the normalized assignment change set in the MVP. Commit the audit event in the same transaction and dispatch notifications through a durable outbox. If row-level partial success is required, define each row as an independent transaction, prohibit dependencies across rows, and make the committed subset unmistakable in the result.
- Needs user decision: Yes — choose batch atomicity or explicitly accepted row-level partial success.

## RCA-04 — Imported identity attributes do not resolve to one immutable person/account

- Severity: High
- Requirement: A representative assignment must bind unambiguously to one internal account while preserving the no-silent-merge identity rule.
- Evidence: Representative authority activates when a verified email matches an imported assignment. The CSV also carries a unique student ID, while Google identity is keyed by `(issuer, subject)` and email/Google accounts must not be silently merged. The brief does not say how email, student ID, existing account ID, and provider subject are reconciled.
- Risk: One person can receive duplicate accounts or assignments, an address-reuse case can inherit a former student's group, and conflicting student-ID/email rows can either grant authority to the wrong account or make recovery impossible.
- Confidence: High
- Suggested correction: Import an unclaimed assignment, resolve conflicts in an administrator queue, and bind it once to an immutable internal account ID after the required identity evidence is satisfied. Define active-assignment uniqueness separately from historical identity records; never auto-merge provider identities. Require explicit recovery for email reuse or contradictory email/student-ID mappings.
- Needs user decision: Yes — decide what trusted source proves the student-ID-to-account relationship and which collision-recovery path the MVP supports.

## RCA-05 — `group_code` is used as a unique field without a durable group-identity rule

- Severity: High
- Requirement: Group-owned requests, proposals, invitations, and meetings must reference an immutable group identity that survives roster corrections and representative changes.
- Evidence: `group_code` requires uniqueness and imports can propose creates and updates, but the brief does not say whether the code is immutable, reusable after dissolution, or correctable without creating a new group. `group_name` and `project_name` are also mutable import fields.
- Risk: Correcting or reusing a code can split one group's history, attach a new cohort to old proposals and meetings, or turn a rename into an unintended create/deactivate pair.
- Confidence: High
- Suggested correction: Create an immutable internal `group_id`; treat `group_code` as a governed external key with explicit alias/correction rules. Keep historical group metadata snapshots on workflow objects where needed. Prohibit merge, split, and code reuse in the MVP unless separate audited workflows are defined.
- Needs user decision: Yes — decide whether group-code correction or reuse is supported, and under what lifecycle constraints.

## RCA-06 — A CSV email update can bypass the representative-transfer contract

- Severity: High
- Requirement: Any change of the representative must execute the same explicit, audited transfer operation regardless of entry point.
- Evidence: Representative replacement is described as an explicit audited transfer, while the import permits updates and includes mutable `representative_email`; it does not state that changing this field is classified and confirmed as a transfer.
- Risk: An ordinary CSV update can silently switch future authority, bypass target-account verification and conflict checks, or fail to revoke the former representative atomically.
- Confidence: High
- Suggested correction: Detect any representative identity change as a transfer operation, display it separately in preview, require the target account to be verified and conflict-free, capture a reason, and atomically revoke the old grant while activating the new grant. Historical actor attribution must remain unchanged.
- Needs user decision: No — this follows directly from the stated explicit-transfer invariant.

## RCA-07 — Transfer and dissolution continuity rules are required but not defined

- Severity: High
- Requirement: Team-owned work must survive representative changes with deterministic access, notification, and attendance behavior per lifecycle state.
- Evidence: The brief says suspension, withdrawal, transfer, duplicate assignment, and dissolution must have deterministic effects, but supplies no rules. Proposals are relationship-authorized, only the representative has an account, and confirmed online meetings invite explicit email addresses.
- Risk: Drafts and pending invitations can become orphaned; a new representative may lack access to the team's proposal or meeting; the former representative may retain proposal links, notes access, notifications, or a Calendar invitation after losing application authority.
- Confidence: High
- Suggested correction: Make the group—not the representative—the owner of matching requests, proposals, invitations, and meetings, while retaining immutable actor IDs in audit history. Add a state-by-state policy for transfer, suspension, and dissolution covering old/new access, drafts, pending decisions, proposal links, notifications, confirmed meetings, and external attendee reconciliation.
- Needs user decision: Yes — decide whether confirmed meetings keep the original individual attendee, replace that attendee with the new representative, require both, or enter administrator review.

## RCA-08 — `team_size` does not establish room capacity or meeting attendees

- Severity: High
- Requirement: The product must distinguish roster size from the people expected to attend a particular meeting.
- Evidence: CSV provisioning adds `team_size`, other members have no application accounts, request information has no attendee count or attendee emails, room capacity is a matching requirement, and Calendar events add student/startup participants as explicit attendees.
- Risk: The room allocator cannot know required capacity, and the Calendar provisioner cannot invite members whose identities or emails were never collected. Treating all group members as attendees may over-allocate rooms and disclose meeting details unnecessarily.
- Confidence: High
- Suggested correction: Define `team_size` as administrative metadata unless explicitly chosen otherwise. Collect a meeting-specific attendee count for capacity and define whether the MVP invites only the representative or also accepts verified guest email addresses with consent and limits.
- Needs user decision: Yes — choose the MVP attendee model and whether the representative is included in `team_size`.

## RCA-09 — CSV provisioning lacks a dedicated high-impact administrator permission

- Severity: High
- Requirement: Bulk creation, transfer, suspension, and deactivation of representative authority must be restricted beyond generic administrator status.
- Evidence: Authorization is generally described as scoped, but the CSV workflow does not name the required capability, prohibit an administrator from assigning a group to their own or a related account, or define additional confirmation for a mass authority change. The open administrator-scope question addresses mentor/investor approval, not group-representative provisioning.
- Risk: A compromised or over-privileged administrator can redirect many groups, gain access through an assigned account, or revoke the course roster in one confirmed import.
- Confidence: High
- Suggested correction: Define a dedicated representative-provisioning capability, require recent reauthentication for confirmation, prohibit self-assignment and unresolved admin/representative identity conflicts, and trigger stronger review for high-volume transfer/deactivation batches. Record both the uploader and confirmer if dual control is adopted.
- Needs user decision: Yes — decide whether sensitive or mass imports require a second administrator in the course MVP.
