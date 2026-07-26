# Independent Spec Review: Drive Declaration Product Model

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `3925527c65da0a645c4e603bf07afffc7dcddcbd1c2252d466d5c1769f413516`
- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Lens: `product-domain`
- Packet verification at intake: passed on 2026-07-26
- Review scope: mandatory leader acknowledgement, proposal immutability after first dispatch, inaccessible-link reporting, and optional append-only evidence replacement

## Finding 1: The declaration-only proposal is still described as verified and versioned

- Severity: High
- Requirement: Use domain terms and stored fields that reflect a leader declaration rather than technical verification or an identifiable file version.
- Evidence: Line 384 says the application validates only URL shape and that the leader acknowledgement is not proof of permission, type, content, safety, or availability. Line 680 says the application stores the protected link reference, acknowledgement/time, visibility, status, and audit records. Nevertheless, line 386 makes the “declared proposal version” immutable without defining or storing a version identifier, and line 419 still presents a “Verified external proposal link” to the candidate.
- Risk: Acceptance tests and UI can incorrectly claim the proposal was verified or bind actions to a version the system cannot identify. Audit and dispute handling may imply stronger evidence than the platform possesses.
- Confidence: High
- Recommendation: Rename the candidate field to `declared external proposal link` and replace “declared proposal version” with an immutable `proposal_declaration_id` containing the canonical link, leader acknowledgements, actor, and dispatch timestamp. State explicitly that content version is not observed or verified.
- Needs user decision: No — this aligns terminology and data with the approved declaration-only model.

## Finding 2: The inaccessible-link remedy is invalid after candidate acceptance

- Severity: High
- Requirement: Define a valid response when the accepted candidate loses proposal access during the meeting and 30-day post-terminal visibility period.
- Evidence: Line 386 says that if sharing cannot be restored on the same item, the group must withdraw the request and create a new one. Line 451 requires cancellation rather than request withdrawal after final slot acceptance. Line 388 promises the accepted mentor/investor in-application link access until 30 days after the terminal meeting/recovery outcome.
- Risk: Once a meeting exists, the only specified repair action is prohibited. The accepted candidate may lose promised proposal access, while the group cannot replace the immutable link and cannot withdraw the request.
- Confidence: High
- Recommendation: Split inaccessible-link handling by relationship phase. Before acceptance, withdrawal/recreation remains valid. After acceptance, record `accepted-proposal-unavailable`, notify both sides, preserve the meeting, and expose support/escalation; either permit a separately acknowledged append-only replacement reference for the accepted pairing or explicitly state that the 30-day entitlement is best-effort and cannot be repaired.
- Needs user decision: Yes — decide whether an accepted pairing may receive an append-only replacement proposal reference or only an unavailable-status disclosure.

## Finding 3: Inaccessible-link time is not classified for expiry, reliability, or cooldown

- Severity: High
- Requirement: Define the terminal outcome and metrics when a proposal is inaccessible for part or all of the unchanged 36-hour invitation window.
- Evidence: Line 386 says an inaccessible-link report does not pause the invitation deadline. Line 435 counts candidate response reliability only when the invitation remained actionable for the complete response window. Lines 408–413 apply a seven-day group–candidate cooldown after true candidate non-response or group withdrawal, but do not classify an expiry caused by an inaccessible proposal.
- Risk: The candidate can be recorded as a true non-responder despite never receiving a complete actionable review window, affecting reliability and cooldown. Alternatively, implementations may exclude reliability but still apply inconsistent cooldown or dashboard provenance.
- Confidence: High
- Recommendation: Persist an invitation-level `proposal-inaccessible` interval. If accessibility is not restored with a full actionable window remaining, expire or withdraw with a group-caused `proposal-unavailable` outcome, exclude it from candidate reliability and true-non-response counts, and define one consistent cooldown provenance. If restored, show the candidate the unchanged remaining deadline and keep the invitation excluded from “complete actionable window” metrics.
- Needs user decision: No — this follows the existing complete-actionable-window reliability rule.

## Finding 4: Candidates can report only inaccessibility, not a false declaration or changed content

- Severity: Medium
- Requirement: Provide candidate-visible problem outcomes for every property the leader declares but the application does not verify.
- Evidence: Line 384 requires the leader to declare allowed format, public-view permission, and content immutability, while explicitly disclaiming technical proof. Lines 386 and 689 provide only `proposal-link-inaccessible`. A link can open but target the wrong format, unexpected content, a changed proposal, or content the candidate reasonably considers unsafe.
- Risk: A candidate must misuse rejection reasons or contact support outside the defined workflow. The product cannot distinguish ordinary lack of interest from a broken or violated proposal declaration, and repeated leader declaration failures remain invisible.
- Confidence: High
- Recommendation: Generalize the action to `proposal-link-problem` with at least `inaccessible`, `wrong-format`, `content-changed`, and `unsafe-or-unexpected` reasons. Keep these reports non-punitive by default, notify the leader, and expose aggregate provenance to authorized admin support without treating candidate rejection as a reliability signal.
- Needs user decision: No — this completes the acknowledged trust-based failure model without changing proposal immutability.

## Finding 5: Evidence replacement skips pre-case triage and can alter the record during appeal without a review rule

- Severity: High
- Requirement: Define who may append evidence in each report/case/appeal state and how new evidence affects an existing finding or appeal.
- Evidence: Line 691 permits the reporter to append a replacement only while a case or appeal is open. A `PolicyReport` exists independently before an administrator opens a case at lines 760–763, so a broken link cannot be replaced during report triage. During an appeal, the same rule allows the original reporter to add evidence after a finding or sanction, but lines 766–767 require explicit reassessment only when a referenced meeting outcome changes, not when new adverse evidence is appended.
- Risk: A report may be triaged or dismissed using an unavailable link that the reporter cannot replace. Later, an appeal can acquire new adverse evidence without guaranteed notice to the appellant, investigator acknowledgement, or a separate amended allegation/finding.
- Confidence: High
- Recommendation: Permit append-only replacements while the report is `submitted` or under triage. After a finding, any newly appended adverse evidence must notify the appellant, be marked post-decision, and require explicit administrator acknowledgement and reassessment; evidence that could strengthen the sanction must follow the existing new/amended-allegation rule rather than silently altering the appealed record.
- Needs user decision: Yes — decide whether reporters may append evidence throughout triage and whether post-decision additions are considered in the current appeal or only a new/amended allegation.

## Review Summary

- Findings: 5
- High severity: 4
- Medium severity: 1
- Needs user decision: 2
- Residual risk: This product-domain pass did not verify Google Drive behavior, inspect external content, define production evidence policy, or assess implementation security. Those remain separate Architecture/security gates.
