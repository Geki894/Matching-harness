# Independent BRD Review: Product and Domain

- Reviewed artifact: `_bmad-output/brd.md`
- BRD SHA-256: `efa0db3ce43349d8b1c9158d7134c37a9bd501a11a86efd4227af73509e6032a`
- Included upstream artifact: `_bmad-output/product-brief.md`
- Upstream SHA-256: `d9216c49a6f137b103ef495e873f7bded194518eef23e4f2350e649ecb1b64be`
- Review packet: `.geki/review/spec/brd.md-product-domain.json`
- Lens: product/domain

## BRD-PD-01 — The sanction aggregate is assigned to the wrong owner

- Severity: Critical
- Requirement: Requests and meetings may be group-owned, but enforcement must target the canonical product participant that was actually sanctioned.
- Evidence: The BRD states that every request, invitation, meeting, feedback, **and sanction** belongs to `group_id` (BRD line 72), then says mentor and investor sanctions remain role-originated and are not automatically mixed (BRD lines 77–81). The upstream instead defines each sanction as an independently identified record against a canonical subject type and ID (group, mentor, or investor) (product brief line 854), applies different cascades to a banned group versus a banned mentor/investor (product brief lines 868–875), and explicitly resolves that sanctions apply to the participant entity rather than universally to `group_id` (product brief line 988). The upstream still leaves cross-profile propagation for a person holding both mentor and investor profiles open (product brief line 991), while the BRD silently chooses “do not mix.”
- Risk: A PRD derived from the BRD can attach supply-side sanctions to a group, withdraw unrelated group work, fail to isolate mentor versus investor capability, or erase the unresolved cross-profile policy decision.
- Recommendation: Restrict `group_id` ownership to group work and group sanctions. Define `Sanction` against canonical `subject_entity_type + subject_entity_id`, with entity-specific cascade rules. Preserve the mentor/investor cross-profile propagation question as an explicit PRD-blocking decision rather than resolving it implicitly.
- Needs user decision: Yes — whether one person’s mentor-profile ban propagates to their investor profile remains unresolved upstream.
- Confidence: High (1.00)

## BRD-PD-02 — The actor model conflates “no group authority” with “no application account”

- Severity: High
- Requirement: Human identity, application account, role profile, and group-representative authority must remain separate business concepts.
- Evidence: The BRD defines group members as having no application account (BRD line 60) and says roster members receive notifications but are not booking subjects (BRD lines 72–75). The upstream says other members **do not need** accounts for their roster role, not that the same humans cannot have accounts in other contexts (product brief line 245). It also permits one account to hold professional, administrator, and one-group leader contexts with explicit separation and prohibits self-matching or self-approval (product brief line 198), while limiting one human account to representing at most one active group (product brief line 244). These account-global role-union constraints are absent from the BRD.
- Risk: The PRD may incorrectly prevent a roster member from having an unrelated mentor/admin account, or fail to enforce the one-active-group leader limit, context separation, self-approval prohibition, and leader-to-own-group self-match exclusion.
- Recommendation: Replace “members have no application account” with “roster membership grants no application authority and does not require an account.” Add the resolved account-global role-union and self-dealing constraints to the actor/domain rules.
- Needs user decision: No — the upstream already resolves these constraints.
- Confidence: High (0.98)

## BRD-PD-03 — The BRD’s decision-gate register omits unresolved upstream business rules

- Severity: Critical
- Requirement: Every unresolved upstream decision that changes an in-scope lifecycle, authority rule, visibility rule, or acceptance test must remain visible as a PRD gate.
- Evidence: The BRD lists only five gates covering Google capability, free-tier capacity, timezone, retention, and ecosystem integration (BRD lines 345–353). The upstream still leaves material in-scope questions open, including minimum team/representative rules (product brief line 938), CSV delta versus snapshot semantics (line 954), group dissolution (line 957), `group_code` correction and CSV group-lifecycle authority (lines 960–961), roster-correction precedence and submitter sponsorship (lines 962–963), group lifetime/term scope (line 966), supported Excel layouts and diagnostic access/retention (lines 971–972), feedback visibility and disputed-outcome resolver/evidence (lines 979–980), late/no-show classification (line 982), enforcement-versus-outcome authority (line 987), and cross-profile ban scope (line 991).
- Risk: The BRD appears more decision-complete than its authoritative upstream. PRD authors may invent incompatible behavior, omit required stories, or mark readiness while core roster, feedback, dispute, import, and enforcement contracts remain undecided.
- Recommendation: Import these open items into the BRD gate register, group them by affected capability, and mark the exact PRD/Story that cannot proceed until each is resolved. Do not defer them generically when the corresponding capability remains inside course scope.
- Needs user decision: Yes — these are unresolved product-policy choices.
- Confidence: High (1.00)

## BRD-PD-04 — Matching exception lifecycles are reduced to names and clocks without terminal outcomes

