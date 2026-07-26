# Product Brief Review Integration

- Artifact: `_bmad-output/product-brief.md`
- Integrated on: 2026-07-24
- Integrator: primary Geki specification agent
- Reviewer inputs:
  - `product-brief-product-domain.md`
  - `product-brief-feasibility-security.md`

## Accepted and Applied

- PD-01: split `MatchingRequest`, `CandidateInvitation`, and `Meeting`.
- PD-04 / FS-05: add explicit provisioning semantics; `confirmed` requires a provisioned resource.
- PD-05: distinguish workflow closure from a successfully delivered meeting.
- PD-07: require actor/guard/side-effect transition contracts in the PRD.
- PD-10: separate hard eligibility from ranking and explanations.
- PD-11: replace the tautological compatibility metric with outcome/relevance measures.
- FS-01: make the prototype account disposable-only and require an institution-controlled organizer for production handoff.
- FS-04: require atomic reservation of every exclusive resource.
- FS-06: make the product database authoritative and require Calendar reconciliation.
- FS-07 / FS-08: add proposal quarantine, validation, private storage, time-limited access, retention, and audit requirements.
- FS-10: retain auditability as a required cross-cutting capability.
- FS-11 / PD-08: require immutable slot-version references; exact invalidation behavior remains a user decision.
- ARS-01: require backend OIDC validation and immutable provider identity keys.
- ARS-04: require abuse-resistant OTP/magic-link controls.
- ARS-05: define explicit privileged-role states and current-state authorization checks.
- ARS-06: prohibit public administrator self-registration and require a stronger administrative authentication boundary.
- ARS-07: require deny-by-default, relationship-aware resource authorization.
- ARS-08: require session invalidation after material identity or role changes.

## Needs User Decision

- PD-02: negotiation and authority for online versus in-person mode.
- PD-03: attendee roster/count and room-capacity change policy.
- PD-06: sequential versus parallel invitations, hold timing, and conflict behavior.
- PD-08: effect of future slot-template changes on pending work.
- PD-09: minimal team membership and representative authority.
- PD-12: exact course-version thin slice.
- FS-02: Workspace authorization model and university administrator support.
- FS-03: organizer-absent meeting behavior and host/co-host role.
- FS-06: whether Calendar may be used to reschedule/cancel outside the product.
- FS-07: `.doc` support and available malware-scanning capability.
- FS-08: proposal audience, preview/download, and retention.
- FS-09: Meet admission, guest, recording, transcription, artifact, and retention policy.
- FS-10: audit retention and incident-investigator role.
- FS-11: canonical time-zone policy and pending-slot invalidation.
- ARS-02: whether multiple login methods may be linked to one account in the MVP.
- ARS-03: qualifying FPT populations and departure/alumni/address-reuse policy.
- ARS-05: approver eligibility, evidence, duration, self-approval, and disposition after revocation.
- ARS-06: trusted administrator source, initial administrators, MFA, and break-glass ownership.
- ARS-07: team delegation and administrator sub-role boundaries.

## Deferred

- Exact matching score and tie-breaking: defer to PRD after domain taxonomy decisions.
- Google API scopes, token custody, idempotency and reconciliation mechanisms: defer to Architecture after the Workspace capability gate.
- Monitoring thresholds and recovery runbooks: defer to Architecture/NFRs.

## Rejected

- None. No reviewer suggestion was rejected as speculative; unresolved product-intent changes remain pending user decisions.
