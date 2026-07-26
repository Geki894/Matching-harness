# Architecture review — security, identity, privacy

- **Artifact:** `_bmad-output/architecture.md`
- **Artifact SHA-256:** `f618313ce5d1c5da397795d3bd7bac094c4f7e831b50f6ca9a2b04046f7503e3`
- **Packet:** `.geki/review/spec/architecture.md-security-identity-privacy.json`
- **Packet hash:** `e86f71e24951dc2addf30819374c899835672df67385b53becb90ce2129195a4`
- **Lens:** `security-identity-privacy`

## SEC-01 — Protected read path bypasses the database authorization boundary

- **Severity:** Critical
- **Requirement:** Every protected read and write must enforce actor, app-session, active context, authority epoch, and subject relationship at a boundary that a route-level object reference bug cannot bypass.
- **Evidence:** Section 6.3 says the server client uses a service credential and explicitly requires each database *command* RPC to re-check authority. RLS only blocks `anon/authenticated` from domain tables. Section 10 says page reads go through application query handlers, but it does not require protected reads to use an equivalent database authorization function or a least-privilege database role. A Supabase service-role client bypasses RLS.
- **Risk:** A missing filter, forged identifier, or IDOR in any server query handler can read another group/profile/admin context because the database sees the all-powerful service role. The stated PostgreSQL deny-by-default posture therefore holds for anonymous clients, not for the main application read path.
- **Recommendation:** Prohibit ad-hoc service-client `select` access to protected tables. Define one enforceable read pattern: narrowly scoped query RPCs that validate the hashed `app_session` and current epoch/relationship in the database, or a least-privilege request role whose RLS context is derived from a verified app session. Add cross-context negative tests for every query contract and keep the service role only for isolated operational commands.
- **User decision required:** No.
- **Confidence:** High

## SEC-02 — The scheduled worker has no specified caller-authentication contract

- **Severity:** High
- **Requirement:** Only the intended scheduler/operator may invoke the Edge worker that transitions deadlines, claims outbox messages, reconciles providers, and performs cleanup.
- **Evidence:** Sections 2 and 8.2 say Supabase Cron calls the Edge Function worker every minute. Section 8.1 describes lease/generation safety after a worker begins processing, but no section defines how the Edge Function authenticates the Cron caller, rejects public/anonymous invocation, scopes its database credential, or prevents replay/parallel abuse.
- **Risk:** If the deployed function is publicly invocable or trusts only an easily reused static request, an attacker can amplify provider calls, consume email/Calendar quota, force cleanup/reconciliation work, and create contention. Lease correctness does not prevent repeated authorized-looking invocations from consuming capacity.
- **Recommendation:** Add an explicit machine-auth contract: JWT/service credential issuer and audience validation (or an equivalent private invocation mechanism), minimal invocation privilege, secret location/rotation, replay/freshness policy where applicable, and tests proving anonymous, expired, wrong-audience, and concurrently repeated calls fail safely.
- **User decision required:** No.
- **Confidence:** High

## SEC-03 — Abuse controls are named but cannot yet be implemented consistently on serverless

- **Severity:** High
- **Requirement:** OTP, login, report, invitation, import, URL-open, and Admin mutation limits must be atomic across Vercel instances, resistant to spoofed client IPs, and privacy-bounded.
- **Evidence:** Section 11 lists rate-limited actions and keys them by account/IP/risk, but defines no authoritative store, atomic algorithm, proxy/IP trust rule, reset behavior, or retention. Section 14 deploys the web tier to horizontally instantiated Vercel Hobby functions, where process-local counters are not authoritative.
- **Risk:** Limits can be bypassed by instance changes or races, legitimate users behind shared NAT can be locked out, and unbounded IP/account telemetry can itself become a privacy liability. OTP abuse can also consume the shared mail quota and deny login to the whole course cohort.
- **Recommendation:** Specify a database-backed atomic limiter (or another named shared store), normalized trusted-client-IP derivation, separate per-account/per-destination/per-IP buckets, progressive backoff, bounded retention/pseudonymization, and deterministic degraded behavior when the limiter store is unavailable. Include concurrent and proxy-header spoof tests.
- **User decision required:** Yes — approve the IP/account telemetry retention window and the intended trade-off between shared-network false positives and abuse resistance.
- **Confidence:** High

## SEC-04 — External recipient removal does not contain already disclosed meeting access

- **Severity:** High
- **Requirement:** Removing or disabling a participant must have a defined containment outcome for Calendar attendees, email recipients, Meet links, and any other access-bearing logistics already disclosed externally.
- **Evidence:** Sections 5.5 and 8.3 define participant snapshots, stable Calendar event identity, update/cancel, `sendUpdates=all`, and projection reconciliation. Sections 6.3 and 11 revoke application authority through epochs. No contract says what happens when a participant is removed after a Calendar invitation/Meet link was sent, whether attendee removal is mandatory, whether the conference identifier is rotated, or how residual access outside the application is surfaced.
- **Risk:** Application access can be revoked while a former or wrongly addressed participant retains a calendar copy and Meet URL. Reconciliation may make the projection internally consistent without actually containing information already delivered to the wrong recipient.
- **Recommendation:** Define recipient-delta handling as a security workflow: remove stale attendees, send cancellation/update, assess whether the provider can revoke their access, rotate/recreate conference resources when required, record residual exposure as an incident, and make the UI state the containment limit. Test roster change, account disable, participant replacement, and event-update failure.
- **User decision required:** Yes — decide whether residual possession of a previously delivered Meet URL is an accepted course risk or requires conference recreation/stronger provider controls.
- **Confidence:** High

