# Independent Spec Review: Meeting Mode Lifecycle

- Artifact: `_bmad-output/product-brief.md`
- Artifact SHA-256: `3e98686642e4385ddcab0bb20c738acc9dee0368dcff53aa3e197cfa77bfe333`
- Review packet: `.geki/review/spec/product-brief.md-meeting-mode-lifecycle.json`
- Packet hash: `d49aea3c8d0d3e265e11b9c7111c56c60af3f081913d4d5cf4d253a84f3597f3`
- Scope: unilateral mentor/investor mode selection and change, supported modes, cancellation, late administrator changes, provisioning recovery, resource swaps, notifications, and `confirmed` semantics
- Result: 6 concrete findings (5 high, 1 medium)

## F-01 — Mode validation is not bound to the accepted slot-version

- Severity: High
- Requirement: Initial selection and every later mode change must choose from the intersection of the request's supported modes and the accepted immutable slot-version's supported modes.
- Evidence: Administrators configure whether each slot-version supports online, in-person, or both (line 349), and offered slots must satisfy the request's meeting-mode constraints (line 360). After acceptance, however, the mentor/investor selects only from the modes “the group declared support for” (lines 461–466). The ordinary and administrator mode-change rule at line 468 does not revalidate either the request-supported set or the slot-version-supported set.
- Risk: A group that supports both modes can offer an online-only slot, after which the mentor/investor selects in-person even though that exact slot cannot support it. An administrator can likewise move a meeting to a mode outside the immutable request/slot contract, forcing logistics the group never offered or creating a predictable provisioning failure.
- Recommendation: Snapshot `allowed_modes = request_supported_modes ∩ accepted_slot_version_supported_modes` when the slot is accepted. Initial selection, ordinary changes, late administrator changes, and recovery choices must compare-and-set against that same non-empty snapshot. An operational incident never authorizes a mode outside it; if no allowed replacement remains, use cancellation/rescheduling rather than a silent override.
- User decision required: No — this implements the existing supported-mode and immutable-slot requirements.
- Confidence: High

## F-02 — Final slot acceptance can leave a meeting waiting indefinitely for its first mode

- Severity: High
- Requirement: The action that makes a slot final must also establish a mode or enter a bounded, explicit mode-selection state that cannot overrun provisioning deadlines.
- Evidence: A meeting does not exist until an exact slot is mutually accepted (line 426), while mode selection happens only afterward (line 461). The proposed Meeting states contain `provisioning`, `confirmed`, and `provisioning-failed` but no `awaiting-mode-selection` state or mode-selection deadline (lines 529–546). Counter-proposed slots can begin only 12 hours after the group's response deadline in the tightest valid case (lines 423–426), leaving no guaranteed time for a later mode choice before the 12-hour change cutoff or six-hour recovery boundary.
- Risk: A group can accept the candidate's counter-proposed slot, reserve both parties' time, and then wait indefinitely for the mentor/investor to choose a mode. The meeting may reach the 12-hour lock or six-hour recovery deadline without ever having a resource, while neither expiry nor responsibility is defined.
- Recommendation: Make the mentor/investor's unilateral mode choice part of the action that finalizes the appointment: candidate acceptance of a group-offered slot includes mode, and a counter-proposal carries the candidate's selected mode before the group accepts the slot. If a separate step is retained, add a versioned `awaiting-mode-selection` state with a server deadline, expiry/cleanup behavior, and lead-time rule that guarantees enough time for provisioning and recovery.
- User decision required: Yes — choose atomic mode selection with final acceptance or define the separate mode-selection window and timeout outcome.
- Confidence: High

## F-03 — A failed elective mode change can cancel an otherwise valid confirmed meeting

- Severity: High
- Requirement: Failure of a requested mode change must remain separate from loss or failure of the meeting's currently confirmed resource.
- Evidence: Line 470 says a failed mode change preserves the previously confirmed mode/resource but also “opens the existing recovery path.” That recovery path transitions the Meeting to `provisioning-failed` after retries (line 548), requires recovery before six hours (line 562), and cancels the meeting at the recovery deadline if unresolved (line 564).
- Risk: A mentor/investor can request online-to-in-person, fail to obtain a room, and cause the recovery deadline to cancel a still-usable online meeting that line 470 says was preserved. The same meeting cannot coherently remain `confirmed` with valid old logistics and simultaneously be `provisioning-failed`.
- Recommendation: Model an elective `ModeChangeAttempt` independently from Meeting lifecycle state. While the old resource remains usable, the Meeting stays `confirmed`; failed/exhausted change attempts close without opening `ProvisioningRecoveryIncident`. Open recovery and transition the Meeting only when an operational incident has made the current authoritative resource unusable. Persist the reason that distinguishes `requested-change-failed` from `current-resource-failed`.
- User decision required: No — this removes a direct state contradiction while preserving the approved fallback behavior.
- Confidence: High

