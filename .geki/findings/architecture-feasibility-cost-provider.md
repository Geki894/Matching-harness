# Architecture review — feasibility, cost, provider

- **Artifact:** `_bmad-output/architecture.md`
- **Artifact SHA-256:** `f618313ce5d1c5da397795d3bd7bac094c4f7e831b50f6ca9a2b04046f7503e3`
- **Packet:** `.geki/review/spec/architecture.md-feasibility-cost-provider.json`
- **Packet hash:** `c39993cc12aa3929470427e9900b8ad6a6591afb33edccd22628e10f8e302b1f`
- **Lens:** `feasibility-cost-provider`

## FCP-01 — The zero-cost claim has quotas but no workload-to-quota proof

- **Severity:** High
- **Requirement:** The course deployment must demonstrate that its maximum cohort, rehearsals, retries, storage growth, egress, and scheduled/provider operations remain below every free-tier limit with the promised 30% margin.
- **Evidence:** Section 3.1 lists headline limits for Supabase, Brevo, Vercel, and Google testing. Section 16 defers the bounded cohort/message/calendar volume and 30% retry margin to `GATE-BOM-01`. No numeric workload model maps user journeys to OTPs, lifecycle emails, Calendar operations, Edge invocations, database/audit bytes, or egress, yet the baseline already selects the free providers as feasible.
- **Risk:** A single rehearsal, retry burst, retained audit/outbox data, or repeated OTP flow can exceed a daily/rate/storage limit even when monthly headline quotas look ample. The team cannot size fixtures or define a meaningful fail-closed threshold before Stories are implemented.
- **Recommendation:** Produce a gate artifact with explicit maximum accounts/groups/meetings, rehearsals per day, per-journey provider calls, worst-case retries, one-minute worker invocations, stored bytes and retention, egress, and a 30% reserve for every binding quota. Treat unknown or non-hard provider limits as zero until the exact-account spike proves them.
- **User decision required:** Yes — approve the maximum course cohort/rehearsal frequency and which capabilities may degrade first when the bound is reached.
- **Confidence:** High

## FCP-02 — One minute-triggered worker has no runtime budget or backpressure contract

- **Severity:** High
- **Requirement:** Scheduled work must finish within the provider/runtime execution envelope and make bounded progress under backlog without starving deadlines, provider delivery, reconciliation, reminders, or cleanup.
- **Evidence:** Section 8.2 assigns one every-minute job all deadline transitions, due outbox claims, lease recovery, Calendar reconciliation, reminders, and cleanup. Section 8.1 defines per-message leases/retries but no per-run wall-clock budget, batch size, priority, continuation cursor, maximum parallel provider calls, backlog admission, or next-tick behavior when one run overlaps another.
- **Risk:** A reconciliation or cleanup backlog can consume the whole function execution window, cause overlapping runs, repeatedly reclaim leases, amplify provider calls, and delay time-sensitive invitations. Invocation quota may remain low while runtime and downstream rate limits fail.
- **Recommendation:** Specify bounded batches and per-class priorities, a hard wall-clock/operation budget, continuation cursors, maximum concurrency per provider, overlap behavior, backlog thresholds, and measurable drain-time objectives. Calculate the worst-case invocation/runtime cost and test a backlog larger than one run can process.
- **User decision required:** No.
- **Confidence:** High

## FCP-03 — Supabase Auth and domain mail compete for a quota the application cannot currently reserve

- **Severity:** High
- **Requirement:** Critical OTP/recovery delivery must retain a known quota reserve while non-critical lifecycle mail is throttled, even though Supabase Auth and the application use the same Brevo free account.
- **Evidence:** Sections 3 and 8.4 route Supabase Auth through Brevo custom SMTP and domain transactional mail through Brevo API/SMTP. Section 8.4 promises warnings at 70%, suppression at 85%, and fail-closed new dispatch at 95%. Auth SMTP sends do not pass through the application outbox, so the architecture has no stated atomic ledger or provider-stat reconciliation that includes both send paths.
- **Risk:** OTP abuse or normal Auth traffic can silently consume the 300-email daily allowance while the application believes capacity remains; domain mail can also exhaust the quota needed for login/recovery. The stated thresholds and invitation semantics are not enforceable from outbox state alone.
- **Recommendation:** Define a single quota authority that reconciles Brevo account usage and reserves a daily/hourly budget for Auth. Add app-side OTP admission limits, conservative accounting for unknown/ambiguous sends, and a deterministic degraded-login/recovery mode. If one shared free account cannot provide enforceable reservation, make separate-capacity mail or prepared-account fixture mode an explicit gate outcome.
- **User decision required:** Yes — choose the minimum OTP/recovery reserve and whether prepared-account/in-app degraded authentication is acceptable for the demo.
- **Confidence:** High

## FCP-04 — “Brevo API/SMTP” leaves retry idempotency and deadline semantics unresolved

