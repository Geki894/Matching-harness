import "server-only";

import { createHash } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

export const readMeetingDeliveryLedger = (sessionToken: string) =>
  rpc<{
    outcome: string;
    entries?: Array<{
      meetingId: string;
      recipientEmail: string;
      channel: string;
      projection: string;
      status: string;
      lastError?: string | null;
    }>;
  }>("read_meeting_delivery_ledger", { p_token_hash: hash(sessionToken) });

function config() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("MATCHING_ADAPTER_NOT_CONFIGURED");
  return { url: `${url.replace(/\/$/, "")}/rest/v1/rpc`, key };
}

async function rpc<T>(name: string, body: Record<string, unknown>): Promise<T> {
  const { url, key } = config();
  const response = await fetch(`${url}/${name}`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(body),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`MATCHING_RPC_${response.status}`);
  return (await response.json()) as T;
}

type RankedCandidate = {
  id: string;
  name: string;
  type: string;
  fitScore: number;
  explanation: string;
};

export async function createMatchingDraft(input: {
  sessionToken: string;
  title: string;
  domainCode: string;
  description: string;
  requestedParticipantType: "MENTOR" | "INVESTOR";
  proposalUrl: string;
  supportedModes: Array<"TRUC_TIEP" | "TRUC_TUYEN">;
}) {
  return rpc<{ outcome: string; requestId?: string; version?: number }>(
    "create_matching_request_draft",
    {
      p_token_hash: hash(input.sessionToken),
      p_title: input.title,
      p_domain_code: input.domainCode,
      p_description: input.description,
      p_requested_participant_type: input.requestedParticipantType,
      p_proposal_url: input.proposalUrl,
      p_supported_modes: input.supportedModes,
    },
  );
}

export async function saveSlotsAndRank(input: {
  sessionToken: string;
  requestId: string;
  occurrences: Array<{ slotVersionId: string; startsAt: string }>;
}) {
  const tokenHash = hash(input.sessionToken);
  const created = await rpc<{
    outcome: string;
    selectionSetId?: string;
    version?: number;
  }>("create_slot_selection_set", {
    p_token_hash: tokenHash,
    p_request_id: input.requestId,
  });
  if (
    created.outcome !== "CREATED" ||
    !created.selectionSetId ||
    !created.version
  ) {
    return { outcome: "SLOT_INVALID", candidates: [] as RankedCandidate[] };
  }
  const updated = await rpc<{
    outcome: string;
    version?: number;
    contentHash?: string;
  }>("update_slot_selection_occurrences", {
    p_token_hash: tokenHash,
    p_set_id: created.selectionSetId,
    p_expected_version: created.version,
    p_occurrences: input.occurrences.map((occurrence) => ({
      slot_version_id: occurrence.slotVersionId,
      starts_at: occurrence.startsAt,
    })),
  });
  if (
    updated.outcome !== "UPDATED" ||
    !updated.version ||
    !updated.contentHash
  ) {
    return { outcome: "SLOT_INVALID", candidates: [] as RankedCandidate[] };
  }
  const frozen = await rpc<string>("freeze_slot_selection_set", {
    p_token_hash: tokenHash,
    p_set_id: created.selectionSetId,
    p_expected_version: updated.version,
    p_expected_hash: updated.contentHash,
  });
  if (frozen !== "FROZEN") {
    return { outcome: "SLOT_INVALID", candidates: [] as RankedCandidate[] };
  }
  const ranked = await rpc<{ outcome: string }>(
    "refresh_matching_suggestions",
    {
      p_token_hash: tokenHash,
      p_request_id: input.requestId,
    },
  );
  if (ranked.outcome !== "RANKED") {
    return { outcome: ranked.outcome, candidates: [] as RankedCandidate[] };
  }
  const projection = await rpc<{
    outcome: string;
    candidates?: RankedCandidate[];
  }>("read_matching_suggestions_for_group", {
    p_token_hash: tokenHash,
    p_request_id: input.requestId,
  });
  return {
    outcome: projection.outcome,
    candidates: projection.candidates ?? [],
  };
}

export async function dispatchInvitation(input: {
  sessionToken: string;
  suggestionId: string;
  idempotencyKey: string;
  proposalAcknowledged: boolean;
}) {
  const tokenHash = hash(input.sessionToken);
  const evaluated = await rpc<string>("evaluate_matching_suggestion", {
    p_token_hash: tokenHash,
    p_suggestion_id: input.suggestionId,
    p_relevance: "RELEVANT",
    p_note: "Leader chọn từ danh sách xếp hạng.",
  });
  if (evaluated !== "EVALUATED") return { outcome: "INVITATION_INVALID" };
  const dispatched = await rpc<{ outcome: string; invitationId?: string }>(
    "dispatch_matching_invitation",
    {
      p_token_hash: tokenHash,
      p_suggestion_id: input.suggestionId,
      p_idempotency_key: input.idempotencyKey,
      p_proposal_acknowledged: input.proposalAcknowledged,
    },
  );
  return dispatched;
}