## F-04 — Administrator changes inside six hours conflict with the recovery deadline

- Severity: High
- Requirement: A late administrator mode change must have a defined lower time boundary consistent with the six-hour provisioning-recovery deadline.
- Evidence: Line 468 permits an authorized administrator to change mode for an operational incident anywhere at or inside the final 12 hours, with no lower cutoff. Recovery success must commit strictly before six hours prior to the start, and the deadline wins at `now >= recovery_deadline` (line 562); unresolved recovery is cancelled at that boundary (line 564).
- Risk: An administrator can be authorized to start a recovery-backed mode change five hours before the meeting even though the recovery incident is already past its terminal deadline. Different implementations may reject it, provision a resource for a cancelled meeting, or bypass the stated six-hour safety boundary.
- Recommendation: Define the boundary explicitly. If the old resource is usable, preserve it and reject mode change once `now >= start - 6h`. If it is unusable, the six-hour deadline must immediately select the established cancellation/reschedule outcome. Supporting an emergency same-slot change during the final six hours would require a separate bounded exception with an already verified resource, atomic commit, and explicit participant-delivery guarantee.
- User decision required: Yes — decide whether any emergency same-slot exception exists during the final six hours; otherwise the six-hour deadline should be absolute.
- Confidence: High

## F-05 — Mode-change provisioning is not fenced against cancellation

- Severity: High
- Requirement: Mode changes, direct cancellation, late-cancellation approval, and recovery must serialize on the same Meeting version and provisioning generation.
- Evidence: Cancellation compare-and-sets Meeting state/start, increments a provisioning generation, and requires workers to revalidate that generation (line 641). Late-cancellation approval also serializes on Meeting version and provisioning generation (lines 455–457). Mode-change provisioning is described only as resource-safe and idempotent (line 470); it does not capture or advance that generation or state that a concurrent cancellation wins.
- Risk: A group cancellation or approved late-cancellation can release the old resource while a concurrent mode-change worker creates and persists a new room or Meet resource. The late success can emit changed logistics after cancellation, leak an orphan link/room, or incorrectly return the Meeting to `confirmed`.
- Recommendation: A mode-change request must compare-and-set `confirmed` Meeting state/version, current mode/resource, authoritative start/cutoff, and provisioning generation, then advance that generation before external work. Every worker must revalidate before external creation where possible and before persisting success. Cancellation or late-cancellation approval wins by advancing the same generation; a losing mode-change success enters orphan cleanup and cannot change Meeting state or notify participants of active logistics.
- User decision required: No — this extends the existing cancellation fence to the newly introduced mutation.
- Confidence: High

## F-06 — Online-to-in-person swap and participant notification are not defined symmetrically

- Severity: Medium
- Requirement: Every successful mode swap must atomically select one authoritative resource, enqueue one deduplicated logistics update for the immutable attendee snapshot, and retire or suppress the old resource through a tracked compensation workflow.
- Evidence: Line 470 explicitly delays release of the old room for in-person-to-online until the Meet replacement commits, but online-to-in-person states only that a room must be reserved. It does not say whether the old Calendar event is updated or replaced, when the Meet link becomes non-authoritative, or how cleanup failure is represented. Line 468 promises an immediate group notification, while the general notification section sends schedule changes to all snapshotted recipients (lines 657–669), but the mode-change commit is not explicitly tied to that outbox or Calendar update.
- Risk: Participants can receive conflicting room and Meet logistics, continue using a stale Meet link, or receive a mode-change message before the replacement resource is durably authoritative. Partial provider cleanup may leave two usable resources while the product still displays `confirmed` without degraded projection health.
- Recommendation: Define one symmetric swap transaction/saga for both directions: provision and verify the replacement, atomically update current mode/resource and write deduplicated outbox/Calendar-update intents for the immutable attendee snapshot, then retire the old resource. Persist per-resource cleanup status and use `reconciliation-pending` plus stale-link suppression when external cleanup fails. A Meeting is `confirmed` only against the newly committed authoritative resource; notifications must identify the superseded logistics.
- User decision required: No — this is required for the existing resource-safe, authoritative-projection, and notification guarantees.
- Confidence: High

## Readiness implication

F-01, F-03, and F-05 are direct correctness requirements. F-02 and F-04 require product decisions before the unilateral mode workflow is implementation-ready. F-06 is needed to keep external resources and attendee logistics consistent with `confirmed`.
