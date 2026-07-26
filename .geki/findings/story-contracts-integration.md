# Story Contracts — Integration decision log

- Scope: first generated set of 47 human/machine Story Contracts
- Integrator: primary planning session, independent from sample reviewers
- Disposition: first set rejected; generator corrected and all 47 regenerated

## Accepted generator-wide findings

| Finding family | Disposition | Integrated correction |
|---|---|---|
| GEN-01 / SC-GEN-01 | accepted | Master outline bullets now become executable Given/When/Then-style scenarios with actor/context, expected version, DB clock, idempotency, stable error/result, audit and race/fault oracle. Twelve high-risk Stories have domain-specific scenarios. |
| GEN-02 | accepted | Every Story declares exact `ownedRequirements`, shared NFRs, upstream acceptance refs and handoff from/to. |
| GEN-03 / SC-GEN-03 | accepted | Removed last-dependency heuristic; `migrationPredecessors` now preserves the complete dependency set and requires a serialized merge head. |
| GEN-04 / SC-GEN-02 | accepted | Write ownership uses Story-specific subpaths; broad surfaces are explicit read-only paths. Automated scan reports zero unordered non-migration write overlaps. |
| GEN-05 | accepted | Added Story-specific boundaries against dependency internals, downstream acceptance absorption and Epic-specific forbidden operations. |
| GEN-06 | accepted | Every acceptance scenario produces happy, permission-negative, stale/duplicate and race/fault evidence cases. |
| Testability migration mismatch | accepted | Migration/test paths are emitted only for Stories with named schema objects; every such Story requires `database-migration` evidence. Automated mismatch count is zero. |
| S03.2 gate evidence | accepted | Added durable typed gate result, exact evidence fields and pure `mail-pass` computation rule. |
| S03.8 containment oracle | accepted | Added revocation proof/read-back, fence/recreate states, branch completion and stale generation behavior. |
| S06.5 projection snapshot | accepted | Added sanction-version resource snapshot, per-resource terminal/residual states and lift/retry race semantics. |
| Domain sample specifics | accepted | Expanded invitation, meeting confirmation/late cancel, professional review/revoke and historical feedback/retention transitions with exact deadlines and stable conflict outcomes. |
| Final domain re-sample | accepted | Removed generic low-risk fallback; all 47 Stories now have explicit typed scenarios. S02.5 owns `pending-delivery` plus public accepted-receipt handoff and counter deadline is submission+12h; S02.6 supersedes competing late requests; S04.7 hands revoke snapshot to S05.4; S05.4 depends S05.3 and only emits cleanup eligibility to S07.1. |
| Final security re-sample | accepted | Classified scaffold/invariant/provider/gate/evidence contracts; split owned versus consumed schema objects and assigned one owner per object; mail evidence freshness is exactly stale at age >=5 minutes by DB clock. |
| Final testability re-sample | accepted | S01.1 owns manifests/lockfiles/CI/shell/tokens/e2e paths without fake domain mutations; S03.4, S04.2 and S07.7 have deterministic outcome precedence rules. |

## Mechanical evidence after regeneration

- 7 human Epic documents and 7 machine Epic contracts.
- 47 human Story documents and 47 machine Story contracts.
- 0 duplicate/unknown Story IDs; 0 dependency cycles in master.
- 0 non-migration owned-path overlaps.
- 0 owned-schema-object overlaps; consumed objects name their authoritative owner.
- 0 migration-path versus `database-migration` evidence mismatches.
- Requirement generator fails on duplicate authoritative ownership; shared obligations name their owner/handoff.
- Every Story has at least three Story-specific executable acceptance scenarios; missing a scenario map now fails generation.
- No approval sidecars exist; all contracts remain `draft`.

## Remaining action

Run fresh risk-selected sample review on the regenerated hashes. Do not approve contracts until all affected lenses pass.
