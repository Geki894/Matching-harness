# Epic/Story master — Integration decision log

- Artifact: `_bmad-output/epics/index.md`
- Integrator: primary planning session, independent from the three reviewers
- Scope: integrate coverage/domain, security/provider-gate, and dependency/sizing/testability findings
- Result: 7 Epic / 47 Story; ready for focused re-review, not yet implementation-approved

## Accepted findings

| Finding | Disposition | Integrated change |
|---|---|---|
| CSD-01 | accepted | Added requirement-to-Story coverage ledger for all FR/NFR/gates and scope classes. |
| CSD-02, ESG-02, EP-DS-01 | accepted | S01.3 now proves provider-neutral Auth Hook/reservation behavior with fake/local mail; S03.2 only certifies exact-account live mail and produces GATE-MAIL-01. |
| CSD-03 | accepted | S01.4 now owns Admin invitation/activation/revoke, Owner grant/transfer/sole-Owner replacement, and session/epoch consequences. |
| CSD-04 | accepted | S06.2 directly depends on group lifecycle, leader transfer, historical authority, provider recovery and wrong-recipient containment. |
| CSD-05 | accepted | Complete late-cancellation submit/pending/approve/deny/exact-start-expiry lifecycle remains in S02.6. |
| CSD-06 | accepted | S02.4 fixes waitlist=14 days, same-pair cooldown=7 days, candidate opt-out=30 days with authoritative expiry/re-evaluation. |
| CSD-07 | accepted | S04.4/S05.4 preserve narrow historical professional closure through normal cutoff after revoke. |
| CSD-08, EP-DS-03 | accepted | Professional bulk import reuses and depends on S04.1/S04.2. |
| ESG-01, EP-DS-02 | accepted | Gate-producer/consumer semantics added; Calendar spike has central, delegated-eligible, and room-only terminal branches. |
| ESG-03 | accepted | Daily/hourly atomic quota ledger and threshold behavior moved into S01.6 before live-mail consumers. |
| ESG-04, EP-DS-04 | accepted | Shared provider contract in S03.1; S04.3 owns domain truth, new S04.6 owns live people delivery; roster delivery and containment split. |
| ESG-05 | accepted | Sanction cascade depends on S03.8 and records residual external-access incidents. |
| ESG-06 | accepted | New S07.1 owns retention/cleanup before observability, rehearsal and deployment. |
| ESG-07, EP-DS-08 | accepted | Replaced E07 wildcard dependencies with exact Story IDs. |
| EP-DS-05 | accepted | Declared Story DAG authoritative; Epic diagram is value/milestone flow only. |
| EP-DS-06 | accepted | Added mandatory parallel-safety fields and merge rules for every Story Contract. |
| EP-DS-07 | accepted | Split audit/idempotency/seed, Calendar recovery/delivery/containment, and QA closure; total grew from 35 to 43 Stories. |
| Closure EP-DS-09 | accepted | Split former S01.4 into privileged activation/login, recovery/session governance, and Owner/Admin trust-root lifecycle; live certification now depends on recovery implementation. |
| Closure EP-DS-10 | accepted | S07.5 now directly depends on dispute and note screens. |
| Closure ESG-08 | accepted | Provider-neutral transactional/people delivery completes with fake adapter; `mail-failed-degraded` can reach security/BOM rehearsal, while live arm and `bom-pass` still require `mail-pass`. |
| Final EP-DS-11 | accepted | Calendar delivery/containment acceptance is capability-conditional; room-only explicitly uses room/in-app/email projections and never requires event/conference. |
| Final EP-DS-12 | accepted | Split professional self-registration/profile from Admin review/bulk import/revoke. |
| Final EP-DS-13 | accepted | Split domain sanction authority from external provider containment/residual incidents. |
| Final ESG-09 | accepted | S01.4 owns claim/login mechanics only; S01.6 owns issue/cancel/resend and atomic pending-invitation→active-role transition under trust-root lock. |

## User decisions already resolved by the planning conversation

1. E01 proves provider-independent authentication behavior; live provider delivery is certified later.
2. Complete late-cancellation processing remains in the core meeting Story.
3. Matching durations are 14-day waitlist, 7-day same-pair cooldown, and 30-day candidate opt-out.
4. Professional revoke preserves only object-scoped historical closure for meetings that already started.
5. A failed central Google path must still end in a usable delegated-eligible or room-only capability branch.

## Rejected or deferred findings

- None of the concrete findings was rejected.
- Institutional production hardening remains `institutional-blocked`, not silently treated as course scope.
- Live provider PASS is not assumed by planning; exact-account spikes must produce evidence.

## Residual review focus

Focused re-review must verify:

1. every requirement range has a real accountable Story and no contradictory deadline/authority owner;
2. dependency graph is acyclic and every gate producer/consumer is executable;
3. security containment, provider quota/ambiguous-result/cleanup, and parallel ownership are complete enough for individual Story contracts;
4. the 47-Story DAG remains acyclic after privileged-lifecycle, professional-review, and sanction-containment splitting.
