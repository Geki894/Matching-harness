# Independent Spec Review: Product Delivery Scope

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `3e98686642e4385ddcab0bb20c738acc9dee0368dcff53aa3e197cfa77bfe333`
- Packet: `.geki/review/spec/product-brief.md-product-delivery-scope.json`
- Lens: `product-delivery-scope`
- Packet verification at intake: passed on 2026-07-26
- Review scope: product/scope contradictions among the individual two-day target, one-week allowance, zero budget, Supabase/free tiers, synthetic data, visual quality, committed live thin slice, and broader specified scope

## Finding 1: The committed live path cannot naturally reach feedback under the production time rules

- Severity: High
- Requirement: Define a demo-safe way to demonstrate the end-to-end lifecycle without weakening production scheduling rules.
- Evidence: Lines 709–720 require the live web path to progress from import and request creation through mutually accepted scheduling and post-meeting feedback. Line 357 requires group-offered slots to start at least 48 hours after invitation dispatch, and line 573 allows feedback only after the scheduled end time. The internal target is a working demonstration within two days at line 24.
- Risk: A record created during the build or live presentation cannot naturally reach `awaiting-feedback` inside the target window. Implementers may add an unsafe “mark completed” shortcut, change server timestamps manually, or omit the final acceptance step while still claiming the thin slice passed.
- Confidence: High
- Recommendation: Keep production time invariants unchanged and define an isolated demo mechanism: either a non-production controllable clock with explicit environment guards, or separate pre-seeded lifecycle checkpoints that demonstrate scheduling and feedback through the same UI and authorization rules. Reword acceptance so it does not require one newly created record to traverse 48-plus hours during the live session.
- Needs user decision: Yes — choose controlled demo time or approved seeded checkpoints.

## Finding 2: Synthetic actor profiles cannot complete OTP activation without a real demo-identity plan

- Severity: High
- Requirement: Distinguish synthetic business/profile data from the real, controlled mailboxes required for authentication and delivery.
- Evidence: Line 30 permits synthetic mentor, investor, group, room, and activity data. Thin-slice steps 1–2 at lines 711–712 require synthetic professional profiles and applicable activation/login. Lines 66–75 require verified primary emails and fresh email OTPs, and lines 659–667 require transactional email to account and roster recipients. The brief names only one available university account, for the Google organizer, at line 28.
- Risk: Fully synthetic addresses cannot receive OTPs, while using uncontrolled or invented addresses can leak invitations and access-bearing logistics. The demo also needs distinct leader, supply-side, and administrator sessions, but no controlled mailbox inventory or demo delivery adapter is committed.
- Confidence: High
- Recommendation: Define a demo identity matrix with controlled deliverable inboxes for every interactive role, while labelling only names, organizations, projects, expertise, rooms, and activity content as synthetic. Alternatively, explicitly approve a non-production email-capture adapter that preserves OTP and notification flows without sending externally.
- Needs user decision: Yes — choose controlled real inboxes or a guarded demo email-capture service.

## Finding 3: Proposal upload is committed live while its mandatory protection stack has no zero-cost delivery path

- Severity: High
- Requirement: Confirm a zero-cost, demo-operable implementation for every security gate that the live proposal upload must pass.
- Evidence: The thin slice requires proposal upload at line 713. Lines 673–682 require signature/MIME validation, quarantine, malware scanning with four user-visible states, private encrypted storage, short-lived authorized access, audit, revocation, and retention behavior. Lines 26–27 require Supabase/free-tier infrastructure and prohibit any paid fallback, while architecture and hosting choices remain deferred.
- Risk: The live path can block on malware-scanning compute, object-storage, or signed-access capabilities that have not been shown to fit the chosen free services. A rushed implementation may bypass quarantine/scanning or expose the file publicly to keep the demo moving.
- Confidence: High
- Recommendation: Make proposal protection an explicit pre-implementation architecture gate with a verified free-tier scanner/storage path and demo-scale quota. If that gate cannot pass, remove new-file upload from the live thin slice and use a pre-seeded, already-scanned proposal while keeping upload protection as specified/deferred behavior.
- Needs user decision: Yes — commit the verified free protection stack or defer live upload.

