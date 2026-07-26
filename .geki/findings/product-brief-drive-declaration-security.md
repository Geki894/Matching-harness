# Independent Spec Review: Drive Declaration Security

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `3925527c65da0a645c4e603bf07afffc7dcddcbd1c2252d466d5c1769f413516`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `b558b3f420688cbd09ce80bef97012388155df0d61a99c611645bbedb06ec6a7`
- Scope: residual API/verification claims, unsafe URL handling, access-bearing URL leakage, immutable-proposal trust limits, and optional evidence-link semantics after Drive API removal
- Result: 5 concrete findings (3 high, 2 medium)

## F-01 — Candidate review still labels the unverified proposal link as “verified”

- Severity: High
- Requirement: No UI, domain field, acceptance criterion, or copy may describe a Drive proposal as verified after technical verification was removed.
- Evidence: Lines 384, 688, 866, 876, 962, 965, and 968 explicitly say the platform validates URL shape only and has not verified permission, type, bytes, safety, content, or availability. However, the candidate review list at line 419 still promises a “Verified external proposal link.”
- Risk: Candidates can reasonably interpret the platform as having checked sharing, file type, or safety and open a malicious, private, unavailable, or misdeclared target under false assurance. Implementers may also preserve a stale `verified` badge/status even though the current design has no verification operation.
- Recommendation: Replace line 419 and every corresponding UI/API term with `declared external proposal link` or `syntactically accepted Drive link`. Add an acceptance test that no proposal/evidence state or copy uses `verified`, `safe`, or `validated file` except for the leader's recorded acknowledgement and URL-shape result.
- User decision required: No — this is a direct contradiction with the approved declaration-only model.
- Confidence: High

## F-02 — “Strict URL-shape validation” lacks a browser-safe canonical-origin contract

- Severity: High
- Requirement: A stored external URL must be parsed and normalized into one exact supported Drive file-link form before the application will present it to another user.
- Evidence: Lines 684–685 require an allowlist of Google Drive/Docs host/path patterns and strict syntactic validation without fetching. They do not state exact HTTPS origins, canonical host comparison, treatment of user-info, custom ports, encoded separators, Unicode/punycode hostnames, unrecognized query/fragment parameters, or Google-hosted redirect paths. The application later issues an authorized external open (line 701).
- Risk: A naive prefix/substring validator can accept a Drive-looking phishing URL such as one with a trusted hostname in user-info or an attacker-controlled suffix. An overly broad Google-host/path allowlist can accept a redirect endpoint rather than a file endpoint. The platform would then deliver the malicious destination to a candidate under relationship-scoped UI.
- Recommendation: Define the accepted grammar using a standards URL parser: HTTPS only; exact canonical origins; no user-info or non-default port; only enumerated Drive file path templates; bounded file/resource identifiers; reject encoded path ambiguity, redirect endpoints, and unknown access-bearing parameters; discard nonessential fragments/query values. External opens should use a new browsing context with `noopener`, `noreferrer`, and a no-referrer policy. Test a corpus of suffix, user-info, encoding, port, Unicode, and redirect bypasses.
- User decision required: No — these are acceptance criteria for the already selected strict-syntax boundary.
- Confidence: High

## F-03 — “Immutable proposal version” remains a policy assertion with no observable version

- Severity: Medium
- Requirement: The domain and audit model must distinguish an immutable stored link/acknowledgement from mutable external Drive content.
- Evidence: Line 386 says the proposal link and “declared proposal version” are immutable after dispatch and says the leader may not change proposal content. The platform stores no bytes, version, checksum, or provider metadata (lines 384 and 680) and cannot detect a change behind the same URL. Line 388 later calls this a “trust-based immutability rule,” but the only candidate incident defined at line 386 is `proposal-link-inaccessible`, not content-changed or declaration-breached.
- Risk: Audit and disclosure history can imply that every candidate saw one immutable proposal even when the group replaced the bytes behind the same Drive URL. A candidate who notices changed content has no typed way to report it, and later matching or enforcement decisions cannot identify which external content version was used.
- Recommendation: Name the stored fact `proposal_immutability_acknowledged` rather than an immutable proposal version. UI and audit should state that the link is fixed but content continuity is leader-attested and unverified. Add a candidate `proposal-content-changed-or-misdeclared` report outcome that freezes further invitation dispatch for administrator review without pretending the system can prove the change.
- User decision required: Yes — decide whether a candidate report pauses only new dispatches or also the current invitation; the terminology correction itself requires no decision.
- Confidence: High

## F-04 — Synthetic-only evidence relies on acknowledgement rather than an environment gate

- Severity: High
- Requirement: The transferable `Anyone with the link` evidence feature must be unavailable outside the isolated synthetic course cohort and must not accept arbitrary real evidence in that cohort by default.
- Evidence: Lines 693 and 782 require a UI acknowledgement/warning that evidence is synthetic and transferable, and production mode disables the field. Known Risk line 858 says the course uses only synthetic proposal/evidence data. No fixture allowlist, cohort-bound evidence-link capability, or deployment policy prevents a course user from pasting a real confidential Drive URL after checking the acknowledgement.
- Risk: A reporter can expose personal or allegation data through a publicly transferable Drive link. The platform cannot inspect the content, cannot verify that it is synthetic, and cannot revoke copied access. Warning text records intent but does not enforce the stated security boundary.
- Recommendation: Grant the evidence-link capability only to the isolated demo cohort and restrict link targets to a deployment-owned fixture allowlist or pre-registered synthetic link references. Keep arbitrary evidence-link entry disabled even in course mode unless an operator explicitly registers the synthetic fixture. Production/university mode must continue to deny the capability until the restricted evidence channel exists.
- User decision required: Yes — approve fixture-only evidence links or explicitly accept the risk of arbitrary attested links; fixture-only is recommended.
- Confidence: High

## F-05 — Enforcement decisions are not bound to contemporaneous evidence-link observation

- Severity: Medium
- Requirement: If an administrator relies on an optional external link for a finding or sanction, the decision must record the link reference's observed status and time and acknowledge that content was not preserved or verified.
- Evidence: Line 691 makes report text authoritative, preserves append-only link references, and permits investigators to record observed status when a link changes, becomes private, or is deleted. Lines 707 and 782 audit evidence-link status/open events. The decision contract does not require a finding/rationale to identify which link reference was opened, its status at decision time, or that the external bytes were mutable and unpreserved.
- Risk: A sanction can cite evidence that was already inaccessible, changed after review, or replaced by a later append-only link without a reconstructable decision-time relationship. An appeal reviewer sees the link history but cannot determine which external material the original administrator actually relied on.
- Recommendation: Require each evidence-reliant finding to reference immutable `document_link_id` values plus `observed_at`, observer, safe availability status, and an explicit `external_content_not_preserved_or_verified` flag. An unavailable/unopened link may remain attached to the report but cannot be represented as reviewed evidence. Decision rationale must remain intelligible from preserved report text and recorded observations if the link later disappears.
- User decision required: No — this supplies provenance for the existing optional, mutable-link model without making evidence links mandatory.
- Confidence: High

## Bounded review conclusion

Removing Drive API calls eliminates the prior API-key, Drive-quota, metadata-verification, and server-side URL-fetch paths. Lines 693 and 712 now provide a concrete general redaction boundary for access-bearing URLs. This bounded conclusion does not assert zero external-link risk beyond the findings above.
