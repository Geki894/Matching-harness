# BRD Feasibility and Security Review

- Artifact: `_bmad-output/brd.md`
- Artifact SHA-256: `efa0db3ce43349d8b1c9158d7134c37a9bd501a11a86efd4227af73509e6032a`
- Review packet: `.geki/review/spec/brd.md-feasibility-security.json`
- Packet hash: `369415c54172929a31d1d3440ace5cee13af524a71aa734910624cddaf42a73c`
- Lens: feasibility/security

## Finding BFS-01 — The zero-cost provider gate has no pass/fail contract

- **Severity:** Medium
- **Requirement:** Make the free-tier bill of materials a reproducible release gate for the exact demo accounts and bounded demo workload.
- **Evidence:** Lines 322–326 require Supabase, hosting, email, and Google organizer/API operation at zero cost. Line 350 asks only whether the provider bill of materials and quota are “enough for the demo.” The BRD does not require an exact provider/account owner, account prerequisites, sender/domain verification, hard and rate limits, reserved demo volume, retry headroom, pre-demo quota check, or cleanup/reset procedure.
- **Risk:** A nominally free provider can still require a payment method, verified domain, approved sender, non-free feature, or quota that is too small after rehearsal traffic. The team can satisfy the written question with an estimate yet still discover an account- or quota-specific blocker during the live demonstration.
- **Recommendation:** Define a dated BOM per external provider with the exact account owner, enabled plan, required setup, hard/rate limits, bounded rehearsal-plus-live volume, retry allowance, data/egress allowance, idle/suspension behavior, and cleanup. Require a successful exact-account smoke test and quota check shortly before the demo. Failure blocks only the affected capability; no paid fallback is silently introduced.
- **User decision required:** No — this operationalizes the existing zero-cost constraint.
- **Confidence:** High

## Finding BFS-02 — Seeded state is not isolated from live authentication and external effects

- **Severity:** High
- **Requirement:** Define a fixture lifecycle that is isolated, attributable, reversible, and fail-closed for email, Calendar, room, and storage effects.
- **Evidence:** Line 26 says authentication, email, matching, scheduling, and administration are demonstrated like real users. Lines 291, 318, 341, and 374 allow labeled seeded states, exclude fixtures from real KPIs, and specifically seed `awaiting-feedback` before accepting real feedback. Line 327 restricts demo egress to an account allowlist, but the BRD does not define who may create fixtures, how fixture identities are distinguished from ordinary records, whether external side effects are suppressed by default, or how fixtures and derived records are cleaned up.
- **Risk:** A seeded meeting can accidentally enqueue real email or Calendar operations, consume a real room, contaminate ordinary audit/enforcement history, or be mistaken for a real lifecycle record. Conversely, globally suppressing effects can make the required live email/Calendar path impossible to demonstrate.
- **Recommendation:** Require an idempotent deployment/operator-only fixture command, immutable fixture/version/provenance markers, a dedicated synthetic cohort, default suppression of every external outbox, explicit per-cohort arming through the exact test-account allowlist, exclusion from real KPIs and enforcement history, a separate audit category, and deterministic cleanup. Real feedback on the seeded checkpoint must retain fixture provenance.
- **User decision required:** No — these controls preserve the approved live-versus-seeded intent.
- **Confidence:** High

## Finding BFS-03 — Privileged identity bootstrap and recovery are absent from the BRD

- **Severity:** High
- **Requirement:** Specify the complete Owner/Admin authority lifecycle needed to obtain and retain the first secure administrator without a hidden bypass.
- **Evidence:** Lines 63–65 define Admin, Owner, and deployment Operator responsibilities. Line 283 requires password plus TOTP for administrators, while lines 335–343 require real admin actions and forbid a hidden role bypass. The BRD does not define first-owner bootstrap, admin invitation/activation/revocation, owner grant/transfer, the last-usable-owner invariant, session revocation after authority changes, TOTP/recovery-code replacement, sole-owner lockout recovery, or the limits and audit trail of deployment-operator authority.
- **Risk:** Implementation can only reach the required admin demo through a manually inserted privileged row, shared credential, reusable recovery endpoint, or unreviewed database mutation. Lockout or concurrent owner changes can also leave no usable owner or preserve revoked authority.
- **Recommendation:** Add business rules for one-time first-owner bootstrap; invitation-based admin activation; MFA acceptance for owner changes; serialized enforcement of at least one usable owner; session and authority-epoch revocation; bounded TOTP recovery; and an external, audited, non-web deployment recovery ceremony with no reusable bypass. Tie the demo acceptance criterion to this documented path.
- **User decision required:** Yes — approve the bootstrap and sole-owner recovery authority, including whether the named deployment Operator may perform the bounded recovery ceremony.
- **Confidence:** High

## Finding BFS-04 — “Anyone with the link” Drive use lacks a course-data boundary and access lifecycle

