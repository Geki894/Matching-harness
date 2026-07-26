# Epic/Story Master — Coverage, Scope, and Domain Review

- Artifact: `_bmad-output/epics/index.md`
- Artifact SHA-256: `e967ea348a9ec55c196d82a7ad15b0ea4e24ada8de7ae8b57bf14e54ee8a0057`
- Packet: `.geki/review/spec/index.md-coverage-scope-domain.json`
- Packet hash: `8190fee9eedf7b616fd333fa7728b62a6a84b0d984cee909f986e8fb222d10b3`
- Lens: capability coverage, full-scope preservation, deadline/authority ownership, and Epic/Story dependency integrity.

## CSD-01 — “Full planned scope” has no requirement-to-Story coverage ledger

- Severity: High
- Confidence: High
- Requirement: Every source capability, deadline, authority rule, and NFR must have exactly one accountable Story or an explicit cross-cutting owner.
- Evidence: The artifact links the source documents and asserts 35 Stories preserve full planned scope (lines 5–9 and 512–514). Stories contain prose acceptance outlines but no PRD FR/NFR IDs, capability ledger, deadline/authority matrix, or explicit `covered/deferred/out-of-scope` status.
- Risk: A missing capability can remain invisible while all 35 Stories are marked complete. “Core first” can become an undeclared scope cut because readiness has no machine- or reviewer-checkable way to distinguish deferred planned scope from dropped scope.
- Recommendation: Add a coverage table mapping every source requirement/gate to Epic, Story, acceptance bullet, dependency, and scope class (`core-live`, `full-course`, `institutional-blocked`, `out-of-scope`). Fail readiness for any unmapped full-course requirement.
- Needs user decision: No; traceability proves rather than changes scope.

## CSD-02 — Ordinary OTP has a circular delivery/gate dependency

- Severity: High
- Confidence: High
- Requirement: A Story must not require a gate that can only be implemented by a later Story depending on it.
- Evidence: S01.3 implements ordinary OTP via the server/Auth Hook reservation and requires a `GATE-MAIL-01 subset` (lines 76–85). S03.2 is the Story that implements the unified Auth email hook and establishes `GATE-MAIL-01`, but it depends on S01.3 (lines 217–226). Milestones also claim real login after E01 but real OTP/lifecycle email after E03 (lines 32–34).
- Risk: S01.3 cannot pass its gate until S03.2 exists, while S03.2 cannot become ready until S01.3 completes. Teams may break the cycle with an unapproved local bypass or silently call seeded/pre-authenticated accounts “real OTP.”
- Recommendation: Extract the minimum authenticated mail admission/Auth Hook slice into an earlier Story that S01.3 and S03.2 both depend on, or reverse the dependency with an explicit fake-only S01.3 acceptance followed by a mandatory real-mail closure Story. Keep milestone copy consistent with the chosen staging.
- Needs user decision: Yes; choose whether E01 proves real provider OTP or only provider-independent auth UX/contract.

## CSD-03 — Privileged identity administration is not owned by any Story

- Severity: High
- Confidence: High
- Requirement: Full course scope must assign Story ownership for the complete Admin/Owner identity lifecycle, not only first bootstrap and recovery.
- Evidence: E01 obligations mention Admin/Owner authentication (lines 44–50). S01.4 covers one-time bootstrap, password/TOTP, recovery codes, session limits, step-up, and last-Owner denial (lines 87–96), but no Story acceptance names Admin invitation/activation expiry, Admin revoke, Owner grant/transfer, replacement of the sole Owner, or authority/session consequences of those changes. No later Story mentions these actions.
- Risk: The plan can deliver an immutable bootstrap Admin account while still claiming privileged administration is complete. Owner/Admin lifecycle authority and last-Owner recovery cannot be demonstrated end-to-end.
- Recommendation: Expand S01.4 or add a dedicated privileged-identity Story covering invite/activate/revoke, Owner grant/transfer, exact-change step-up, last-Owner serialization, session/epoch revocation, and expired/replayed capability tests.
- Needs user decision: No; this is missing ownership inside the declared full scope.

## CSD-04 — Enforcement Stories can become ready without group and historical-authority implementations

- Severity: High
- Confidence: High
- Requirement: Sanction cascade and sanctioned historical closure must depend on the Stories that own group lifecycle, transfer/dissolution, and historical feedback authority.
- Evidence: S06.2 promises canonical group/profile sanction, future-work cleanup, and started-meeting historical closure, but depends only on S06.1 and S03.5 (lines 406–415). S06.1 depends on S05.1 and S04.4 (lines 395–404), not S04.2/S04.3 or S05.4, which own group lifecycle, leader transfer/dissolution, and authority-sensitive historical closure (lines 291–311 and 376–385). The high-level delivery map says E04/E05 precede E06, but readiness rules operate on Story dependencies (lines 13–28 and 502–510).
- Risk: S06.2 can be marked ready against seeded/simple subjects before the real group authority and dissolution models exist. Later integration may expose sanctions that cancel the wrong work or lose/overgrant historical feedback authority.
- Recommendation: Add direct dependencies from S06.2 to S04.2, S04.3, and S05.4, or introduce an approved enforcement-subject contract Story that those Stories satisfy before sanction cascade is ready.
- Needs user decision: No; this repairs dependency ownership without changing scope.