## SEC-05 — Initial Owner bootstrap and sole-Owner recovery lack a trust-root protocol

- **Severity:** High
- **Requirement:** Creation or recovery of the highest-privilege Owner must be single-use, atomic, attributable, time-bounded, and anchored to a separately verified operator identity.
- **Evidence:** Section 5.1 lists `owner_transfers` and `operator_recovery_executions`; Section 12 names a `sole-owner-recovery` runbook; Section 14 gates deployment on a one-time Owner bootstrap and a locked bootstrap path. The architecture does not define who is authorized to bootstrap/recover, how their identity is proved, how competing attempts are serialized, what secret/capability is consumed, or how recovery evidence is audited.
- **Risk:** A forgotten bootstrap endpoint, leaked environment flag, race between first claims, or weak operator recovery can yield permanent highest-privilege takeover. “Path locked” is not an implementable security invariant without a durable state transition and credential-custody rule.
- **Recommendation:** Add a concrete bootstrap/recovery protocol with an atomic database guard, short-lived single-use capability, exact allowed identity, mandatory AAL2 where available, out-of-band custody/approval, epoch rotation, full session revocation, immutable audit event, and tests for replay, concurrent claims, expired capability, and last-Owner edge cases.
- **User decision required:** Yes — name the human/institutional recovery authority and required approval/custody model.
- **Confidence:** High

## SEC-06 — “Append-only audit” conflicts with unspecified retention and purge semantics

- **Severity:** High
- **Requirement:** Audit integrity and privacy deletion must coexist under an explicit retention, access, export, purge, and backup policy for each sensitive data class.
- **Evidence:** Sections 5.6 and 11 call `audit_events` append-only, say audit reads/exports create audit events, and defer retention/cleanup to the PRD with typed tombstones. They do not define database privileges that prevent update/delete, who may run a purge, which audit fields/tombstone anchors survive, how provider copies and backups are handled, or how a deletion of audit data remains attributable.
- **Risk:** An application/service credential may be able to rewrite evidence despite the “append-only” claim, or implementation may retain email/URL/content indefinitely to preserve audit anchors. Conversely, cleanup could erase security evidence without a controlled and auditable exception.
- **Recommendation:** Add a data-class retention matrix and database privilege model; separate append-only writer from a tightly controlled purge role; specify tombstone fields, export purpose/access, purge audit, backup expiry, and provider-side deletion/retention limits. Avoid storing raw personal data in integrity anchors.
- **User decision required:** Yes — retention durations and the authority allowed to execute exceptional export/purge are policy decisions.
- **Confidence:** High

## SEC-07 — Delegated OAuth ciphertext format and key lifecycle are incomplete

- **Severity:** Medium
- **Requirement:** Per-record provider credentials must have nonce-safe authenticated encryption, context binding, versioned rotation, and a recoverable failure path.
- **Evidence:** Sections 8.3 and 11 specify AES-256-GCM ciphertext with a key version and keep the encryption key in a deployment secret. They do not specify unique nonce generation, authenticated associated data, ciphertext envelope fields, rotation/re-encryption behavior, access separation, or what happens if an old key is unavailable.
- **Risk:** Nonce reuse can break GCM confidentiality; ciphertext copied between accounts/providers can be accepted without context binding; and a deployment key rotation can make every delegated integration unrecoverable or encourage indefinite retention of old keys.
- **Recommendation:** Define a versioned envelope containing algorithm, key id, random unique nonce, ciphertext, and tag; bind account/profile/provider/credential id as AAD; restrict decrypt to the adapter boundary; define key rotation and old-key retirement; and test tampering, record swapping, unknown key version, rotation, and revocation.
- **User decision required:** No.
- **Confidence:** High

## SEC-08 — XLSX rejection rules do not bound decompression/resource-exhaustion attacks

- **Severity:** Medium
- **Requirement:** Untrusted spreadsheet parsing must impose limits before and during archive decompression, not only on the resulting worksheet.
- **Evidence:** Section 9.1 rejects formula/DDE, macro/VBA, OLE/embed, external connection, and unsupported OOXML, and calls parsing “bounded,” but provides no compressed-byte, expanded-byte, archive-entry, compression-ratio, cell/string, parser-time, or memory ceiling. XLSX is an archive format and the web runtime is a shared serverless resource.
- **Risk:** A small zip bomb or pathological workbook can exhaust function memory/CPU before worksheet-level PRD limits are evaluated, causing denial of service and potentially consuming the free compute budget.
- **Recommendation:** Make the boundary implementable: cap upload bytes at ingress, inspect archive metadata before expansion, cap entries/expanded bytes/ratio/rows/cells/shared strings, abort on time/memory budget, and parse in an isolated bounded worker or fail closed. Add malicious archive and parser-complexity fixtures.
- **User decision required:** No.
- **Confidence:** High