- **Severity:** High
- **Requirement:** Decide whether the course deployment is strictly synthetic for proposal/evidence content and define the in-application disclosure lifecycle for transferable Drive URLs.
- **Evidence:** Line 26 says business data is “mostly” synthetic rather than exclusively synthetic. Lines 146–151 rely on a leader assertion that a proposal is an allowed format and shared as `Anyone with the link - Viewer`. Line 209 permits unverified, append-only Drive evidence links; line 232 gives proposal access a 30-day “best effort” period; line 275 excludes access-bearing URLs from general audit. Secure production evidence and scanning are deferred at lines 357–360.
- **Risk:** A real proposal, allegation, or evidence document can be publicly transferable outside application authorization with no scanning or permission verification. Hiding the link in the application cannot revoke a copied URL, and the BRD does not say who may view it before/after invitation acceptance, rejection, expiry, cancellation, or the 30-day period.
- **Recommendation:** For the course deployment, require synthetic proposal and evidence content unless a restricted channel is delivered now. Define authorized viewers and visibility transitions, disclose that the platform does not verify content/permission and cannot revoke copied URLs, store a non-access-bearing internal reference in general audit, and require typed problem reporting without server-side fetching. Make the 30-day window start from a defined terminal meeting/recovery outcome.
- **User decision required:** Yes — confirm synthetic-only Drive content for the course; otherwise the secure evidence/document channel can no longer be deferred.
- **Confidence:** High

## Finding BFS-05 — Calendar/room confirmation omits partial-success, drift, and fallback contracts

- **Severity:** High
- **Requirement:** Define a recoverable provisioning contract for central Calendar, delegated Calendar, and room allocation before any meeting becomes authoritative.
- **Evidence:** Lines 85–87 make the product authoritative and state that direct Google changes do not alter its lifecycle. Lines 177–180 create Calendar/Meet, merely “consider” delegated authorization if the central spike fails, and remove Online when no contract works. Lines 184–187 forbid room double-booking and require a usable committed resource before confirmation. Line 196 requires versioned/idempotent changes, but no rule covers external success followed by database failure, database success followed by external failure, orphan cleanup, external drift, or an atomic mode/resource swap.
- **Risk:** Retries can create duplicate Calendar events, an orphan Meet event can survive a failed confirmation, room and meeting state can diverge, and direct Google cancellation can leave users following stale authoritative logistics. Delegated OAuth also adds consent, token custody, and account-availability requirements that are not approved by saying it will be “considered.”
- **Recommendation:** Require a durable idempotent provisioning/compensation workflow with stable external identifiers, generation/version fencing, atomic room conflict protection, per-resource status, bounded retries, orphan cleanup, and operator-visible terminal failure. Define reconciliation as restore-the-authoritative-projection or route an external change through the normal authorized product flow. Model online capability explicitly as unvalidated, central-enabled, delegated-enabled, or unavailable; do not expose Online until one exact-account contract passes.
- **User decision required:** Yes — if the central organizer spike fails, decide whether delegated mentor/investor authorization is approved or Online becomes unavailable for the course deployment.
- **Confidence:** High

## Finding BFS-06 — The audit requirement is too narrow to verify privileged and external actions

- **Severity:** Medium
- **Requirement:** Define minimum course-demo audit coverage, writer immutability, reader authorization, and redaction independently of the later institutional retention policy.
- **Evidence:** Lines 48 and 268–275 require operational history and an append-only audit containing actor, time, source, correlation, reason, and result while excluding sensitive content and access-bearing URLs. Line 352 leaves institutional retention/audit policy open. The BRD does not enumerate security-critical events, external side effects, privileged audit readers, export behavior, or how append-only storage is enforced against application/admin mutation.
- **Risk:** A dashboard can display business history while omitting failed login, role grant/revocation, recovery, fixture creation, egress, Drive access, Calendar/room compensation, sanction, or administrative-read events. An “append-only” table writable by the ordinary application/admin role is not a reliable audit trail, and overbroad audit content can leak OTP, OAuth, Meet, or Drive secrets.
- **Recommendation:** Establish a minimum event inventory for authentication, privileged authority, import approval, fixture creation, external egress/provisioning, Drive-reference access, enforcement, recovery, and audit access/export. Require a restricted append-only writer path, stable actor/subject IDs, safe result codes, correlation/idempotency identifiers, redaction rules, and least-privilege audited reads. Use a documented short course retention default until the university policy supersedes it.
- **User decision required:** No for the minimum course controls; the institutional retention duration remains a separate handoff decision.
- **Confidence:** High

## Finding BFS-07 — Deferred handoff questions are not stated as production-promotion blockers

- **Severity:** High
- **Requirement:** Separate course-demo readiness from institutional production readiness with an explicit no-promotion/no-real-data gate.
- **Evidence:** Line 66 names the university as future operational owner. Lines 352–353 leave institutional retention/audit and cross-project data-sharing contracts open, while lines 357–360 defer official roster integration, secure evidence, production scanning, and complete legal/retention policy. The BRD does not state that these deferrals forbid production use or real institutional data after the course demo.
- **Risk:** A working course deployment can be mistaken for handoff-ready and begin processing real rosters, proposals, reports, or evidence before lawful basis, data ownership, retention/deletion, investigator access, secure document handling, operational account ownership, and cross-project interfaces are agreed.
- **Recommendation:** Add a distinct institutional-handoff gate that blocks promotion and real data until policy owners approve data classification, lawful/authorized use, retention/deletion/legal hold, investigator and support access, secure document/evidence channels, roster source, external-account ownership, incident response, backup/recovery, and the eight-project data contract. Require a clean environment or controlled migration rather than relabeling the course deployment as production.
- **User decision required:** No — unresolved listed gates should fail closed. Their substantive policy choices still require the university stakeholders named by the BRD.
- **Confidence:** High

## Review conclusion

The BRD is feasible for a bounded, synthetic, zero-cost course demonstration. Its strongest existing controls are the test-account egress allowlist, authoritative internal scheduling model, explicit provider spikes, audit redaction, and labeled seeded checkpoint. The remaining high-impact work is to turn those principles into blocking contracts for privileged bootstrap, fixture isolation, Drive data classification, recoverable provisioning, and institutional promotion.
