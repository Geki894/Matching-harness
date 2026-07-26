# Drive-Link Review — Integrator Classification

- Artifact: `_bmad-output/product-brief.md`
- Review inputs:
  - `.geki/findings/product-brief-drive-links-product.md`
  - `.geki/findings/product-brief-drive-links-security.md`
- Integrator: primary Geki specification session

## Accepted and applied

- Rename verification to anonymous/public metadata verification; never claim content safety or guaranteed rendering.
- Anchor the 30-day accepted-candidate window to the final meeting/recovery-chain terminal event.
- Replace byte-oriented audit terminology with link-reference events.
- Reject native Google Docs with an export-to-`.docx`/`.pdf` instruction because the approved formats are binary `.doc`, `.docx`, and `.pdf`.
- Restrict synthetic evidence links to the isolated demo cohort/fixture manifest.
- Redact and rotate Drive API keys, canonical URLs, file IDs, and resource keys; audits use internal link IDs.
- Add authorization-first rate limiting, single-flight checks, caching/backoff, circuit breaking, and quota-headroom monitoring.

## Accepted from existing user intent

- The course accepts team-supplied public Drive proposal files rather than restricting proposals to a fixed fixture list; the UI states that only provider metadata and public accessibility are checked, not byte safety.

## Needs user decision

1. Whether a proposal metadata/version change after invitation dispatch requires candidate re-acknowledgement before acceptance.
2. Whether reporters may append a replacement evidence link when an optional link changes or becomes unavailable, while preserving the old reference.

## Deferred

- Strong content-openability proof, content scanning, confidential evidence storage, and institution-controlled Drive integration remain production Architecture/handoff gates.

## Rejected

- None.

## Residual risk

An anonymously readable Drive metadata record does not guarantee that every browser can render/download the content or that the bytes are safe. Public links remain transferable outside application authorization.
