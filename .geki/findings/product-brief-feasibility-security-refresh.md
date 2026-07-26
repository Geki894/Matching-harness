# Independent Spec Review: Feasibility / Security Refresh

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `7e622c368fe301d5ee6361f4cdce0d2ddcfbff5ef161ea1263a6382879401937`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `2cce7dc2d9def2a2412bc5c59bfc14fb5d6a89f697a2b4da618746978005463d`
- Scope: central Google organizer evidence, zero-cost feasibility, mode-change resource swaps, seeded demonstration states, and controlled-upload boundaries
- Result: 6 concrete findings (5 high, 1 medium)

## F-01 — The required central-organizer API path has only manual UI evidence

- Severity: High
- Requirement: Before the central organizer is treated as feasible, the exact prototype account and tenant must prove the application's OAuth/API create, update, cancel, and cleanup path with disposable data.
- Evidence: Line 28 records only that the school account manually created a Calendar event with Meet in the Google Calendar UI and explicitly leaves application OAuth/API authorization, quota, host behavior, and unattended/concurrent operation as Architecture gates. Lines 476 and 482 repeat that UI capability is not API capability. Nevertheless, the committed demo checkpoint requires the platform to provision a Calendar/Meet resource (line 715), and central-organizer Calendar/Meet creation remains Initial Scope (line 819).
- Risk: The primary end-to-end demo path may fail after substantial implementation because the tenant denies conference creation through the API, refresh-token use, attendee behavior, or concurrent organizer-absent meetings. A UI-created event does not exercise the application's credentials, scopes, quotas, or cleanup logic.
- Recommendation: Make a time-boxed architecture spike a blocking gate before Calendar workflow implementation: authorize the exact organizer through the intended application, create/read/update/cancel/delete a disposable event with Meet and attendees, exercise token refresh and cleanup, and test the required concurrent/organizer-absent case. Record the scopes, tenant actions, quotas, external IDs, and failure evidence. If it fails, resolve the documented per-mentor/per-investor authorization fallback or remove live API provisioning from the checkpoint before downstream stories are approved.
- User decision required: Yes — only if the central-account spike fails; then choose the fallback authorization model or reduce the live checkpoint.
- Confidence: High

## F-02 — The zero-cost constraint has no executable provider and quota budget

- Severity: High
- Requirement: The demonstration needs a provider bill of materials showing that its bounded workload fits every selected free tier with no paid fallback.
- Evidence: Lines 26–30 require Supabase free tier, zero total service cost, free hosting, free transactional email, storage, and Google integration, while the remaining stack and email provider are deferred. Authentication depends on delivered email OTP, and line 165 states that in-application notification cannot recover a user who needs email to sign in. Google API quota also remains an Architecture gate (lines 28 and 486). The demo acceptance requires the whole flow to run on zero-cost services (line 719).
- Risk: A free-tier account, sending quota, storage/egress allowance, function limit, or Google quota can block authentication or provisioning during the live demonstration. Because paid fallback is forbidden, discovering one insufficient dependency late has no operational escape.
- Recommendation: Architecture must select each provider and record its account owner, free allowance, relevant hard/rate limits, required verification/setup, expected demo request/email/storage volumes, and a pre-demo quota check. Include bounded retries and a deterministic reset/cleanup plan. The live acceptance gate should fail before the demo if OTP delivery or organizer quota lacks the reserved headroom for the scripted accounts and retries.
- User decision required: Yes — if the selected free services cannot meet the bounded workload, reduce the live scenario or change providers while retaining zero cost.
- Confidence: High

## F-03 — Online-to-in-person mode change can remove the Calendar projection without defining its replacement

- Severity: Medium
- Requirement: A confirmed online-to-in-person swap must leave attendees with exactly one authoritative Calendar projection containing the new room logistics and no usable stale Meet access.
- Evidence: Line 470 says online-to-in-person reserves a room and then “cancels the superseded Calendar resource.” The product database remains authoritative but Calendar/Meet is its provisioned projection (line 649), and Google Calendar invitations and updates are used for confirmed/recovered meetings (line 663). The brief does not say whether the existing event is updated to remove the conference and add the room, or whether a replacement in-person event is created before the online event is cancelled.
- Risk: Cancelling the only event can send provider-generated cancellation notices and remove the appointment from attendee calendars even though the Meeting remains `confirmed`. Creating a later replacement can produce a gap, duplicate provider notifications, or leave the old Meet link usable.
- Recommendation: Define the provider operation explicitly. Prefer an idempotent update of the existing event that removes/suppresses the Meet conference and writes the room while preserving event identity when the API supports it. Otherwise create and verify the replacement in-person event first, atomically switch the authoritative external ID/generation, then cancel the old event and suppress stale-link display. Persist both provider outcomes and reconcile partial completion through ETag/revision-aware cleanup.
- User decision required: No — this is required to preserve the stated confirmed Calendar projection during the approved swap.
- Confidence: High