export const readMatchingInvitationDeliveryTarget = (invitationId: string) =>
  rpc<{ outcome: string; email?: string; candidateName?: string }>(
    "read_matching_invitation_delivery_target",
    { p_invitation_id: invitationId },
  );

export const recordMatchingInvitationDeliveryResult = (input: {
  invitationId: string;
  providerReceipt: string;
  outcome: "ACCEPTED" | "REJECTED";
  reason?: string;
}) =>
  rpc<string>("record_matching_invitation_delivery_result", {
    p_invitation_id: input.invitationId,
    p_provider_receipt: input.providerReceipt,
    p_outcome: input.outcome,
    p_reason: input.reason ?? "",
  });

export async function readProfileInvitations(sessionToken: string) {
  return rpc<{ outcome: string; invitations?: Array<Record<string, unknown>> }>(
    "read_profile_invitations_for_session",
    { p_token_hash: hash(sessionToken) },
  );
}

export async function readEligibleCounterSlots() {
  return rpc<Array<Record<string, unknown>>>(
    "read_eligible_slot_occurrences",
    {},
  );
}

export async function respondToProfileInvitation(input: {
  sessionToken: string;
  invitationId: string;
  action: "ACCEPT" | "COUNTER" | "REJECT";
  phaseVersion: number;
  idempotencyKey: string;
  slot?: string;
  mode?: string;
  reason?: string;
}) {
  return rpc<string>("respond_to_profile_invitation", {
    p_token_hash: hash(input.sessionToken),
    p_invitation_id: input.invitationId,
    p_action: input.action,
    p_slot: input.slot ?? null,
    p_mode: input.mode ?? null,
    p_reason: input.reason ?? null,
    p_expected_phase_version: input.phaseVersion,
    p_idempotency_key: input.idempotencyKey,
  });
}

export async function reportProposalProblem(input: {
  sessionToken: string;
  invitationId: string;
  reason: string;
  phaseVersion: number;
  idempotencyKey: string;
}) {
  return rpc<string>("report_proposal_problem", {
    p_token_hash: hash(input.sessionToken),
    p_invitation_id: input.invitationId,
    p_reason: input.reason,
    p_expected_phase_version: input.phaseVersion,
    p_idempotency_key: input.idempotencyKey,
  });
}

export async function readGroupRoomConfirmations(sessionToken: string) {
  return rpc<{
    outcome: string;
    meetings?: Array<Record<string, unknown>>;
    confirmedMeetings?: Array<Record<string, unknown>>;
    rooms?: Array<Record<string, unknown>>;
  }>("read_group_room_confirmations", { p_token_hash: hash(sessionToken) });
}

export async function readProfileConfirmedMeetings(sessionToken: string) {
  return rpc<{
    outcome: string;
    confirmedMeetings?: Array<Record<string, unknown>>;
  }>("read_profile_confirmed_meetings", {
    p_token_hash: hash(sessionToken),
  });
}

export async function readMeetingHistory(sessionToken: string) {
  return rpc<{
    outcome: string;
    meetings?: Array<{
      meetingId: string;
      projectTitle: string;
      counterpartyName: string;
      startsAt: string;
      mode: string;
      status: string;
      cancellationReason?: string | null;
    }>;
  }>("read_meeting_history_for_session", {
    p_token_hash: hash(sessionToken),
  });
}

export async function confirmRoomMeeting(input: {
  sessionToken: string;
  invitationId: string;
  roomCode: string;
  phaseVersion: number;
  idempotencyKey: string;
}) {
  return rpc<{ outcome: string; meetingId?: string }>(
    "confirm_room_meeting_for_group",
    {
      p_token_hash: hash(input.sessionToken),
      p_invitation_id: input.invitationId,
      p_room_code: input.roomCode,
      p_expected_invitation_version: input.phaseVersion,
      p_idempotency_key: input.idempotencyKey,
    },
  );
}

export async function startOnlineMeetingProvisioning(input: {
  sessionToken: string;
  invitationId: string;
  phaseVersion: number;
  idempotencyKey: string;
}) {
  return rpc<{
    outcome: string;
    meetingId?: string;
    projectTitle?: string;
    startsAt?: string;
    endsAt?: string;
    attendees?: string[];
  }>("start_online_meeting_provisioning", {
    p_token_hash: hash(input.sessionToken),
    p_invitation_id: input.invitationId,
    p_expected_invitation_version: input.phaseVersion,
    p_idempotency_key: input.idempotencyKey,
  });
}

