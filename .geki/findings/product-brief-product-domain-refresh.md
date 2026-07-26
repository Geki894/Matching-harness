# Independent Spec Review: Product Domain Refresh

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `7e622c368fe301d5ee6361f4cdce0d2ddcfbff5ef161ea1263a6382879401937`
- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Lens: `product-domain`
- Packet verification at intake: passed on 2026-07-26
- Review scope: concrete product-domain contradictions and missing acceptance rules exposed by the latest delivery, meeting-mode, proposal-upload, and Google capability decisions

## Finding 1: The authoritative meeting-mode intersection has inconsistent inputs

- Severity: High
- Requirement: Define one canonical formula and source version for every mode that can be selected at final acceptance.
- Evidence: Line 349 gives each administrator-defined slot version its own online/in-person support. Line 461 defines the selectable set as the intersection of the group's request modes and modes the mentor/investor “currently supports for that accepted slot version.” Lines 858 and 938 instead describe only request-supported and slot-version-supported modes. No other passage defines where a mentor/investor's independent per-slot mode support is declared or versioned, even though line 466 says supported-mode snapshots and source versions are persisted.
- Risk: Implementations can use two inputs or three, producing different valid mode choices for the same slot. A meeting may be finalized in a mode the candidate did not actually declare, or an administrator slot setting may be mistaken for candidate consent.
- Confidence: High
- Recommendation: Specify the exact rule, for example `allowed_modes = request_supported_modes ∩ slot_version_supported_modes ∩ candidate_supported_modes_for_slot`, and define how the candidate source is created, updated, and snapshotted. If candidate support is expressed only by choosing the mode during acceptance, remove the undefined “currently supports” predicate and state that explicitly.
- Needs user decision: Yes — decide whether mentor/investor mode capability is an independent persisted input or is expressed only by the final selection.

## Finding 2: Known deployment-wide online incapability still routes through per-meeting failure

- Severity: High
- Requirement: Gate online mode availability on a versioned deployment capability state before users can finalize an online meeting.
- Evidence: Lines 28 and 476 state that only manual Calendar UI creation has been proven and that application OAuth/API capability remains unvalidated. Line 486 makes the Workspace capability contract an architecture-approval gate. Line 484 nevertheless says provisioning failure opens per-meeting recovery rather than globally disabling online mode, while the alternative per-mentor/per-investor authorization at line 476 is only an unapproved fallback candidate.
- Risk: If Architecture proves the central organizer model unsupported and no delegated fallback is approved, the product can continue offering online mode and systematically create `provisioning-failed` meetings. Per-meeting recovery then masks a known product capability failure and creates avoidable administrator workload.
- Confidence: High
- Recommendation: Add a deployment capability state such as `online_provisioning = unvalidated | central-enabled | delegated-enabled | unavailable`. Only expose/finalize online mode when one enabled contract passes. Distinguish a transient meeting-specific incident from a deployment-wide failed capability gate; the latter must remove online from future selectable intersections until an approved integration is enabled.
- Needs user decision: Yes — decide whether central organizer failure activates delegated user authorization, room-only operation, or blocks course acceptance.

## Finding 3: The unscanned-upload exception is stated as trust but not enforced as a product boundary

- Severity: High
- Requirement: Make the controlled course-upload exception fail closed so an uncontrolled account or deployment cannot submit files without quarantine and scanning.
- Evidence: Line 673 defers malware scanning and quarantine because every course upload is said to come from developer-controlled accounts and test data, and line 683 makes scanning mandatory before untrusted operation. Line 846 says the course build must not accept uncontrolled public proposal files. The brief does not define a deployment mode, account allowlist, tenant boundary, or upload authorization predicate that enforces this assumption. Line 385 also still says malware scanning is an “open security decision,” contradicting the later explicit course-build deferral.
- Risk: A publicly reachable demo or newly provisioned leader account can upload an unscanned `.doc`, `.docx`, or `.pdf` even though the exception was justified only for controlled fixtures. Implementers also cannot tell whether scanning is unresolved or deliberately deferred.
- Confidence: High
- Recommendation: Reconcile line 385 with the explicit decision and define an immutable deployment capability such as `controlled-demo-upload`. In that mode, upload is authorized only for named controlled accounts/tenant fixtures and the UI clearly labels the restriction. Any broader account population must fail closed until quarantine and scanning are enabled and verified.
- Needs user decision: No — this enforces the already approved controlled-demo boundary.

