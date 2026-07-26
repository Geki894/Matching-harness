# EXPERIENCE recheck — UX flow

- Packet: `.geki/review/spec/EXPERIENCE.md-ux-flow-recheck.json`
- Artifact: `_bmad-output/EXPERIENCE.md`
- Lens: `ux-flow-recheck`
- Packet verified before and after review: valid
- Review basis: artifact content referenced by the packet only
- Result: **REVISE**

## Closure summary

| Original finding | Recheck |
|---|---|
| `EXP-01` — Privileged auth/recovery absent | Partially closed; activation, sign-in, step-up, lost-TOTP, and sole-Owner recovery are present, but forgot-password proof/screens remain undefined. |
| `EXP-02` — Ordinary OTP states absent | Closed by Section 3.4. |
| `EXP-03` — Matching exception journeys absent | Mostly closed by L-03a, P-02a, and A-04a; one cooldown contradiction remains below. |
| `EXP-04` — Cancellation/mode change asymmetric | Closed by L-05a and P-04. |
| `EXP-05` — Timeline visibility too broad | Closed by Section 7.1. |
| `EXP-06` — Draft preservation undefined | Closed by Sections 3.3 and 3.6. |
| `EXP-07` — Roster-recipient experience absent | Closed by Sections 7.1 and 9. |
| `EXP-08` — Acceptance coverage absent | Closed by acceptance journeys 9–18. |

## EXP-R01 — Forgot-password UX still delegates its core proof and state sequence to an unspecified configuration

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The Experience artifact must state the exact user-visible proof sequence and failure/recovery states for an Admin who forgot the password.
- **Evidence:** Section 3.5 specifies activation, sign-in, step-up, lost TOTP, and sole-Owner recovery in steps. In contrast, “Quên password” only says to use “quy trình khôi phục đã cấu hình,” followed by session revocation. It does not identify the mailbox/factor screens, what happens when the second factor is unavailable, or the terminal support path.
- **Risk:** Different Stories can implement incompatible recovery paths, create a circular dependency between forgotten password and unavailable TOTP, or provide no safe next action after a factor failure.
- **Recommendation:** Replace the reference with explicit branches: mailbox proof, second-factor/recovery-code proof, new-password entry, confirmation, session revocation, and return to Admin login. Define invalid/expired/throttled states and route loss of all factors to the bounded sole-Owner/operator or support path without granting authority.

## EXP-R02 — Expired invitation permits immediate reselection while cooldown is simultaneously non-actionable

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** The candidate card after invitation expiry must have one deterministic action state.
- **Evidence:** L-03a says an expired invitation returns the request to candidate selection and the previous candidate “vẫn có thể xuất hiện để nhóm tự né hoặc chọn với slot khác.” The immediately preceding cooldown/opt-out rule says such a card is non-actionable and only shows “Hiện chưa thể nhận lời mời này.”
- **Risk:** The UI can allow a dispatch that the server rejects, or present a disabled candidate as selectable. This also obscures when a changed slot is sufficient versus when the cooldown itself must expire.
- **Recommendation:** Keep the previous candidate visible for transparency but disabled while the same-pair cooldown is active, with an absolute eligibility time and safe explanation. Only after cooldown expiry should `Chọn người này` return; changing slots alone must not bypass cooldown unless an explicit policy says so.

## EXP-R03 — Post-sanction appeal access and the “Yêu cầu bổ sung” state are not defined

- **Severity:** High
- **Confidence:** High
- **Needs user decision:** No
- **Requirement:** A user eligible to appeal after a sanction ends/lifts must retain a clear access path, and every non-terminal appeal action must state its resulting state and editable fields.
- **Evidence:** P-05 places appeal inside “Sanctioned context,” yet allows filing until 30 days after the sanction ends/lifts, when that context is no longer sanctioned. The listed “Kết quả” also includes `Yêu cầu bổ sung`, but the artifact does not say whether this is terminal, returns to draft/submitted, pauses the Admin SLO, who may edit, or what the next deadline is.
- **Risk:** The appeal CTA can disappear while the user is still eligible, and an Admin request for more information can create an indefinite or mutually locked record.
- **Recommendation:** Add sanction/appeal history as an accessible destination from the normal restored context for the full eligibility window. Model `Yêu cầu bổ sung` as an explicit non-terminal state with visible requester/reason, allowed appellant fields, response deadline, SLO treatment, resubmission action, and fallback if no response; reserve the listed terminal outcomes for actual decisions.
