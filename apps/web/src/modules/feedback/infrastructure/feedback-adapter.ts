import "server-only";
import { createHash } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function config() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("FEEDBACK_ADAPTER_NOT_CONFIGURED");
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
  if (!response.ok) throw new Error(`FEEDBACK_RPC_${response.status}`);
  return (await response.json()) as T;
}

export async function submitMeetingFeedback(input: {
  sessionToken: string;
  meetingId: string;
  reportedOutcome: "COMPLETED" | "NO_SHOW";
  rating?: number;
  privateComment?: string;
  idempotencyKey?: string;
}) {
  return rpc<{
    outcome: string;
    submissionId?: string;
    actorRole?: string;
    reportedOutcome?: string;
    meetingStatus?: string;
    version?: number;
    message?: string;
  }>("submit_meeting_feedback_v1", {
    p_token_hash: hash(input.sessionToken),
    p_meeting_id: input.meetingId,
    p_reported_outcome: input.reportedOutcome,
    p_rating: input.rating ?? null,
    p_private_comment: input.privateComment ?? null,
    p_idempotency_key: input.idempotencyKey ?? null,
  });
}

export async function amendMeetingFeedback(input: {
  sessionToken: string;
  meetingId: string;
  expectedVersion: number;
  reportedOutcome: "COMPLETED" | "NO_SHOW";
  rating?: number;
  privateComment?: string;
}) {
  return rpc<{
    outcome: string;
    submissionId?: string;
    version?: number;
    reportedOutcome?: string;
    message?: string;
  }>("amend_meeting_feedback_v1", {
    p_token_hash: hash(input.sessionToken),
    p_meeting_id: input.meetingId,
    p_expected_version: input.expectedVersion,
    p_reported_outcome: input.reportedOutcome,
    p_rating: input.rating ?? null,
    p_private_comment: input.privateComment ?? null,
  });
}

export async function createOrUpdateMeetingNote(input: {
  sessionToken: string;
  meetingId: string;
  visibility: "PRIVATE_ADMIN" | "SHARED_COUNTERPARTY";
  content: string;
  noteId?: string;
}) {
  return rpc<{
    outcome: string;
    noteId?: string;
    authorRole?: string;
    visibility?: string;
    content?: string;
    version?: number;
    message?: string;
  }>("create_or_update_meeting_note_v1", {
    p_token_hash: hash(input.sessionToken),
    p_meeting_id: input.meetingId,
    p_visibility: input.visibility,
    p_content: input.content,
    p_note_id: input.noteId ?? null,
  });
}

export async function readMeetingFeedbackAndNotes(
  sessionToken: string,
  meetingId: string,
) {
  return rpc<{
    outcome: string;
    meetingId?: string;
    meetingStatus?: string;
    callerRole?: string;
    mySubmission?: {
      id: string;
      reportedOutcome: string;
      rating?: number;
      privateComment?: string;
      version: number;
      submittedAt: string;
    } | null;
    counterpartySubmission?: {
      reportedOutcome: string;
      submittedAt: string;
    } | null;
    notes?: Array<{
      id: string;
      authorRole: string;
      visibility: string;
      content: string;
      version: number;
      updatedAt: string;
    }>;
  }>("read_meeting_feedback_and_notes_v1", {
    p_token_hash: hash(sessionToken),
    p_meeting_id: meetingId,
  });
}

export async function resolveOutcomeDispute(input: {
  adminSessionToken: string;
  disputeId: string;
  resolution: "COMPLETED" | "IDENTIFIED_SIDE_NO_SHOW" | "INSUFFICIENT_EVIDENCE";
  faultSide: "GROUP" | "PROFESSIONAL" | "BOTH" | "NONE";
  reason: string;
}) {
  return rpc<{
    outcome: string;
    disputeId?: string;
    resolutionId?: string;
    finalStatus?: string;
    message?: string;
  }>("resolve_outcome_dispute_v1", {
    p_admin_token_hash: hash(input.adminSessionToken),
    p_dispute_id: input.disputeId,
    p_resolution: input.resolution,
    p_fault_side: input.faultSide,
    p_reason: input.reason,
  });
}

export async function readAdminDisputes(adminSessionToken: string) {
  return rpc<{
    outcome: string;
    disputes?: Array<{
      disputeId: string;
      meetingId: string;
      projectTitle: string;
      groupCode: string;
      candidateName: string;
      startsAt: string;
      disputeStatus: string;
      openedAt: string;
      resolvedAt?: string | null;
      submissions: Array<{
        actorRole: string;
        reportedOutcome: string;
        rating?: number;
        privateComment?: string;
        submittedAt: string;
      }>;
      resolution?: {
        resolution: string;
        faultSide: string;
        reason: string;
        resolvedAt: string;
      } | null;
    }>;
  }>("read_admin_disputes_v1", {
    p_admin_token_hash: hash(adminSessionToken),
  });
}
