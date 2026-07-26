# Matching and Invitation Concurrency — Final Decisions 72–74 Stop-Check

- Artifact: `_bmad-output/product-brief.md`
- Packet: `.geki/review/spec/product-brief.md-matching-invitation-concurrency.json`
- Packet verification: passed
- Scope: cooldown/opt-out and provisioning-recovery replacement-slot lead time only
- Result: no remaining high-confidence finding in the requested scope.

## Resolution evidence

- Rejection, true candidate non-response, group withdrawal after successful dispatch, and group counter-response timeout now create the same seven-day group–candidate dispatch cooldown.
- Pre-delivery and system-caused closures are excluded through recorded outcome provenance, avoiding an unfair cooldown when the candidate was never actually reached.
- Candidate opt-out is available from any received invitation for 30 days.
- Administrators may override only the system-authored seven-day cooldown with an audited reason. A candidate-authored opt-out can end early only through that candidate's authenticated consent.
- Cooldown and opt-out use canonical entity IDs, server-authoritative deadlines, and atomic dispatch guards, so duplicate requests cannot bypass them.
- A provisioning-recovery replacement slot must begin at least 12 hours after final mutual acceptance and still passes the normal consent, roster, sanction, conflict, capacity, reservation, and incident-deadline guards.

No additional affected-lens correction is warranted.