export async function readOnlineMeetingForGroup(
  sessionToken: string,
  meetingId: string,
) {
  return rpc<{
    outcome: string;
    meetingId?: string;
    projectTitle?: string;
    startsAt?: string;
    endsAt?: string;
    attendees?: string[];
    attemptCount?: number;
  }>("read_online_meeting_for_group", {
    p_token_hash: hash(sessionToken),
    p_meeting_id: meetingId,
  });
}

export async function recordOnlineProvisioningFailure(
  meetingId: string,
  errorCode: string,
) {
  return rpc<string>("record_online_provisioning_failure", {
    p_meeting_id: meetingId,
    p_error_code: errorCode,
  });
}

export async function commitOnlineMeetingResource(input: {
  meetingId: string;
  providerEventId: string;
  meetUrl: string;
}) {
  return rpc<string>("commit_online_meeting_resource", {
    p_meeting_id: input.meetingId,
    p_provider_event_id: input.providerEventId,
    p_meet_url: input.meetUrl,
  });
}

export async function cancelRoomMeeting(input: {
  sessionToken: string;
  meetingId: string;
  reason: string;
  idempotencyKey: string;
}) {
  return rpc<string>("cancel_room_meeting_v2", {
    p_token_hash: hash(input.sessionToken),
    p_meeting_id: input.meetingId,
    p_reason: input.reason,
    p_idempotency_key: input.idempotencyKey,
  });
}

export async function readCalendarProjectionForSession(
  sessionToken: string,
  meetingId: string,
) {
  return rpc<{ outcome: string; providerEventId?: string; status?: string }>(
    "read_calendar_projection_for_session",
    { p_token_hash: hash(sessionToken), p_meeting_id: meetingId },
  );
}

export async function markCalendarCancellationPending(meetingId: string) {
  return rpc<string>("mark_calendar_cancellation_pending", {
    p_meeting_id: meetingId,
  });
}

export async function completeCalendarCancellation(meetingId: string) {
  return rpc<string>("complete_calendar_cancellation", {
    p_meeting_id: meetingId,
  });
}

export async function readGroupCounterInvitations(sessionToken: string) {
  return rpc<{ outcome: string; invitations?: Array<Record<string, unknown>> }>(
    "read_group_counter_invitations",
    { p_token_hash: hash(sessionToken) },
  );
}

export async function respondToCounter(input: {
  sessionToken: string;
  invitationId: string;
  phaseVersion: number;
  action: "ACCEPT" | "REJECT";
  idempotencyKey: string;
}) {
  return rpc<string>("respond_to_counter_as_group", {
    p_token_hash: hash(input.sessionToken),
    p_invitation_id: input.invitationId,
    p_expected_phase_version: input.phaseVersion,
    p_action: input.action,
    p_idempotency_key: input.idempotencyKey,
  });
}

export async function readLateCancellationQueue(adminToken: string) {
  return rpc<{ outcome: string; requests?: Array<Record<string, unknown>> }>(
    "read_late_cancellation_queue_as_admin",
    { p_admin_token_hash: hash(adminToken) },
  );
}

export async function readResourceRecoveryQueue(adminToken: string) {
  return rpc<{ outcome: string; incidents?: Array<Record<string, unknown>> }>(
    "read_resource_recovery_queue_as_admin",
    { p_admin_token_hash: hash(adminToken) },
  );
}

export async function resolveOnlineRecoveryWithManualMeet(input: {
  adminToken: string;
  incidentId: string;
  meetUrl: string;
}) {
  return rpc<string>("resolve_online_recovery_with_manual_meet", {
    p_admin_token_hash: hash(input.adminToken),
    p_incident_id: input.incidentId,
    p_meet_url: input.meetUrl,
  });
}

export async function cancelFinalOnlineRecovery(
  adminToken: string,
  incidentId: string,
) {
  return rpc<string>("cancel_final_online_recovery", {
    p_admin_token_hash: hash(adminToken),
    p_incident_id: incidentId,
  });
}

export async function resolveLateCancellation(input: {
  adminToken: string;
  lateRequestId: string;
  decision: "APPROVE" | "DENY";
  reason: string;
}) {
  return rpc<string>("resolve_late_cancellation_as_admin", {
    p_admin_token_hash: hash(input.adminToken),
    p_late_request_id: input.lateRequestId,
    p_decision: input.decision,
    p_reason: input.reason,
  });
}

export type AdminConfiguration = {
  outcome: string;
  version?: number;
  taxonomy?: Array<{
    code: string;
    label: string;
    kind: string;
    active: boolean;
  }>;
  rooms?: Array<{
    code: string;
    name: string;
    capacity: number;
    capabilities: string[];
  }>;
  slots?: Array<{
    weekday: number;
    slotNumber: number;
    startsAt: string;
    endsAt: string;
    modes: string[];
  }>;
};

