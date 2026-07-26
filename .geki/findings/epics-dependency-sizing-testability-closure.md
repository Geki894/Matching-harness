# Epic/Story closure review — dependency, sizing, testability

- Packet: `.geki/review/spec/index.md-dependency-sizing-testability-closure.json`
- Artifact: `_bmad-output/epics/index.md`
- Lens: `dependency-sizing-testability-closure`
- Packet verified before and after review: valid
- Decision for proceeding to individual Story Contracts: **FAIL**

The revised Story DAG has no direct cycle in the listed dependencies, and EP-DS-02 through EP-DS-06 plus EP-DS-08 are materially closed. Three major issues remain.

## EP-C-01 — Privileged recovery still bypasses the provider-neutral mail dependency

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Prior finding:** `EP-DS-01` only partially closed.
- **Requirement:** The local provider-neutral mailbox flow must precede every auth/recovery Story, and the live-mail gate must depend on every flow it claims to certify.
- **Evidence:** S01.3 owns the signed Hook/reservation interface and local fake/Mailpit adapter. S01.4 implements forgot-password mailbox proof but depends only on S01.2, not S01.3. Conversely, S03.2 requires “OTP/recovery delivery evidence” but depends on S03.1, S01.3, and S01.6—not S01.4.
- **Risk:** S01.4 can implement a second mail path or have no executable local mailbox path. S03.2 can claim recovery delivery certification before the recovery flow/template exists.
- **Recommendation:** Make S01.4 depend on S01.3 and explicitly reuse its reservation/Hook adapter. Make S03.2 depend on S01.4 if it certifies Admin recovery mail; alternatively remove recovery certification from S03.2 and add a later explicit privileged-live-mail integration Story. Keep the chain acyclic: `S01.3 → S01.4 → S03.2`.

## EP-C-02 — S01.4 remains too large for one autonomous Story Contract

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Prior finding:** `EP-DS-07` partially closed.
- **Requirement:** One Story must have one bounded authority/state machine and an independently demonstrable outcome.
- **Evidence:** S01.4 still combines first Owner bootstrap, Admin invite/activation, password + TOTP login, recovery-code issuance, forgot-password recovery, factor replacement, Admin revoke, Owner grant/transfer, sole-Owner replacement, session timeouts, step-up exact-change binding, session/epoch revocation, and concurrent capability tests.
- **Risk:** Its contract will span several trust roots and state machines, making sizing, review, rollback, parallel ownership, and failure isolation unsafe.
- **Recommendation:** Split at least into:
  1. Admin activation/login/TOTP/session/step-up;
  2. password/TOTP/recovery-code recovery;
  3. Owner bootstrap, Admin lifecycle, Owner grant/transfer, and sole-Owner recovery.

  Give each Story exact shared-contract and migration predecessors.

## EP-C-03 — Accessibility/visual closure does not depend on all exception screens it claims to close

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Prior finding:** `EP-DS-08` mostly closed, but an exact dependency gap remains.
- **Requirement:** A closure Story must depend on every upstream screen/journey included in its acceptance scope.
- **Evidence:** S07.5 says it applies the full EXPERIENCE/DESIGN contract to “core và exception journeys.” Its dependencies reach enforcement screens through S06.4, but they do not include S05.2 (contradictory outcome/Admin resolution) or S05.3 (private/shared notes and correction UI). Neither is a transitive dependency of the listed S07.5 prerequisites.
- **Risk:** S07.5 can pass before dispute and note screens exist, leaving those in-scope exception journeys outside NVDA, zoom, long-copy, permission, and visual regression closure.
- **Recommendation:** Add S05.2 and S05.3 explicitly to S07.5, or split S07.5 into named journey batches with exact upstream Story IDs and make final deployment depend on every required batch.

## Prior finding closure status

| Prior finding | Status |
|---|---|
| `EP-DS-01` Email/auth circular dependency | **Partial** — local/live split exists, but privileged recovery dependency is still incomplete. |
| `EP-DS-02` Central Calendar failure blocks fallback | Closed with typed gate outcomes and branch-consuming S03.5. |
| `EP-DS-03` Professional import bypass | Closed by S04.4 dependencies on S04.1/S04.2. |
| `EP-DS-04` Roster/transfer live mail dependency | Closed by domain-only S04.3 and live integration S04.6. |
| `EP-DS-05` Epic graph over-serializes | Closed: Story DAG is explicitly authoritative; Epic graph is milestone-only. |
| `EP-DS-06` Parallel ownership absent | Closed by `owned_paths`, schema/shared-contract/migration/overlap rules. |
| `EP-DS-07` Oversized Stories | **Partial** — cited provider/QA Stories were split, but S01.4 remains materially oversized. |
| `EP-DS-08` Wildcard E07 dependencies | **Partial** — wildcard dependencies were replaced, but S07.5 still omits two exception-screen predecessors. |

Individual Story Contract generation should wait until the three items above are corrected and the Story DAG is rechecked.