## CSD-05 — Late cancellation is created in E02 but never receives a complete Admin decision lifecycle

- Severity: High
- Confidence: High
- Requirement: A late-cancellation request must have an owner for submit, pending, Admin approve/deny, exact-start expiry, race, cleanup, and participant notification.
- Evidence: S02.6 acceptance only names `late-cancel request` alongside the 12-hour and final-six-hour rules (lines 179–188). No Story explicitly owns Admin approval/denial, start-boundary expiration, competing-side request resolution, pending-meeting presentation, or the associated cleanup/urgent notification. S06.4 mentions unified queues generically but does not list late cancellation (lines 428–437).
- Risk: The core meeting slice can expose a request that nobody can process, or implementations can treat submission as immediate cancellation. A pending request can incorrectly retroactively cancel a meeting after start.
- Recommendation: Keep the full late-cancellation state machine in S02.6 or add a directly dependent Story before the meeting slice is considered complete. Add exact-start race, approval/denial/expiry, resource cleanup, and deduplicated notice acceptance cases.
- Needs user decision: Yes; decide whether Admin late-cancellation processing is part of E02’s core room slice or a separately sequenced full-scope Story.

## CSD-06 — Waitlist, cooldown, and opt-out deadlines are not preserved

- Severity: High
- Confidence: High
- Requirement: All matching eligibility deadlines and their attribution must appear as explicit acceptance values.
- Evidence: S02.4 mentions cooldown filters and generic untried/waitlist behavior (lines 157–166); S02.5 mentions timeout/cooldown attribution (lines 168–177). Neither Story specifies a waitlist deadline, same-pair cooldown duration, candidate opt-out capability/duration, or expiry/re-evaluation transition. The only explicit matching deadlines are invitation/counter/proposal review.
- Risk: Implementations can choose incompatible durations, omit opt-out entirely, or keep a request/candidate blocked indefinitely while still satisfying the Story wording.
- Recommendation: Add the exact waitlist, same-pair cooldown, and opt-out durations; authoritative anchors; expiry workers/lazy transitions; visibility; and re-evaluation/next action to S02.4/S02.5 acceptance and boundary tests.
- Needs user decision: Yes; the master artifact does not establish those values.

## CSD-07 — Professional revoke has no historical feedback-authority owner

- Severity: High
- Confidence: High
- Requirement: Revoking a professional profile after a meeting starts must either preserve a narrow object-scoped closure capability or explicitly deny it.
- Evidence: S04.4 owns professional revoke (lines 313–322). S05.1 grants feedback to the accepted professional (lines 343–352), while S05.4 covers authority changes only through leader transfer/dissolution (lines 376–385). S06.2 preserves started-meeting closure for sanction (lines 406–415), but no Story acceptance addresses ordinary professional-role revoke.
- Risk: A revoked professional can lose the ability to close an already-started meeting or retain broader profile authority than intended. Implementations may handle revoke and sanction inconsistently.
- Recommendation: Add revoke-specific historical feedback/amend/outcome visibility, cutoff, login/session behavior, and revoke-versus-submit race to S04.4 plus S05.4, with one Story owning the integration test.
- Needs user decision: Yes; choose whether ordinary revoke preserves narrow started-meeting closure.

## CSD-08 — Professional bulk preapproval bypasses the import dependency chain

- Severity: Medium
- Confidence: High
- Requirement: A Story using bulk import must depend on the bounded parser/preview and atomic component commit contracts rather than create a second import path.
- Evidence: S04.4 includes `bulk preapproval import + mailbox claim` but depends only on S01.3 and S02.1 (lines 313–322). The canonical import parser/preview and atomic component ledger are S04.1/S04.2 (lines 280–300).
- Risk: Professional bulk preapproval can be implemented with separate parsing, limits, error semantics, and idempotency, bypassing the hardened import path and duplicating scope.
- Recommendation: Make S04.4 depend on S04.1/S04.2 for bulk preapproval, or remove bulk import from S04.4 and assign a separate adapter Story over the canonical import command.
- Needs user decision: No; reuse the single declared import boundary.

## Consolidated decisions

1. Does E01 prove real provider-backed OTP, or only provider-independent authentication UX/contract before E03? Recommendation: move the minimum real Auth mail hook/gate slice before S01.3 so the E01 milestone remains truthful.
2. Should complete Admin late-cancellation processing live in E02 or in a new directly dependent Story? Recommendation: keep it in E02 because the room-confirmed meeting slice already exposes the action.
3. What exact waitlist, same-pair cooldown, and candidate opt-out durations govern matching? Recommendation: record all three in S02 acceptance rather than leave values to implementation.
4. Does ordinary professional revoke preserve narrow historical closure for already-started meetings? Recommendation: preserve only object-scoped feedback/amend/outcome visibility through the normal cutoff.

## Residual risk

This review is limited to the verified Epic/Story master packet. Individual Story contracts may expose additional acceptance, dependency, API/data, or parallel-safety issues and require their own readiness review.
