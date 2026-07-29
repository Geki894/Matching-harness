import "server-only";
import { createHash, randomBytes } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");
async function rpc<T>(name: string, body: Record<string, string>) {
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