## F-04 — Seeded lifecycle states lack an environment and authorization boundary

- Severity: High
- Requirement: Demonstration seeding must be a deployment-controlled, non-user-reachable operation that preserves domain invariants and cannot contaminate real workflows, notifications, audits, or metrics.
- Evidence: Line 716 introduces a separately seeded `awaiting-feedback` checkpoint. Lines 719 and 827 allow seeded lifecycle and exceptional states, and lines 30 and 719 require synthetic data to be clearly labelled. The brief does not define who can seed, where the operation exists, whether it is disabled outside the course environment, how seeded records satisfy required relationships, or whether external outbox/provider effects and KPI calculations are suppressed.
- Risk: A web-accessible or reusable seed endpoint can bypass lifecycle authorization and create arbitrary confirmed/feedback-ready meetings. Invalid fixtures can make the polished UI demonstrate states that the domain cannot actually produce, while notifications, Calendar resources, audit timelines, or success metrics may treat synthetic records as genuine.
- Recommendation: Specify an idempotent deployment-only seed command or migration, disabled in production/untrusted environments and unavailable through application roles. Bind fixtures to a synthetic tenant/cohort and immutable demo flag, validate the same referential/domain invariants, prohibit real email/Calendar/storage outbox effects, visibly label seeded records, and exclude them from non-demo metrics and enforcement. Record fixture version/provenance and provide deterministic cleanup.
- User decision required: No — this is the security boundary needed for the already approved seeded demonstration.
- Confidence: High

## F-05 — “Controlled test uploads” is an assumption, not an enforced proposal-upload boundary

- Severity: High
- Requirement: The unscanned course upload endpoint must technically restrict both uploader identities and accepted files to the controlled demonstration set.
- Evidence: Lines 673–683 defer proposal quarantine/scanning because uploads are expected from developer-controlled accounts and test data, while requiring only signature/MIME, extension, size, private storage, and access controls. Known Risk line 846 says the course build must not accept uncontrolled public proposal files. No environment gate, immutable uploader allowlist, safe-fixture provenance, or upload kill switch enforces that premise. The product also supports account and role activation through the web, so “developer-controlled” cannot safely be inferred from successful authentication alone.
- Risk: A misconfigured deployment, compromised test account, or tester selecting an arbitrary local `.doc`, `.docx`, or `.pdf` can store and distribute an unscanned malicious document to candidates. MIME and signature validation identify format; they do not establish that active document content is safe.
- Recommendation: In the course build, gate proposal upload by environment plus an immutable allowlist of demo account IDs and restrict files to approved synthetic fixtures or a recorded safe-fixture manifest/hash set. Disable the endpoint by default outside that environment. Force download disposition rather than inline execution where applicable, use isolated storage, and audit rejected boundary attempts. Untrusted enablement must remain impossible until the quarantine/scanning state machine is configured and verified.
- User decision required: Yes — decide whether the demo permits arbitrary local files from allowlisted testers or only pre-approved fixture hashes; fixture-only is the safer course boundary.
- Confidence: High

## F-06 — Enforcement evidence uploads require scanning that the zero-cost implementation plan does not supply

- Severity: High
- Requirement: Every upload-capable Initial Scope path must either have an implementable quarantine/scanning service within the zero-cost architecture or be explicitly non-uploading in the course build.
- Evidence: Sensitive enforcement evidence uploads are required to be quarantined and malware-scanned (line 770), while policy reporting and enforcement remain Initial Scope (line 823). The service budget is zero (line 27), and proposal scanning is deliberately deferred for the controlled build (lines 673–683 and 846). No scanner, queue, storage isolation, timeout behavior, or course-scope exception is defined for enforcement evidence uploads.
- Risk: The implementation can silently reuse the unscanned proposal path and violate the stronger evidence boundary, or block completion of the stated Initial Scope because no zero-cost scanning pipeline has been selected. Evidence files are especially likely to be untrusted and must not inherit the controlled-fixture assumption.
- Recommendation: Resolve the scope before readiness. Either select and test a zero-cost scanning/quarantine pipeline with `pending`, `passed`, `failed`, and `timed-out` states and deny all preview/download before `passed`, or make course-build policy reports text/reference-only and defer binary evidence upload to the production handoff gate. Keep evidence storage and access capabilities separate from proposals in either case.
- User decision required: Yes — choose a zero-cost scanning implementation or explicitly defer binary enforcement evidence upload.
- Confidence: High

## Readiness implication

F-01 and F-02 are feasibility gates for the live zero-cost path. F-04 through F-06 define the minimum safe boundary for synthetic seeded states and unscanned uploads. F-03 is required to keep mode-change resource projection consistent with a confirmed meeting.