## Finding 4: “Demo-valid” provisioning does not define which external capability must actually work

- Severity: High
- Requirement: State the exact provisioning proof required for course acceptance and its zero-cost fallback.
- Evidence: Line 716 accepts either a “demo-valid Calendar/Meet resource or a room allocation.” Line 28 provides one personal university organizer account only subject to tenant capability validation. Lines 27 and 720 require a zero-cost working demonstration, while line 820 keeps Google Calendar/Meet creation in Initial Scope and line 821 also permits room allocation.
- Risk: The same acceptance language can be satisfied by a real Meet event, a database-only room record, or a placeholder link. Tenant restrictions may be discovered after implementation, and the team cannot tell whether switching to the room path still proves the intended integration outcome.
- Confidence: High
- Recommendation: Select one mandatory live provisioning path. If Google is selected, define “demo-valid” as a real event/resource usable by controlled attendees and require tenant validation before implementation. If room allocation is selected, define its concrete room inventory, conflict check, and confirmation evidence; keep Google as an optional stretch path with a pre-approved room fallback.
- Needs user decision: Yes — choose the mandatory live provisioning path and what evidence makes it valid.

## Finding 5: The primary visual-quality criterion is not bounded to a finite demo surface

- Severity: Medium
- Requirement: Convert “visually polished” into a small, testable set of required routes, states, and responsive breakpoints.
- Evidence: Line 19 makes a functional, visually polished product the primary assessment surface. Line 31 asks the frontend to showcase workflow, responsive states, dashboards, and role-specific experiences. The live slice spans administrator, leader, mentor/investor, upload, matching, negotiation, provisioning, feedback, and lifecycle history at lines 709–718, while line 828 also lets the broader scope guide seeded screens and information architecture.
- Risk: A solo two-day build can spend most of its time polishing nonessential dashboards or broad responsive variants, or deliver inconsistent quality because no one can determine which screens must meet the visual bar.
- Confidence: High
- Recommendation: Name the exact demo route sequence and required loading, empty, success, error, and permission states; choose explicit desktop and mobile viewport checks; and apply the polished acceptance bar only to that finite surface. Treat other seeded screens as coherent but non-blocking.
- Needs user decision: Yes — approve the finite set of showcase routes and viewport/state coverage.

## Finding 6: The broader Initial Scope still creates delivery obligations without a hard implementation cutoff

- Severity: High
- Requirement: Classify every major capability as live, implemented-but-seeded/tested, or specification-only/deferred for the two-day target and one-week allowance.
- Evidence: Line 828 gives the thin slice priority but says the broader Initial Scope remains the target product model and guides UI/information architecture, seeded demo states, and test coverage. That scope includes full cancellation, notes, reporting, enforcement, bans, appeals, administrative configuration, auditability, and privileged authentication at lines 810–826. Line 720 likewise permits complex branches to appear through selected implemented screens, seeded states, and automated tests, without identifying which are required. Lines 23–24 assign this to one individual with a two-day target and one-week maximum.
- Risk: “Priority” does not say what may be absent. Readiness and implementation can interpret every specified branch as requiring UI or tests, turning the broader product model into an implicit delivery commitment and crowding out the live path and visual quality.
- Confidence: High
- Recommendation: Add a delivery matrix with three binding tiers: `live-demo-required`, `implemented-seeded/test-required`, and `specification-only/deferred`. Put only named, demonstrably necessary branches in the second tier; assign all remaining recovery/enforcement detail to the third tier for the course build. Define days 3–7 as contingency and approved stretch work only after the live tier passes.
- Needs user decision: Yes — approve the tier assignment and whether the remaining week is contingency or committed expansion.

## Review Summary

- Findings: 6
- High severity: 5
- Medium severity: 1
- Needs user decision: 6
- Residual risk: This lens did not estimate engineering hours, verify current provider pricing/quotas, select architecture, or assess security implementation correctness. Those remain downstream validation tasks even after scope decisions are made.
