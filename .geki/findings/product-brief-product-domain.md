# Product Brief Review — Product-Domain Lens

- Packet: `.geki/review/spec/product-brief.md-product-domain.json`
- Artifact: `_bmad-output/product-brief.md`
- Verification: passed
- Review scope: stakeholders, domain rules, state transitions, matching semantics, observable outcomes, scope/YAGNI, contradictions, and edge cases

## PD-01 — The brief conflates a matching request, a candidate invitation, and a meeting

- Severity: High
- Requirement: Each lifecycle state must belong to a clearly defined domain entity.
- Evidence: The lifecycle places `draft`, `matching`, `pending-selection`, `pending-approval`, and meeting outcomes in one proposed “booking” state list. Separately, candidate selection “creates a pending meeting request,” while rejection is terminal and parallel candidate requests remain an open question.
- Risk: It is impossible to determine whether a rejected candidate ends the team's original request, whether the team may return to candidate selection, or how multiple candidate attempts and their audit histories coexist.
- Confidence: High
- Suggested correction: Define the aggregate boundaries before the PRD. A minimal model should distinguish the team's matching request, each candidate invitation/approval attempt, and the resulting scheduled meeting, then assign states and identifiers to each. If the product intentionally uses one aggregate, specify exactly how retry, rejection, and candidate replacement work within it.
- Needs user decision: Yes — decide whether one matching request can contain sequential or parallel candidate attempts, or whether every attempt requires a new request.

## PD-02 — Meeting mode is not mutually agreed despite the stated product goal

- Severity: High
- Requirement: A confirmed meeting must be feasible and explicitly accepted by both demand and supply sides.
- Evidence: The product goal requires “mutual agreement” and says matching must account for meeting mode, but only the mentor or investor controls whether an accepted meeting is online or in person. The team's request does not capture mode availability or preference.
- Risk: A mentor can accept and choose an in-person meeting that the team cannot attend, so the system can report a mutually accepted meeting when the mode was never mutually agreed.
- Confidence: High
- Suggested correction: Capture the team's supported modes or mode constraints, expose them to the candidate, and allow acceptance only with a mutually supported mode. Treat an online fallback after room failure as a new proposal requiring explicit confirmation rather than as an automatic continuation.
- Needs user decision: Yes — decide whether mode is selected by the team, selected by the candidate from mutually supported modes, or negotiated through a proposal/counterproposal flow.

## PD-03 — Room-capacity matching has no required participant data

- Severity: High
- Requirement: In-person room eligibility must compare room capacity with the number of attendees.
- Evidence: The product goal says matching accounts for room capacity, but request information contains no participant count or attendee roster. The in-person flow only says to allocate a room from the room pool and prevent double booking.
- Risk: The system cannot enforce the stated capacity rule and may confirm an unsafe or unusable room.
- Confidence: High
- Suggested correction: Add expected attendee count to the request or meeting proposal, define room capacity as a hard allocation constraint, and specify what happens when the attendee count changes after allocation.
- Needs user decision: Yes — define which team members and guests count, when the count becomes fixed, and whether over-capacity changes trigger reallocation or a new proposal.

## PD-04 — Acceptance and resource provisioning do not have an atomic domain outcome

- Severity: High
- Requirement: `confirmed` must mean that mutual acceptance and the required calendar/room resource both exist.
- Evidence: On acceptance, the system creates a Calendar/Meet event or allocates a room. The brief does not define a state for provisioning, an event-creation failure, or a room failure followed by an online proposal.
- Risk: A request can be accepted but have no usable meeting resource, or a slot can remain blocked indefinitely while external provisioning is retried. Users and metrics may see a false confirmation.
- Confidence: High
- Suggested correction: Define an intermediate provisioning state and state that confirmation occurs only after resource creation succeeds. Define observable failure and retry outcomes, slot/room hold behavior during provisioning, and explicit acceptance of any fallback mode.
- Needs user decision: Yes — decide how long an accepted slot is held during provisioning and whether failure returns to approval, opens a counterproposal, or terminates the attempt.

## PD-05 — “Successful booking” currently includes cancellation and no-show

- Severity: High
- Requirement: Product success must distinguish positive meeting completion from mere workflow closure.
- Evidence: The brief says a booking is successful when it becomes confirmed and “reaches a recorded terminal outcome.” The listed terminal outcomes include `cancelled` and `no-show`.
- Risk: A confirmed meeting that is cancelled or unattended satisfies the stated success definition, inflating success reporting and obscuring whether the product produced an actual mentoring/investment interaction.
- Confidence: High
- Suggested correction: Separate operational closure from product success. For example, define “workflow closed” as any terminal outcome and “meeting successfully delivered” as `completed` with the required outcome record. Keep cancellation and no-show as negative outcomes.
- Needs user decision: Yes — confirm whether a completed meeting, a documented outcome, or another business result is the primary positive outcome.

## PD-06 — Slot holds, expiry, and parallel requests are unresolved core consistency rules

- Severity: High
- Requirement: Candidate-slot capacity must have an explicit reservation and contention policy.
- Evidence: Selection creates a pending request but does not reserve a confirmed meeting indefinitely; expiry, temporary holds, and multiple candidates in parallel are all left open. The known risks explicitly identify races when teams select the same candidate or room.
- Risk: A candidate may accept overlapping requests, teams may fan out requests without bounds, and late acceptances may create conflicting meetings.
- Confidence: High
- Suggested correction: Decide the candidate-slot cardinality, when a hold starts, its TTL, what acceptance races against, and how holds are released on reject, cancel, expiry, or provisioning failure. Define whether a team may have multiple active invitations for one matching request.
- Needs user decision: Yes — these rules determine both the user experience and the integrity constraints.

