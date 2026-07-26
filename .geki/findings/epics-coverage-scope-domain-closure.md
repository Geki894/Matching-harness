# Epic/Story Master — Coverage/Scope/Domain Closure Review

- Artifact: `_bmad-output/epics/index.md`
- Artifact SHA-256: `a9c645ce49e88915b8e9c838a6f3ab41e96a9bbd4136a68b58dee669cab841aa`
- Packet: `.geki/review/spec/index.md-coverage-scope-domain-closure.json`
- Packet hash: `3aa4793ad3172acd958c20d1da5d3165e1de80ddda50a834dbc8467589f6e154`
- Lens: coverage, scope preservation, domain deadlines/authority, and requirement-to-Story traceability.

## Decision: PASS — proceed to individual Story contracts

No blocker or major unresolved issue remains from CSD-01 through CSD-08 at master-plan level.

The current plan contains 43 Stories. All referenced Story dependencies exist, and the Story dependency graph is acyclic.

## Closure evidence

### CSD-01 — Requirement coverage ledger: closed

- Section 10 maps every declared FR/NFR range and provider gate to authoritative Stories and a scope class.
- Cross-Epic rules require dependency approval, mutation/provider/UI obligations, owned paths/schema/shared-contract declarations, and additive/versioned shared changes.
- The artifact explicitly retains full planned scope rather than treating `core live` as deletion.
- Evidence: lines 611–654.

### CSD-02 — OTP/mail dependency cycle: closed

- S01.3 is now provider-neutral and passes against a fake/local Auth Hook adapter without live-provider evidence.
- S03.2 depends on S01.3, produces typed `GATE-MAIL-01` outcomes, and does not require the gate it creates.
- Consumers that require live mail explicitly require `mail-pass`.
- Evidence: lines 32–34, 76–86, and 247–264.

### CSD-03 — Privileged identity ownership: closed

- S01.4 now owns Admin invitation/activation expiry/replay, revoke, Owner grant/transfer, sole-Owner replacement, exact-change step-up, and session/epoch revocation.
- Evidence: lines 88–98.

### CSD-04 — Enforcement dependencies: closed

- S06.2 directly depends on provider recovery/containment, group lifecycle, Leader transfer, and historical feedback-authority Stories in addition to case intake.
- Its acceptance covers future-work cleanup, started-meeting closure, sanctioned-session scope, epoch revocation, and residual provider incident handling.
- Evidence: lines 480–490.

### CSD-05 — Late-cancellation lifecycle: closed

- S02.6 now owns ordinary cancellation reason, versioned pending late cancellation, continued confirmed state until Admin decision, exact-start expiry, and decision/expiry CAS.
- Evidence: lines 205–217.

### CSD-06 — Waitlist/cooldown/opt-out deadlines: closed

- S02.4 specifies waitlist 14 days, same-pair cooldown 7 days, and candidate opt-out 30 days using the authoritative database clock.
- It also defines lazy/worker expiry convergence and non-automatic redispatch.
- Evidence: lines 181–192.

### CSD-07 — Professional revoke historical authority: closed

- S04.4 states that revoke blocks new work but preserves narrow started-meeting authority through ordinary cutoffs and includes revoke-versus-submit tests.
- S05.4 owns the integrated feedback/amend/outcome visibility and transfer/dissolution/revoke race.
- Evidence: lines 372–383 and 449–459.

### CSD-08 — Professional bulk-import dependency: closed

- S04.4 now depends on S04.1 and S04.2, reusing the bounded parser/preview and atomic component import contracts for bulk preapproval.
- Evidence: lines 339–383.

## Residual risk for individual-contract review

The master ledger assigns some FR ranges to multiple Stories. Individual Story contracts must therefore enumerate the exact FR/NFR IDs and acceptance clauses they own, define handoff boundaries where a range is shared, and demonstrate no duplicate or unowned requirement. This is expected next-stage detail and is not a blocker to proceeding.

Individual-contract review must also verify each Story's `owned_paths`, schema objects, migration predecessor, forbidden overlap, deadline/race cases, and gate outcome consumption; this closure does not establish those details automatically.