- Severity: High
- Requirement: Cooldown/opt-out, proposal-problem review, and waitlist rules must identify triggers, actors, resumptions, terminal outcomes, and candidate-liability effects.
- Evidence: The BRD merely says a closed invitation proceeds “according to cooldown/opt-out” (BRD line 159), gives proposal review one pause and a 24-hour admin limit (BRD line 171), and lists a 14-day waitlist duration without a waitlist workflow (BRD line 229). The upstream defines seven-day re-invitation cooldown triggers, a candidate-authored 30-day opt-out, and distinct override authority (product brief lines 458–465); requires slot revalidation on proposal-review resume and automatic group-caused `proposal-unavailable` closure at deadline or when no valid slot remains (product brief lines 434–436); and defines waitlist entry, event-driven re-evaluation, reminders, exact-deadline expiry, withdrawal, and no automatic invitation (product brief lines 500–508).
- Risk: The PRD can assign candidate non-response incorrectly, allow premature or unauthorized re-invitation, repeatedly pause a candidate clock, or leave a request indefinitely waitlisted with no deterministic next state.
- Recommendation: Add explicit BRD subflows for these three exception paths, preserving the upstream trigger/outcome/actor rules and distinguishing candidate-caused, group-caused, and system-caused closure.
- Needs user decision: No — these rules are already resolved upstream.
- Confidence: High (0.99)

## BRD-PD-05 — Provisioning recovery deadlines exist without a recovery workflow

- Severity: High
- Requirement: Failure to provision a meeting must have a complete business path from retry exhaustion through recovery or terminal closure.
- Evidence: The BRD ends provisioning with “confirmed only when a usable resource commits” (BRD lines 173–187), exposes a provisioning incident in the admin queue (BRD line 257), and lists a six-hour recovery cutoff plus a 24-hour replacement-slot window (BRD lines 230–231), but never defines what the incident preserves, who may perform which recovery, or what happens at either deadline. The upstream preserves the accepted pairing after three failed retries, opens an administrator recovery incident with enumerated recovery options (product brief lines 610–624), cancels no-fault at the six-hour deadline, preserves the pair for a mutually accepted replacement slot, and closes without participant fault if the 24-hour window expires (product brief lines 626–630).
- Risk: A PRD may return the request to matching, split an accepted pair, confirm without a usable resource, resurrect the cancelled meeting, blame a participant for system failure, or strand reserved resources.
- Recommendation: Add a provisioning-recovery business process covering retry exhaustion, pairing preservation, allowed admin actions, consent for replacement slot/mode, six-hour no-fault cancellation, 24-hour replacement acceptance, new-meeting creation, and terminal failure.
- Needs user decision: No — the upstream already defines the path.
- Confidence: High (1.00)

## BRD-PD-06 — The primary matching-quality objective has no success measure

- Severity: High
- Requirement: BO-01 must have an observable signal that distinguishes relevant matching from merely producing or converting a candidate list.
- Evidence: BO-01 requires eligible candidates with clear domain/expertise/interest fit (BRD lines 30–32), but the BRD metrics cover conversion, feedback completion, elapsed time, responses, terminal outcomes, waitlist, rooms, and enforcement without any relevance measure (BRD lines 305–316). The demonstration criteria require candidate selection but do not require a relevant ranked result or visible explanation (BRD lines 333–343). The upstream explicitly retains “relevance feedback or another PRD-defined relevance proxy” (product brief line 803) and leaves exact ranking/taxonomy scoring to the PRD (product brief lines 496–498).
- Risk: The product can satisfy every BRD success signal while returning poor candidates, and the PRD has no acceptance basis for the core “right expertise” objective.
- Recommendation: Carry a PRD decision for the relevance proxy and add at least one BO-01 traceable measure/acceptance signal, including the user-visible fit explanation and an outcome or explicit relevance-feedback measure.
- Needs user decision: Yes — the exact relevance proxy remains a PRD choice.
- Confidence: High (0.97)

## BRD-PD-07 — Course-demo success is not separated from the full one-week scope target

- Severity: Medium
- Requirement: The BRD must distinguish the main-flow checkpoint from the complete Initial Scope delivery target so PRD prioritization does not become an accidental scope cut.
- Evidence: The BRD lists the complete course scope (BRD lines 277–291) and separately says a demo succeeds through the nine-step main path (BRD lines 331–343), but does not state their delivery relationship or the two-day versus one-week boundary. The upstream explicitly says the two-day main-flow demo controls implementation order only, while all Initial Scope capabilities remain planned for Epics/Stories and targeted within the one-week allowance (product brief lines 790 and 904).
- Risk: The PRD may treat the nine demo steps as the final MVP and omit in-scope enforcement, recovery, notes, transfer, and exception stories, or conversely treat every Initial Scope branch as a blocker for the first checkpoint.
- Recommendation: Define two named acceptance gates: the two-day end-to-end demonstration checkpoint and the one-week complete Initial Scope target, with seeded/test treatment for time-dependent and exceptional branches.
- Needs user decision: No — the upstream already defines the sequencing.
- Confidence: High (0.96)

## Review Summary

- Material findings: 7
- Critical: 2
- High: 4
- Medium: 1
- Needs user decision: 3
- Residual risk: This review covers product/domain consistency between the BRD and its included upstream artifact; it does not replace dedicated security, UX, architecture, or implementation-readiness review.
