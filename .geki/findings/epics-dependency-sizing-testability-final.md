# Epic/Story final affected-lens review

- Packet: `.geki/review/spec/index.md-dependency-sizing-testability-final.json`
- Artifact: `_bmad-output/epics/index.md`
- Lens: `dependency-sizing-testability-final`
- Packet verified before and after review: valid
- Automated DAG check: 45 unique Story IDs, no unknown references, no direct cycles, every Story has a dependency declaration
- Decision for proceeding to individual Story Contracts: **FAIL**

Privileged mail dependency closure and S07.5 exact UX dependencies are now closed. Three major issues remain.

## EP-F-01 — Valid `room-only` gate outcome makes S03.7 and S03.8 acceptance impossible

- **Severity:** Critical
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** Every accepted gate branch must produce an executable downstream path whose acceptance does not require a capability that branch explicitly lacks.
- **Evidence:** S03.4 can produce `central-unsupported-room-only`; S03.5 explicitly accepts that branch and must not fake online capability. However:
  - S03.7 then requires stable Calendar event identity, attendee/event drift reconciliation, and Calendar delivery behavior.
  - S03.8 requires event/conference fencing and recreation.
  - S07.7 accepts every GATE-CAL-01 outcome, including room-only.
- **Risk:** The dependency graph is syntactically acyclic but semantically blocked: room-only is declared successful, yet downstream Stories cannot meet their unconditional Calendar/conference acceptance criteria.
- **Recommendation:** Make S03.7/S03.8 branch-aware or split them:
  - a branch-independent participant email/in-app delivery ledger;
  - Calendar reconciliation only for central/delegated online outcomes;
  - wrong-recipient Calendar/conference recreation only when an online external resource exists;
  - a room-only containment path that updates room/logistics recipients and records Calendar capability as unavailable.

  Gate consumers and S07.7 must require only the Stories applicable to the selected branch.

## EP-F-02 — S04.4 still combines three independently reviewable workflows

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** One autonomous Story Contract should own one bounded lifecycle and one independently demonstrable outcome.
- **Evidence:** S04.4 combines:
  1. professional self-registration/draft/submission;
  2. Admin approve/reject/revoke and dual-context authorization;
  3. bulk preapproval import + mailbox claim;
  4. historical authority after revoke and revoke-vs-submit/sanction races.
- **Risk:** The contract will span UI, import infrastructure, professional lifecycle, Admin authorization, and historical meeting access. Partial implementation can pass one area while leaving the Story unreviewable as a unit.
- **Recommendation:** Split into:
  - professional self-registration/profile submission;
  - Admin review, dual-profile lifecycle, revoke/historical authority;
  - professional bulk-preapproval import + mailbox claim using S04.1/S04.2.

  Keep S04.6 as the live-delivery integration consumer of the resulting domain Stories.

## EP-F-03 — S06.2 is still too broad for one autonomous sanction contract

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The sanction decision transaction and its asynchronous cross-module/provider cascade need separately testable failure boundaries.
- **Evidence:** S06.2 owns warning, temporary/indefinite sanction, group/profile subject rules, consequence preview, authority/session epoch revocation, dependent request/invitation/meeting cleanup, provider containment through S03.6/S03.8, historical closure through S05.4, lift/expiry non-resurrection, residual incidents, and independent security closure.
- **Risk:** One implementation run must modify enforcement, identity, matching, scheduling, provider, feedback, and operations modules. A local sanction commit can succeed while provider cleanup fails, making the Story difficult to size, retry, review, or roll forward safely.
- **Recommendation:** Split into:
  1. warning/sanction decision, preview, subject/version, epoch/session effect;
  2. domain cascade and historical-closure projection;
  3. external resource containment/residual incident and lift/expiry reconciliation.

  Define the first Story’s commit as authoritative and the latter Stories as idempotent, observable consequences with explicit failure states.

## Confirmed closure

- Privileged auth is now split into S01.4/S01.5/S01.6.
- S01.4 depends on the provider-neutral S01.3 contract.
- S03.2 depends on S01.5 before certifying recovery delivery.
- S07.5 explicitly depends on S05.2 and S05.3.
- The Story DAG contains no listed cycle or unknown Story reference.
- Cross-Epic rules define Story DAG authority, owned paths, schema/shared-contract ownership, migration predecessors, and forbidden overlap.

Individual Story Contract generation should wait until the three issues above are resolved and the affected branch/sizing lens is rechecked.
