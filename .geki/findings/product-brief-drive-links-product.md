# Independent Spec Review: Google Drive Link Product Model

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `52cea736f3c99223494c9cbf3d9de226a13e047b06fe05946d9c8cc984dcab04`
- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Lens: `product-domain`
- Packet verification at intake: passed on 2026-07-26
- Review scope: Google-Drive-link-only proposal/evidence model, anonymous verification, relationship visibility, 30-day lifecycle, and optional evidence semantics

## Finding 1: Anonymous metadata verification is treated as proof that users can open the file

- Severity: High
- Requirement: Distinguish public metadata visibility from successful anonymous content access.
- Evidence: Line 384 says anonymous `files.get` metadata success proves that the current link is externally readable. Lines 680–690 explicitly prohibit proxying/downloading file bytes and define verification from metadata only. Line 694 says the same check prevents administrators from discovering an evidence permission error only when they open a case. Metadata visibility does not itself demonstrate that the browser can render or download the content; file-level download restrictions, abuse/interstitial handling, resource-key behavior, or provider-side access policy may still block the user-facing open.
- Risk: The product can label a proposal or evidence link `valid`, dispatch an invitation, and later fail at the exact action the verification claims to guarantee. Evidence reviewers may believe content was verified when only metadata was visible.
- Confidence: High
- Recommendation: Rename the result to `metadata-public` unless anonymous content usability is separately proven. Persist relevant Drive capability/download-restriction metadata and add a controlled anonymous-browser acceptance check for demo fixtures, or explicitly present the check as best-effort and preserve an `open-failed` recovery state.
- Needs user decision: Yes — choose metadata-only best-effort verification or a stronger content-openability proof/integration.

## Finding 2: Proposal content can change behind the verified URL without invalidating the invitation

- Severity: High
- Requirement: Bind each candidate relationship and acceptance decision to an identifiable proposal version.
- Evidence: Line 386 acknowledges that the group may change or delete the Drive item and rechecks only anonymous accessibility before dispatch and on open. Lines 680–692 store URL components, display/type metadata, verification time/outcome, and disclosure records, but no `modifiedTime`, checksum, revision, or accepted metadata fingerprint. Line 388 shows a cumulative recipient ledger but does not identify which proposal version each recipient saw.
- Risk: A candidate can review version A, the group can replace or materially edit the Drive content under the same `fileId`, and the candidate can accept while the platform later displays version B as though it were the reviewed proposal. Disputes and disclosure audits cannot prove what content informed the decision.
- Confidence: High
- Recommendation: Snapshot available immutable/version metadata at invitation dispatch and every open, bind final acceptance to the latest acknowledged fingerprint, and make a detected change stale the invitation until the group and candidate acknowledge the new version. If mutable proposals are intentionally allowed, the UI and audit ledger must show every observed version and the version accepted.
- Needs user decision: Yes — decide whether proposal changes after invitation dispatch invalidate acceptance or remain allowed with explicit version acknowledgement.

## Finding 3: The 30-day visibility anchor is ambiguous across provisioning-replacement meetings

- Severity: High
- Requirement: Anchor accepted-candidate proposal access to the terminal meeting chain, not whichever meeting record is cancelled first.
- Evidence: Line 388 grants access until 30 days after the authoritative meeting end or cancellation. Lines 571–573 cancel an original meeting after provisioning failure while preserving the pairing and may create a replacement meeting. The brief does not say whether the original cancellation starts the 30-day clock, whether the replacement resets it, or which record is authoritative for access.
- Risk: A replacement meeting scheduled near the booking horizon can lose proposal access before it occurs, or different implementations can retain access for conflicting periods. The accepted candidate relationship is preserved, but its document entitlement is not.
- Confidence: High
- Recommendation: Model proposal visibility against the accepted pairing/recovery chain. When a replacement meeting is created, the original cancellation must not start the final access-expiry clock; the clock begins at the end or terminal cancellation of the last linked meeting. If recovery closes without replacement, use that terminal closure time.
- Needs user decision: No — this preserves the stated accepted-candidate 30-day intent through the existing pairing-preserving recovery model.

