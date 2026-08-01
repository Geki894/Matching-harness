import "server-only";
import { createHash, randomBytes } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");
async function rpc<T>(name: string, body: Record<string, unknown>) {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("GROUPS_ADAPTER_NOT_CONFIGURED");
  const response = await fetch(
    `${url.replace(/\/$/, "")}/rest/v1/rpc/${name}`,
    {
      method: "POST",
      headers: {
        apikey: key,
        Authorization: `Bearer ${key}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
      cache: "no-store",
    },
  );
  if (!response.ok) throw new Error(`GROUPS_RPC_${response.status}`);
  return response.json() as Promise<T>;
}
export type LeaderRoster = {
  outcome: string;
  groupCode?: string;
  groupName?: string;
  members?: Array<{ email: string; name: string; role: string }>;
};
export const readLeaderRoster = (sessionToken: string) =>
  rpc<LeaderRoster>("read_leader_roster", { p_token_hash: hash(sessionToken) });
export async function createLeaderTransfer(
  sessionToken: string,
  targetEmail: string,
) {
  const claimHash = hash(randomBytes(32).toString("base64url"));
  return rpc<{ outcome: string; transferId?: string; expiresAt?: string }>(
    "create_leader_transfer",
    {
      p_token_hash: hash(sessionToken),
      p_target_email: targetEmail,
      p_claim_hash: claimHash,
    },
  );
}
export const claimLeaderTransfer = (input: {
  transferId: string;
  proofId: string;
  proof: string;
}) =>
  rpc<string>("claim_leader_transfer_from_proof", {
    p_transfer_id: input.transferId,
    p_proof_id: input.proofId,
    p_proof_hash: input.proof,
  });

export type LeaderRosterProposalPreview = {
  sourceHash: string;
  rows: unknown[];
  issues: unknown[];
  groups: unknown[];
};

export const createLeaderRosterProposalPreview = (input: {
  sessionToken: string;
  mode: "SNAPSHOT" | "DELTA";
  preview: LeaderRosterProposalPreview;
}) =>
  rpc<{ outcome: string; proposalId?: string; expectedRevision?: number }>(
    "create_leader_roster_proposal_preview",
    {
      p_token_hash: hash(input.sessionToken),
      p_mode: input.mode,
      p_source_hash: input.preview.sourceHash,
      p_parser_version: "roster-v1",
      p_schema_version: "roster-template-v1",
      p_preview: input.preview,
    },
  );

export const submitLeaderRosterProposal = (input: {
  sessionToken: string;
  proposalId: string;
}) =>
  rpc<string>("submit_leader_roster_proposal", {
    p_token_hash: hash(input.sessionToken),
    p_proposal_id: input.proposalId,
  });

export const readLeaderRosterProposalQueue = (adminToken: string) =>
  rpc<{
    outcome: string;
    proposals?: Array<{
      id: string;
      groupCode: string;
      mode: string;
      rows: number;
      submittedAt: string;
    }>;
  }>("read_leader_roster_proposal_queue", {
    p_admin_token_hash: hash(adminToken),
  });

export const reviewLeaderRosterProposal = (input: {
  adminToken: string;
  proposalId: string;
  decision: "APPROVE" | "REJECT";
  reason: string;
}) =>
  rpc<string>("review_leader_roster_proposal", {
    p_admin_token_hash: hash(input.adminToken),
    p_proposal_id: input.proposalId,
    p_decision: input.decision,
    p_reason: input.reason,
  });
