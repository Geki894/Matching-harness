# Independent Spec Review: Google Drive Links Security

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `52cea736f3c99223494c9cbf3d9de226a13e047b06fe05946d9c8cc984dcab04`
- Review packet: `.geki/review/spec/product-brief.md-feasibility-security.json`
- Packet hash: `ff4b0d9a73f2f1e87c3c92871d494af592bb36779f34aaa66750687890cb7387`
- Scope: anonymous Drive API verification, `resourceKey`, SSRF, revocation/recheck, metadata-only MIME claims, public synthetic evidence, quota, and secret restrictions
- Result: 5 concrete findings (4 high, 1 medium)

## F-01 — Drive metadata cannot enforce the claimed file format without reading bytes

- Severity: High
- Requirement: The course brief must distinguish provider-declared metadata filtering from actual file-format or content validation.
- Evidence: Line 384 says the backend receives no proposal bytes and accepts the item when Drive metadata describes an allowed `.doc`, `.docx`, or `.pdf` file. Line 689 calls this “MIME/type enforcement,” while lines 680 and 877 explicitly say the application never downloads or scans bytes.
- Risk: A Drive item can present an allowed filename/MIME claim while its bytes are malformed, exploit-bearing, or otherwise not a safe instance of that format. Candidates and administrators may interpret the product's “verified” label as content or format assurance and open the file based on a guarantee the backend never established.
- Recommendation: Rename the result to `provider-metadata-type-allowed` and state in UI/API contracts that it does not validate bytes or safety. The course environment should restrict proposal/evidence links to pre-approved synthetic fixture file IDs or a controlled fixture manifest. Any non-synthetic deployment must use a restricted document gateway that retrieves, signature-validates, quarantines, and scans bytes before presenting a verified/safe claim.
- User decision required: Yes — decide whether the course accepts arbitrary public Drive files with an explicit metadata-only warning or restricts links to approved synthetic fixtures; fixture-only is safer.
- Confidence: High

## F-02 — Rechecking access does not detect same-file content replacement

- Severity: High
- Requirement: Proposal and evidence records must detect and preserve provenance when the external file changes after submission or disclosure.
- Evidence: Lines 384–386 recheck anonymous accessibility and allowed metadata before dispatch and on open. Line 680 stores verified display/type metadata and `last_verified_at`, but does not bind the record to a provider version, modification marker, size, or checksum. Evidence links use the same mechanism (line 694), while enforcement records otherwise preserve immutable allegations and evidence references.
- Risk: A group can disclose one proposal to a candidate and later replace the bytes behind the same Drive `fileId` while keeping the same public permission and MIME. A reporter can likewise change synthetic evidence after an administrator has reviewed it. Every subsequent recheck still succeeds, and the audit cannot prove which content version a recipient or decision-maker saw.
- Recommendation: At initial verification store the provider's immutable/version metadata available for the binary item, including modification/version marker, size, and checksum where supplied. Revalidation must compare that evidence. A change creates a new versioned disclosure/evidence record, invalidates prior approval for new viewers, and visibly preserves which version each recipient opened. If stable version evidence is unavailable, label the link mutable and prohibit its use as adjudicative evidence.
- User decision required: Yes — decide whether proposal updates after first invitation are prohibited or become explicit new disclosure versions; enforcement evidence should be immutable once submitted.
- Confidence: High

## F-03 — Synthetic-only public evidence is not technically enforced

- Severity: High
- Requirement: The course environment must prevent real or confidential evidence from entering the `Anyone with the link` workflow.
- Evidence: Lines 694, 783, 859, and 965 state that public evidence links are synthetic-demo behavior, label them as transferable/unsuitable for confidential evidence, and defer a restricted channel to production handoff. The current controls verify only anonymous readability and metadata; no demo-cohort gate, fixture allowlist, reporter acknowledgement with enforcement, or administrator precheck prevents a user from submitting a real public Drive file.
- Risk: A reporter can accidentally or deliberately publish confidential allegations or personal data through an `Anyone with the link` URL. Once submitted, the URL is transferable outside application authorization, and neither hiding the record nor revoking application access can contain disclosure.
- Recommendation: Enable evidence links only for the isolated synthetic demo cohort and restrict accepted `fileId` values to deployment-approved synthetic fixtures. Deny evidence-link fields in any other cohort/environment. Display the synthetic label before entry, but do not rely on warning text as the control. Production/university mode must keep the field disabled until the institution-controlled evidence channel is configured.
- User decision required: No — this enforces the synthetic-only boundary already selected.
- Confidence: High

## F-04 — API key and `resourceKey` redaction/rotation are absent from the secret contract

- Severity: High
- Requirement: Drive verification credentials and access-bearing URL components must be excluded from logs, traces, errors, analytics, and general audit records, with an explicit restriction and rotation policy.
- Evidence: Line 687 requires a restricted API key stored in deployment secrets, but does not define API/service restrictions, rotation, or incident revocation. The backend request uses the key and optional `resourceKey` (lines 384–385). The audit-redaction list at line 713 covers OAuth credentials and signed file URLs but does not name the Drive API key, canonical Drive URL, file ID, or `resourceKey`.
- Risk: HTTP-client, proxy, exception, or tracing logs can capture the full upstream request containing the API key and resource key. A leaked API key can consume the project's zero-cost quota; a leaked canonical Drive URL/resource key can bypass the application's relationship-scoped visibility for a public link.
- Recommendation: Extend the secret contract to the Drive API key and `resourceKey`. Restrict the key to the exact Drive API and intended backend deployment where the platform supports it, never return it to clients, redact it and access-bearing URL components before logging, and define rotation/revocation ownership. General audit should store a stable internal document-link ID and safe outcome codes rather than raw canonical URL components.
- User decision required: No — this is necessary for the existing deployment-secret and relationship-scoped-access requirements.
- Confidence: High

## F-05 — Revalidation-on-every-open lacks quota-abuse controls

- Severity: Medium
- Requirement: Anonymous verification must remain available under the zero-cost quota when users repeatedly submit or open links.
- Evidence: Line 692 requires a Drive API revalidation before dispatch and on every authorized open. Line 691 specifies bounded retry/backoff and quota observability, and line 384 returns `verification-unavailable` on provider/quota failure. It does not define per-actor/per-link rate limits, request coalescing, negative-result backoff, or a circuit breaker.
- Risk: A compromised or abusive authorized account can repeatedly open or submit links and exhaust the shared API-key quota. Once exhausted, all proposal dispatch/open and evidence review becomes `verification-unavailable`; the zero-cost constraint leaves no paid quota fallback.
- Recommendation: Add per-account and per-link verification limits, single-flight coalescing for concurrent checks, bounded negative-result caching/backoff, a global circuit breaker, and operator-visible quota headroom. Authorization must be checked before consuming Drive quota. Retain fail-closed link opening when freshness cannot be established, but provide a deterministic retry-after time rather than allowing clients to hammer the provider.
- User decision required: No — these controls implement the existing bounded-quota requirement.
- Confidence: High

## Bounded review conclusion

The fixed backend `files.get` destination, strict ID/key parsing, and refusal to fetch submitted URLs directly leave no concrete SSRF finding in this scope. The explicit disclosure that application hiding cannot revoke a copied Drive URL also avoids a false revocation guarantee. This bounded conclusion does not assert that external-link handling has zero risk beyond the findings above.
