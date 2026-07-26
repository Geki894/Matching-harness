# Epic/Story closure review — security, provider gates, quota, cleanup

- **Artifact:** `_bmad-output/epics/index.md`
- **Artifact SHA-256:** `a9c645ce49e88915b8e9c838a6f3ab41e96a9bbd4136a68b58dee669cab841aa`
- **Packet:** `.geki/review/spec/index.md-security-provider-gates-closure.json`
- **Packet hash:** `af4789052f90a8daba390dcdb0b9b0ff8cd4855ab78fb7cda4d83663177de125`
- **Lens:** `security-provider-gates-closure`
- **Overall result:** **FAIL — 1 material gate-graph regression remains**

## Individual contract results

| Prior contract | Result | Closure evidence |
|---|---|---|
| ESG-01 — gate producer/consumer behavior | **FAIL** | S03.2/S03.4 correctly produce typed outcomes without self-gating, and S03.3/S03.5 declare required outcomes. However, the `mail-failed-degraded` branch cannot reach S07.7, and S07.7 does not declare exact accepted MAIL/CAL outcomes despite being listed as their consumer. See ESG-CLOSE-01. |
| ESG-02 — provider-neutral OTP before live mail certification | **PASS** | S01.3 owns fake/local Hook, reservation, and direct-bypass security tests; S03.2 separately certifies the existing implementation against the exact Brevo account and explicitly requires no prior live gate evidence. |
| ESG-03 — shared hourly/daily quota ownership | **PASS** | S01.6 owns the 80/120/10 and 210/300 schema plus reservation/refund/ambiguous/day-boundary/concurrent admission and 70/85/95 tests; S03.2 adds the live hourly envelope. |
| ESG-04 — shared provider obligations | **PASS** | S03.1 defines the common recipient/quota/result/causal/receipt/cleanup contract; S03.3, S03.5, S03.7, S03.8, and S04.6 either bind it explicitly or own the corresponding containment/cleanup acceptance. |
| ESG-05 — enforcement external containment | **PASS** | S06.2 now depends on S03.8 and requires provider containment plus residual-incident behavior; S03.8 owns attendee removal, fencing/recreation, epoch/send race, and idempotent old-resource cleanup. |
| ESG-06 — cleanup readiness before rehearsal/deployment | **PASS** | S07.1 is a dedicated retention/cleanup engine before S07.2 observability and S07.7 rehearsal; it owns hold/reopen CAS, partial provider failure, dry-run, tombstone, retry, and cleanup receipts. |
| ESG-07 — machine-addressable readiness edges | **PASS** | E07 Stories now list concrete Story IDs, and Section 9 makes the Story DAG authoritative while requiring Story Contracts to declare owned paths, schema/shared contracts, migration predecessor, and overlap constraints. |

## ESG-CLOSE-01 — The degraded mail outcome is typed but has no executable path to closure rehearsal

- **Severity:** High
- **Requirement:** Every typed gate outcome must lead to an explicit, acyclic consumer path: PASS enables live capability; degraded/failure still enables provider-neutral security and BOM rehearsal that records the blocker without pretending live mail succeeded.
- **Evidence:** S03.2 can finish as `mail-pass` or `mail-failed-degraded`. S03.3 requires `mail-pass`; S03.7 depends on S03.3; S03.8 depends on S03.7; S07.4 depends on S03.8; and S07.7 depends on S07.4. Therefore `mail-failed-degraded` cannot reach S07.7 even though S07.7 promises provider-degraded behavior and a typed degraded/blocker result. The coverage ledger calls S07.7 a consumer of both GATE-MAIL-01 and GATE-CAL-01, while S07.7 declares neither the exact MAIL outcomes nor the exact three CAL outcomes it accepts.
- **Risk:** A failed exact-account mail gate deadlocks the DAG before security containment and BOM closure can produce degraded evidence. Readiness cannot distinguish “live deployment blocked but degraded rehearsal completed” from “work cannot run.” This defeats the producer/consumer outcome model and can hide whether fake-provider containment, cleanup, and quota behavior were actually verified.
- **Recommendation:** Split provider-neutral implementation/security evidence from live enablement. Allow S03.3/S03.7/S03.8 and S07.4 to run against the shared fake contract after S03.2 produces either mail outcome, while guarding all real mail egress and live-mail acceptance on `mail-pass`. In S07.7, list exact accepted inputs: `mail-pass|mail-failed-degraded` and all three GATE-CAL outcomes; define that only a combination satisfying deployment prerequisites may produce `bom-pass`, while other combinations produce typed degraded/blocker evidence. Keep S04.6 and S07.8 gated on the live-mail/deployment PASS outcomes.
- **User decision required:** No.
- **Confidence:** High

The PASS entries above are contract-level closure judgments, not claims that provider accounts or implementation have already passed live evidence. GATE-MAIL-01, GATE-CAL-01, and GATE-BOM-01 remain executable stop conditions.
