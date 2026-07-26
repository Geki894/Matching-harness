# Architecture stop recheck — feasibility, cost, provider

- **Artifact:** `_bmad-output/architecture.md`
- **Artifact SHA-256:** `69175232f853b87d8279e1af5443f4c56484d907c329e2c2677b7648bcfadb25`
- **Packet:** `.geki/review/spec/architecture.md-feasibility-cost-provider-stop.json`
- **Packet hash:** `65a9bff6297ae42169296af042f5aef9333de8700959a36bc00d5d547016cc9d`
- **Lens:** `feasibility-cost-provider-stop`
- **Stop result:** **NOT PASS — 2 material unresolved findings**

## FCP-STOP-01 — Daily mail reserve does not prove the binding Auth hourly capacity

- **Severity:** High
- **Requirement:** The maximum allowed rehearsal/login schedule must fit both the Brevo daily budget and Supabase Auth's binding hourly SMTP rate, including resends, Admin recovery, retries, and the 30% safety margin.
- **Evidence:** Section 3.1 states a default Supabase custom-SMTP Auth limit of 30 emails/hour. Section 17.18 allows 20 recipient mailboxes and two full rehearsals/day, reserves 80 OTP/Admin messages/day, and derives a 210/300 daily admission bound. It does not state how many fresh logins/resends occur per rehearsal, constrain the two rehearsals to separate hourly windows, or map the 80-message daily reserve to the 30/hour Auth limit.
- **Risk:** Two login-heavy rehearsals, a restart that invalidates prepared sessions, or OTP resends can exceed 30 Auth messages within an hour while the daily ledger still reports ample capacity. Supabase can reject/delay OTP before Brevo's 300/day threshold is approached, blocking legitimate login/recovery and invalidating the advertised live-egress bound.
- **Recommendation:** Extend `GATE-BOM-01` with an hourly Auth journey model: maximum concurrent fresh logins, resend allowance, Admin recovery allowance, session reuse/expiry assumptions, and minimum spacing between full rehearsals. Enforce the hourly reservation in admission control, expose remaining hourly capacity, and run an exact-account burst/limit/recovery smoke at the declared maximum plus retry margin.
- **User decision required:** Yes — choose the maximum fresh-login concurrency and whether two full rehearsals must be schedulable within the same hour.
- **Confidence:** High

## FCP-STOP-02 — Bounce-driven invitation voiding has no mandatory provider signal

- **Severity:** High
- **Requirement:** Because a bounce/terminal delivery failure must atomically void an invitation without candidate liability, the deployed course adapter needs one mandatory, tested source of terminal delivery events.
- **Evidence:** Section 8.4 says the delivery webhook is optional. Sections 17.6 and 17.19 nevertheless require `accepted → bounced`, atomic invitation voiding, and no candidate liability. Poll/provider-log reconciliation is specified for an ambiguous dispatch timeout, but the artifact does not require a signed Brevo webhook or a cursor-based delivery-event polling path for an already accepted message.
- **Risk:** An accepted message can later bounce while the application never observes it; the deadline continues, the candidate appears non-responsive, and downstream cooldown/liability logic can contradict the stated domain rule. A dashboard “SMTP bounce” signal cannot be implemented reliably from accepted receipts alone.
- **Recommendation:** Make exactly one terminal-delivery ingestion mechanism a provider gate requirement: preferably a signature-verified, deduplicated Brevo webhook with durable event inbox, ordering/replay handling, and health/freshness alert; otherwise a proven provider event/log polling API with durable cursor and equivalent latency. Define fail-closed behavior when that signal is unavailable and test accepted-then-bounced, duplicate, late, and out-of-order events.
- **User decision required:** No.
- **Confidence:** High