## PD-07 — The proposed lifecycle is a list, not a transition contract

- Severity: High
- Requirement: Every state change must have a source state, initiating actor/event, guard, target state, and observable side effects.
- Evidence: Ten states are listed, but the brief does not define valid transitions or which actor can trigger rejection, cancellation, completion, no-show, or expiry. There is also no defined withdrawal, reschedule, or correction path.
- Risk: Different downstream artifacts can implement incompatible workflows, permit invalid transitions, or strand requests in `matching`, `pending-selection`, or `pending-approval`.
- Confidence: High
- Suggested correction: Add a transition table for each domain entity identified in PD-01. Include abandonment from selection, approval expiry, cancellation before and after confirmation, provisioning failure, attendance recording, and any supported reschedule/retry path.
- Needs user decision: Yes — rescheduling, reopening after rejection, and who may record or dispute attendance are product-policy decisions.

## PD-08 — Slot-template versioning protects bookings but not availability or pending work

- Severity: Medium
- Requirement: Schedule configuration changes must define the fate of every object referencing an old slot definition.
- Evidence: Existing bookings must remain historically stable when administrators change future slot definitions, but the brief does not say what happens to mentor/team availability declarations, selected candidates, pending approvals, or temporary holds based on superseded slots.
- Risk: A future template edit can orphan pending requests, silently alter availability, or allow approval for a slot that administrators intended to remove.
- Confidence: High
- Suggested correction: Give slot definitions immutable versioned identities and define change behavior by request state. Specify whether old availability is migrated, invalidated with notice, or retained until pending attempts resolve.
- Needs user decision: Yes — decide whether administrators may invalidate pending work and what notice/reselection behavior users receive.

## PD-09 — Team membership, representation, and action authority are undefined

- Severity: Medium
- Requirement: The product must know who represents a project and who may view, schedule, cancel, attend, and record outcomes.
- Evidence: Primary users include a student and an “authorized representative,” while Calendar attendees may include student/startup participants and the candidate can view “relevant team information.” No membership, authorization, attendee, or delegation rule is defined.
- Risk: Multiple representatives can make conflicting decisions, unauthorized members may access a proposal or notes, and neither invitations nor room capacity can be derived reliably.
- Confidence: High
- Suggested correction: Define the minimal team role model and authority matrix: request owner, authorized collaborators, attendees, and who may select, cancel, change availability, or submit meeting outcomes. Keep it minimal for the prototype.
- Needs user decision: Yes — decide whether the course version supports one representative only or collaborative team management.

## PD-10 — Matching eligibility and ranking are not separated

- Severity: High
- Requirement: Hard eligibility constraints must be distinct from ranking factors and produce deterministic, explainable candidate options.
- Evidence: The engine only returns candidates with a compatible slot, while domain, expertise/interest, “candidate availability status,” and undefined additional factors are all described together as ranking inputs. The request has one domain, but taxonomy relationship and multi-domain expertise/interest behavior are unspecified.
- Risk: Implementations may rank an otherwise ineligible candidate, treat taxonomy mismatches inconsistently, or produce different options for identical requests. Users cannot understand why a candidate was included or excluded.
- Confidence: High
- Suggested correction: Define hard gates first: requested participant type, active/accepting status, at least one common slot, and any mandatory domain relationship. Then define a small ranked score with tie-breaking and an explanation payload. Specify whether domain similarity is a gate or only a score.
- Needs user decision: Yes — strict versus broad domain matching materially changes recall, relevance, and empty-result behavior.

## PD-11 — One success signal is tautological and relevance remains unobservable

- Severity: Medium
- Requirement: Metrics must distinguish invariant validation from the product outcomes they are meant to measure.
- Evidence: “Percentage of matches sharing a compatible domain and availability slot” is proposed as a success signal, while the engine is already required to return only candidates with at least one compatible slot.
- Risk: The slot component will always be 100% if the system satisfies its own eligibility rule, so the metric cannot show matching quality. Combining domain and slot also hides which part failed.
- Confidence: High
- Suggested correction: Replace the combined metric with separate integrity and outcome measures. Treat compatible-slot inclusion as a correctness invariant, and measure relevance through candidate selection rate, approval rate, explicit relevance feedback, or another defined proxy, segmented by participant type.
- Needs user decision: Yes — choose the relevance proxy and course-demonstration target that users can realistically generate.

## PD-12 — The course-version boundary is not committed

- Severity: High
- Requirement: The brief must define a coherent thin slice and definitive exclusions before detailed planning.
- Evidence: Initial scope includes profiles, configurable scheduling, uploads, ranked matching, approvals, two meeting modes, Google integration, room allocation, notifications, lifecycle, notes, administration, and auditability. Every listed out-of-scope item is only a “candidate” requiring confirmation, while ten material questions remain open.
- Risk: The PRD can expand into a production platform without a stable course MVP, making end-to-end completion and meaningful validation unlikely.
- Confidence: High
- Suggested correction: Confirm a demonstrable happy path plus the minimum failure paths, assign remaining capabilities to later increments, and convert the out-of-scope candidates into explicit boundaries. Preserve production-facing extension points without implementing them in the first slice.
- Needs user decision: Yes — select which participant type(s), meeting mode(s), notification channel, administrative functions, and integrations must be live in the course demonstration.
