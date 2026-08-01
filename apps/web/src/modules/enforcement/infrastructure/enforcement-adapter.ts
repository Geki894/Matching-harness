import "server-only";
import { createHash } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function config() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("ENFORCEMENT_ADAPTER_NOT_CONFIGURED");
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
  if (!response.ok) throw new Error(`ENFORCEMENT_RPC_${response.status}`);
  return (await response.json()) as T;
}

export async function submitUserReport(input: {
  sessionToken: string;
  targetType: "GROUP" | "PROFESSIONAL" | "MEETING";
  targetId: string;
  category: "NO_SHOW" | "UNPROFESSIONAL" | "POLICY_VIOLATION" | "OTHER";
  reasonText: string;
  evidenceUrl?: string;
}) {
  return rpc<{ outcome: string; reportId?: string }>("submit_user_report_v1", {
    p_token_hash: hash(input.sessionToken),
    p_target_type: input.targetType,
    p_target_id: input.targetId,
    p_category: input.category,
    p_reason_text: input.reasonText,
    p_evidence_url: input.evidenceUrl ?? null,
  });
}

export async function issueAdminSanction(input: {
  adminSessionToken: string;
  targetType: "GROUP" | "PROFESSIONAL";
  targetId: string;
  sanctionType:
    | "WARNING"
    | "RESTRICT_MATCHING"
    | "SOFT_BAN_TEMPORARY"
    | "SOFT_BAN_INDEFINITE";
  durationDays?: number;
  reason: string;
}) {
  return rpc<{ outcome: string; sanctionId?: string }>(
    "issue_admin_sanction_v1",
    {
      p_admin_token_hash: hash(input.adminSessionToken),
      p_target_type: input.targetType,
      p_target_id: input.targetId,
      p_sanction_type: input.sanctionType,
      p_duration_days: input.durationDays ?? null,
      p_reason: input.reason,
    },
  );
}

export async function submitSanctionAppeal(input: {
  sessionToken: string;
  sanctionId: string;
  appealReason: string;
  evidenceUrl?: string;
}) {
  return rpc<{ outcome: string; appealId?: string }>(
    "submit_sanction_appeal_v1",
    {
      p_token_hash: hash(input.sessionToken),
      p_sanction_id: input.sanctionId,
      p_appeal_reason: input.appealReason,
      p_evidence_url: input.evidenceUrl ?? null,
    },
  );
}

export async function decideSanctionAppeal(input: {
  adminSessionToken: string;
  appealId: string;
  decision: "UPHOLD" | "SHORTEN" | "NARROW" | "LIFT";
  reason: string;
  newDurationDays?: number;
}) {
  return rpc<{ outcome: string; decisionId?: string }>(
    "decide_sanction_appeal_v1",
    {
      p_admin_token_hash: hash(input.adminSessionToken),
      p_appeal_id: input.appealId,
      p_decision: input.decision,
      p_reason: input.reason,
      p_new_duration_days: input.newDurationDays ?? null,
    },
  );
}

export async function readUserSanctionsAndAppeals(sessionToken: string) {
  return rpc<{
    outcome: string;
    sanctions?: Array<{
      sanctionId: string;
      targetType: string;
      sanctionType: string;
      durationDays?: number;
      effectiveFrom: string;
      effectiveUntil?: string | null;
      reason: string;
      status: string;
    }>;
    appeals?: Array<{
      appealId: string;
      sanctionId: string;
      appealReason: string;
      status: string;
      submittedAt: string;
      decision?: {
        decision: string;
        reason: string;
        decidedAt: string;
      } | null;
    }>;
  }>("read_user_sanctions_and_appeals_v1", {
    p_token_hash: hash(sessionToken),
  });
}

export async function readAdminEnforcementDashboard(adminSessionToken: string) {
  return rpc<{
    outcome: string;
    reports?: Array<{
      id: string;
      reporterRole: string;
      targetType: string;
      targetId: string;
      category: string;
      reasonText: string;
      evidenceUrl?: string | null;
      createdAt: string;
    }>;
    sanctions?: Array<{
      id: string;
      targetType: string;
      targetId: string;
      sanctionType: string;
      durationDays?: number | null;
      effectiveUntil?: string | null;
      reason: string;
      status: string;
      createdAt: string;
    }>;
    appeals?: Array<{
      id: string;
      sanctionId: string;
      appellantType: string;
      appealReason: string;
      evidenceUrl?: string | null;
      status: string;
      submittedAt: string;
      decision?: {
        decision: string;
        reason: string;
        decidedAt: string;
      } | null;
    }>;
    metrics?: {
      totalReports: number;
      activeSanctions: number;
      pendingAppeals: number;
      totalMeetings: number;
      disputedMeetings: number;
    };
  }>("read_admin_enforcement_dashboard_v1", {
    p_admin_token_hash: hash(adminSessionToken),
  });
}