export async function readAdminConfiguration(adminToken: string) {
  return rpc<AdminConfiguration>("read_admin_configuration", {
    p_admin_token_hash: hash(adminToken),
  });
}

export async function upsertAdminTaxonomy(input: {
  adminToken: string;
  expectedVersion: number;
  code: string;
  label: string;
  kind: string;
  active: boolean;
}) {
  return rpc<string>("upsert_admin_taxonomy", {
    p_admin_token_hash: hash(input.adminToken),
    p_expected_config_version: input.expectedVersion,
    p_code: input.code,
    p_label_vi: input.label,
    p_kind: input.kind,
    p_active: input.active,
  });
}

export async function upsertAdminRoom(input: {
  adminToken: string;
  expectedVersion: number;
  code: string;
  name: string;
  capacity: number;
  capabilities: string[];
}) {
  return rpc<string>("upsert_admin_room", {
    p_admin_token_hash: hash(input.adminToken),
    p_expected_config_version: input.expectedVersion,
    p_code: input.code,
    p_name: input.name,
    p_capacity: input.capacity,
    p_capabilities: input.capabilities,
  });
}

export async function replaceAdminSchedule(input: {
  adminToken: string;
  expectedVersion: number;
  slots: Array<{
    weekday: number;
    slotNumber: number;
    startsAt: string;
    endsAt: string;
    modes: string[];
  }>;
}) {
  return rpc<string>("replace_admin_schedule", {
    p_admin_token_hash: hash(input.adminToken),
    p_expected_config_version: input.expectedVersion,
    p_slots: input.slots.map((slot) => ({
      weekday: slot.weekday,
      slot_number: slot.slotNumber,
      starts_at: slot.startsAt,
      ends_at: slot.endsAt,
      modes: slot.modes,
    })),
  });
}

export async function readProfessionalReviewQueue(adminToken: string) {
  return rpc<{ outcome: string; profiles?: Array<Record<string, unknown>> }>(
    "read_professional_review_queue",
    { p_admin_token_hash: hash(adminToken) },
  );
}
export async function reviewProfessionalProfile(input: {
  adminToken: string;
  profileId: string;
  expectedVersion: number;
  decision: "APPROVE" | "REJECT";
  reason: string;
}) {
  return rpc<string>("review_professional_profile", {
    p_admin_token_hash: hash(input.adminToken),
    p_profile_id: input.profileId,
    p_expected_version: input.expectedVersion,
    p_decision: input.decision,
    p_reason: input.reason,
  });
}
export async function reopenProfessionalProfile(input: {
  adminToken: string;
  profileId: string;
  expectedVersion: number;
  reason: string;
}) {
  return rpc<string>("reopen_professional_profile", {
    p_admin_token_hash: hash(input.adminToken),
    p_profile_id: input.profileId,
    p_expected_version: input.expectedVersion,
    p_reason: input.reason,
  });
}
export async function revokeProfessionalProfile(input: {
  adminToken: string;
  profileId: string;
  expectedVersion: number;
  reason: string;
}) {
  return rpc<string>("revoke_professional_profile", {
    p_admin_token_hash: hash(input.adminToken),
    p_profile_id: input.profileId,
    p_expected_version: input.expectedVersion,
    p_reason: input.reason,
  });
}

export async function readRecipientContainmentQueue(adminToken: string) {
  return rpc<{
    outcome: string;
    incidents?: Array<{
      id: string;
      generation: number;
      recipientEmail: string;
      providerEventId?: string;
    }>;
  }>("read_recipient_containment_queue_as_admin", {
    p_admin_token_hash: hash(adminToken),
  });
}

export async function resolveRecipientContainment(input: {
  adminToken: string;
  incidentId: string;
  generation: number;
  targetAbsent: boolean;
  providerProof: Record<string, unknown>;
}) {
  return rpc<string>("resolve_recipient_containment", {
    p_admin_token_hash: hash(input.adminToken),
    p_incident_id: input.incidentId,
    p_expected_generation: input.generation,
    p_target_absent: input.targetAbsent,
    p_provider_proof: input.providerProof,
  });
}

export async function completeRecipientContainmentWithRecreatedEvent(input: {
  adminToken: string;
  incidentId: string;
  generation: number;
  providerEventId: string;
  meetUrl: string;
}) {
  return rpc<string>("complete_recipient_containment_with_recreated_event", {
    p_admin_token_hash: hash(input.adminToken),
    p_incident_id: input.incidentId,
    p_expected_generation: input.generation,
    p_provider_event_id: input.providerEventId,
    p_meet_url: input.meetUrl,
  });
}