## Finding 4: Optional evidence has no later-unavailability, replacement, or retention semantics

- Severity: High
- Requirement: Define how a report and case behave when optional external evidence changes, becomes private, is deleted, or is replaced.
- Evidence: Line 694 verifies evidence links when they are supplied and states that evidence is optional. Line 783 makes evidence-link access least-privilege and audited, but neither passage requires revalidation on investigator view, records observed evidence versions, defines reporter/admin replacement rights, or states how long the application retains the URL/metadata. Lines 713 and 921 leave retention and evidence policy open.
- Risk: An administrator may base a finding on content that later changes, encounter unavailable evidence mid-case, or incorrectly treat missing optional evidence as invalidating the report. A replaced URL can also erase the provenance of what was originally submitted.
- Confidence: High
- Recommendation: Preserve every submitted evidence-link version as an append-only reference; revalidate before each authorized open; show `available`, `changed`, `private`, `deleted`, or `verification-unavailable`; and keep the report valid when optional evidence disappears. Define who may append a replacement, prohibit silent overwrite, and retain link metadata/disclosure history through the case and appeal retention period.
- Needs user decision: Yes — choose evidence-link retention duration and whether reporters may append replacements after submission.

## Finding 5: The audit contract still describes file-byte actions the application cannot perform

- Severity: Medium
- Requirement: Align audit events with link-record and external-open actions rather than managed-file operations.
- Evidence: Line 680 says the application never previews, downloads, scans, stores, or handles external bytes. Line 702 still requires proposal view, download, deletion, and administrative-access events. Line 708 likewise names evidence export, redaction, and deletion, even though line 783 stores only report text and external link references.
- Risk: Teams may implement misleading “downloaded” or “deleted” audit events when the application only issued/opened a URL or removed a reference. Investigators can overstate what the platform controlled, especially because deleting a link record does not delete the Drive file.
- Confidence: High
- Recommendation: Replace byte-oriented events with explicit link events such as `link-submitted`, `metadata-verified`, `verification-failed`, `link-open-issued`, `relationship-hidden`, `reference-appended`, and `reference-deleted`. Preserve separate report-text redaction/deletion events and state clearly that external content export/deletion is outside platform control.
- Needs user decision: No — this is a terminology and audit-boundary correction required by the approved link-only model.

## Finding 6: Supported Google host patterns conflict with the binary-only target-format rule

- Severity: Medium
- Requirement: State whether native Google Docs files are supported or rejected, and make link parsing/type feedback deterministic.
- Evidence: Lines 378–384 accept only `.doc`, `.docx`, and `.pdf` proposal targets. Lines 682–689 allow Google Drive/Docs host and path patterns while enforcing those MIME/types. A native Google Docs document normally presents a Google-native document type rather than one of the three binary target formats, but the brief does not say whether a `docs.google.com/document/...` URL is expected to pass, be exported, or be rejected.
- Risk: Leaders may reasonably submit a Google Docs link because the product advertises Google Drive/Docs patterns, then receive an unexplained type failure. Implementations may inconsistently allow native Docs, silently export them, or reject them.
- Confidence: High
- Recommendation: Either exclude native Google Docs URLs with a precise “upload/export as `.docx` or `.pdf` first” message, or explicitly support native document MIME types and define how anonymous viewing, version metadata, and audit work. Do not imply automatic export while the application is prohibited from fetching bytes.
- Needs user decision: Yes — decide whether native Google Docs is a supported proposal/evidence type.

## Review Summary

- Findings: 6
- High severity: 4
- Medium severity: 2
- Needs user decision: 4
- Residual risk: This product-domain review did not verify Google Drive API behavior, API-key restrictions, provider quotas, browser interoperability, or production evidence-policy compliance. Those remain Architecture/security validation gates after the domain rules are resolved.