- **Severity:** High
- **Requirement:** The selected mail transport must define what an ambiguous timeout means, whether a retry can duplicate a message, and exactly which provider state starts an invitation deadline.
- **Evidence:** Section 8.4 allows Brevo API or SMTP, gives each outbox item a stable message key, and says an invitation deadline begins after “successful dispatch.” SMTP does not inherently consume an application idempotency key, and provider acceptance is not proof of inbox delivery. The delivery webhook is optional, so neither “successful” nor safe retry behavior is uniquely defined.
- **Risk:** A timeout after provider acceptance can cause duplicate invitations on retry; treating provider acceptance as delivery can start a deadline for mail that bounced or was delayed; waiting for delivery without a mandatory signal can leave invitations pending forever.
- **Recommendation:** Select one course transport and document its idempotency capability/error taxonomy. Define `accepted`, `delivered`, `bounced`, `unknown`, and terminal states; state which one starts the domain deadline; require deduplicated webhook/poll evidence if delivery matters; and specify recovery for ambiguous outcomes. Test timeout-after-acceptance and late webhook ordering.
- **User decision required:** Yes — decide whether deadline fairness requires confirmed delivery or only provider acceptance, and whether duplicate mail is an accepted at-least-once trade-off.
- **Confidence:** High

## FCP-05 — Cloud preview isolation conflicts with the one-project course BOM

- **Severity:** Medium
- **Requirement:** Every cloud environment must have a concrete database/provider allocation that preserves isolation without silently adding paid or separately owned resources.
- **Evidence:** Section 14 defines `preview` as Vercel preview plus an “isolated/explicit test Supabase config,” while `course` is one Supabase Free project and ADR-002 also selects one free project. The artifact does not say whether preview gets a second hosted project, is disabled, uses the course database under a schema/tenant boundary, or uses local-only validation.
- **Risk:** Implementers may point preview builds at the course database, mixing fixtures and secrets with rehearsal data, or create another project/account that invalidates the ownership/BOM assumptions. Automatic previews can also emit provider calls unless every deployment has correctly disarmed egress.
- **Recommendation:** Choose and document one topology: no cloud preview; a separately owned free preview project with its own quota/secret inventory; or an explicitly isolated database boundary proven not to share course data. Ensure preview deployment fails closed when its isolated config or disarmed-egress flag is absent.
- **User decision required:** Yes — choose whether a hosted preview is required and who owns any second Supabase project.
- **Confidence:** High

## FCP-06 — XLSX parsing is not proven to fit the Vercel Hobby request envelope

- **Severity:** High
- **Requirement:** The maximum supported workbook must upload and parse within the exact request-body, memory, CPU, and duration constraints of the selected Hobby deployment.
- **Evidence:** Sections 3 and 14 place the Next.js web application on Vercel Hobby. Section 9.1 parses CSV/XLSX in a bounded server operation, with XLSX reading one visible worksheet/range, but gives no numeric workbook limits, streaming/staging topology, runtime configuration, or exact-plan spike. XLSX parsers commonly materialize archive and shared-string structures even when only one sheet is wanted.
- **Risk:** A workbook that satisfies product row limits may still exceed request-body or function memory/time limits, producing a course-blocking import failure that local tests do not reproduce. Retrying can consume compute and create inconsistent preview/job state.
- **Recommendation:** Add an exact deployed-runtime import spike using the maximum allowed workbook and pathological-but-valid inputs. Pin ingress bytes, expanded bytes, rows/cells/strings, memory, and wall-clock limits below measured headroom; make CSV-only degraded fallback explicit if XLSX cannot fit; and ensure failed parses leave no committable preview.
- **User decision required:** Yes — approve the maximum workbook size and whether CSV-only fallback satisfies the course outcome.
- **Confidence:** High

## FCP-07 — Provider retry policy is generic despite incompatible Calendar and mail failure modes

- **Severity:** Medium
- **Requirement:** Each provider adapter must classify retryable, terminal, quota, authentication, duplicate, and ambiguous outcomes according to that provider's contract.
- **Evidence:** Section 8.1 defines generic exponential retry with jitter and a bounded terminal state. Calendar uses deterministic event IDs, asynchronous conference polling, generation checks, revoke/re-consent, and low-quota tests; email may use API or SMTP. No adapter contract maps provider-specific errors, `Retry-After`, duplicate-ID responses, expired OAuth, conference failure, or ambiguous network completion to retry/reconcile/manual-recovery actions.
- **Risk:** Generic retries can waste quota on permanent auth/scope errors, turn a successful Calendar insert into a false failure on duplicate ID, retry conference polling too aggressively, or duplicate SMTP mail. Gate evidence will not translate into deterministic production behavior without an error taxonomy.
- **Recommendation:** Define a versioned result/error contract per adapter with provider code mapping, retry delay and budget, reconciliation/read-after-write rule, terminal capability state, and operator action. Make quota/auth errors stop dispatch promptly and prove duplicate/timeout recovery in contract tests.
- **User decision required:** No.
- **Confidence:** High
