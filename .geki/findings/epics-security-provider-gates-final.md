# Epic/Story final affected-lens review — security and provider gates

- **Artifact:** `_bmad-output/epics/index.md`
- **Artifact SHA-256:** `7643c7ad93aa7cb1f3d70b93b27cc0f77ab36f276e70742bc16112e3340604e3`
- **Packet:** `.geki/review/spec/index.md-security-provider-gates-final.json`
- **Packet hash:** `77ddfa050f0896ccda26fb749e3389e9a9ef6621d59bc0050739ca9fc5d5735b`
- **Lens:** `security-provider-gates-final`
- **Overall result:** **FAIL — provider-gate closure passes, but 1 privileged-boundary finding remains**

## Individual contract results

| Contract | Result | Evidence |
|---|---|---|
| Degraded mail has an executable security/BOM path | **PASS** | S03.3 now completes against the fake provider without depending on `mail-pass`; S04.6 likewise has a fake-complete path. Therefore S03.7→S03.8→S07.4 can run after either S03.2 outcome. S07.7 explicitly accepts `mail-pass|mail-failed-degraded` and all typed Calendar outcomes, and requires the degraded branch to run fake provider/security rehearsal. |
| Live mail arm remains protected | **PASS** | S03.3 and S04.6 both state that live egress may arm only when GATE-MAIL-01=`mail-pass`; S01.9 owns exact arm/disarm authority and negative email/Calendar egress tests. No degraded outcome is declared sufficient for live mail. |
| `bom-pass` and deployment remain protected | **PASS** | S07.7 permits `mail-failed-degraded` to produce only `bom-degraded`, while `bom-pass` requires `mail-pass`, a proved Calendar/resource branch, free-budget reserve, and cleanup PASS. S07.8 accepts only GATE-BOM-01=`bom-pass` and additionally requires real mail smoke. |
| Privileged Story split preserves one role-grant/trust-root boundary | **FAIL** | S01.4 and S01.6 overlap on Owner/Admin invitation activation versus role grant without declaring which Story owns issuance, consumption, and the atomic authority transition. See ESG-FINAL-01. |

## ESG-FINAL-01 — Privileged invitation activation overlaps the trust-root role-grant boundary

- **Severity:** High
- **Requirement:** Exactly one Story must own the privileged authority transition from no role/pending invitation to active Admin or Owner, including who may issue/cancel/resend the invitation, required step-up, exact target/role/version binding, atomic role assignment, epoch/session effects, and audit.
- **Evidence:** S01.4 is titled “Privileged invitation, activation” and says Admin/Owner are invited and activated; its acceptance covers exact identity, expiry/replay/concurrent claim, and first-login activation. S01.6 separately owns the Owner/Admin trust-root lifecycle, including Admin revoke, Owner grant/transfer, the last-Owner invariant, step-up for role changes, session/epoch revocation, and capability audit. S01.6 depends on S01.4, but neither Story says S01.4 is claim-only, who creates the pending invitation, or whether consuming an Owner invitation performs the Owner grant under S01.6's serialized trust-root transaction.
- **Risk:** Parallel implementations can create two authority-grant paths: an invitation-consumption path in S01.4 and a role-management path in S01.6. The former may bypass the exact change-set step-up, Owner concurrency lock, epoch/session rules, or shared audit contract. The overlap also makes `owned_paths`, schema ownership, and negative-test responsibility ambiguous at readiness/module sync.
- **Recommendation:** Make the split binding. Limit S01.4 to password/TOTP mechanics and claim/activation of a versioned pending capability; it must not create or finalize privileged authority independently. Assign invitation issue/cancel/resend and the atomic pending-capability→role transition to S01.6, with issuer authorization, step-up, target email, intended role, expiry/version/change hash, last-Owner/global lock where relevant, session/epoch changes, and audit in one transaction. Alternatively, move the whole Admin/Owner invitation lifecycle into S01.6 and keep S01.4 login-only. Add negative tests proving no S01.4 endpoint can self-invite, alter the invited role, or activate authority without the S01.6 trust-root command.
- **User decision required:** No.
- **Confidence:** High

The three provider-gate PASS results are contract-level judgments. Live provider accounts and free-tier capacity must still satisfy their executable gates.