## Finding 4: Proposal retention is required by the baseline but remains undefined

- Severity: Medium
- Requirement: Define the minimum invitation/request-state rules for proposal access revocation and deletion.
- Evidence: Line 383 makes proposal access private, time-bounded, audited, and relationship-checked. Line 681 requires revocation and retention rules tied to invitation and meeting state. Lines 385, 683, 854, and 864 leave exact retention open, while downloaded copies are acknowledged as irreversible and a cumulative recipient-disclosure ledger must remain visible.
- Risk: The course build cannot consistently decide whether a rejected, expired, withdrawn, accepted, cancelled, or completed workflow still authorizes preview/download, when stored content is deleted, or which non-content disclosure/audit tombstone survives.
- Confidence: High
- Recommendation: Define a minimal lifecycle matrix now: access grant start, terminal revocation events, storage deletion deadline, and durable non-content audit/disclosure fields for each invitation/request outcome. Longer university retention policy may remain deferred, but the course behavior must have deterministic defaults.
- Needs user decision: Yes — choose the course retention duration and whether accepted-meeting participants retain proposal access after invitation acceptance.

## Finding 5: Seeded lifecycle checkpoints have no domain provenance or side-effect isolation

- Severity: High
- Requirement: Distinguish demo fixtures from genuine lifecycle records in authorization, metrics, audit, notifications, and external provisioning.
- Evidence: Line 716 adds a separately seeded `awaiting-feedback` meeting, and lines 719 and 827 permit explicitly seeded states for time-dependent and exceptional branches. Lines 721–735 define product metrics, lines 686–703 define audit behavior, and the normal meeting lifecycle triggers email, Calendar, room, enforcement, and notification side effects, but none of those rules identifies seeded-record provenance or exclusion behavior.
- Risk: Seeded meetings can inflate success/no-show/enforcement metrics, send real notifications, allocate rooms, invoke Google operations, or appear indistinguishable from genuine participant history. Conversely, bypassing normal rules without explicit provenance undermines the dashboard and audit demonstration.
- Confidence: High
- Recommendation: Give every fixture a durable `demo_fixture` provenance and isolated demo tenant/environment. Suppress external side effects by default, exclude fixtures from production metrics and enforcement history, visibly label them in UI, and record fixture creation separately from ordinary product audit events. Seed only through a controlled fixture command, never by arbitrary state mutation.
- Needs user decision: No — this is required to preserve the meaning of the approved seeded-demo strategy.

## Finding 6: The one-week full-scope target lacks acceptance rules because key domain decisions remain open

- Severity: High
- Requirement: Do not treat a capability as a one-week implementation commitment until its material domain decisions and external gates have an acceptance disposition.
- Evidence: Lines 719 and 827 make the complete Initial Scope an implementation target within the one-week course window. That scope includes proposal upload, Google Calendar/Meet, notes, enforcement, appeals, administration, and audit at lines 810–825. Yet the same artifact leaves minimum team/representative permissions open at line 861, proposal retention open at line 864, Google API capability unresolved at line 868, audit retention/investigator authority open at line 869, and time-zone behavior open at line 870.
- Risk: Epics and Stories can be generated for “committed” capabilities whose acceptance rules are not yet decidable. Implementers may invent conflicting behavior to meet the one-week claim, or readiness may fail after substantial work because an external Google gate or product decision changes the contract.
- Confidence: High
- Recommendation: Make the one-week target conditional: only capabilities with resolved domain rules and passed external gates enter committed implementation. Keep unresolved items planned but explicitly blocked/deferred, with named decision and validation gates. Rebaseline the one-week acceptance set after those gates rather than equating all Initial Scope with deliverable scope.
- Needs user decision: Yes — decide whether one-week success requires all Initial Scope or only the subset whose product and Architecture gates pass.

## Review Summary

- Findings: 6
- High severity: 5
- Medium severity: 1
- Needs user decision: 4
- Residual risk: This product-domain lens did not select an architecture, verify Google APIs, test file parsers, define security controls in detail, or estimate delivery effort. Those require downstream validation even after the domain rules are corrected.
