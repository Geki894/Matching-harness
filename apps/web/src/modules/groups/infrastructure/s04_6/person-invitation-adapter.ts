import "server-only";

import { createHash } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function config() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("PERSON_INVITATION_ADAPTER_NOT_CONFIGURED");
  return { url: `${url.replace(/\/$/, "")}/rest/v1/rpc`, key };
}

export async function issuePersonInvitation(input: {
  adminToken: string;
  email: string;
  targetKind: "LEADER" | "MENTOR" | "NHA_DAU_TU";
  token: string;
}) {
  const { url, key } = config();
  const response = await fetch(`${url}/issue_person_invitation`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      p_admin_token_hash: hash(input.adminToken),
      p_email: input.email.trim().toLowerCase(),
      p_target_kind: input.targetKind,
      p_token_hash: hash(input.token),
    }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`PERSON_INVITATION_RPC_${response.status}`);
  return (await response.json()) as { outcome: string; invitationId?: string };
}

export async function readPersonInvitationQueue(adminToken: string) {
  const { url, key } = config();
  const response = await fetch(`${url}/read_person_invitation_queue`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ p_admin_token_hash: hash(adminToken) }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`PERSON_INVITATION_RPC_${response.status}`);
  return (await response.json()) as {
    outcome: string;
    invitations?: Array<{
      id: string;
      email: string;
      targetKind: string;
      status: string;
      deliveryStatus: string;
      expiresAt: string;
    }>;
  };
}

export async function recordPersonInvitationDelivery(input: {
  adminToken: string;
  invitationId: string;
  providerReceipt: string;
  outcome: "ACCEPTED" | "REJECTED";
}) {
  const { url, key } = config();
  const response = await fetch(`${url}/record_person_invitation_delivery`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      p_admin_token_hash: hash(input.adminToken),
      p_invitation_id: input.invitationId,
      p_provider_receipt: input.providerReceipt,
      p_outcome: input.outcome,
    }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`PERSON_INVITATION_RPC_${response.status}`);
  return (await response.json()) as string;
}

export async function claimPersonInvitation(input: {
  proofId: string;
  proof: string;
  token: string;
  onboardingToken: string;
}) {
  const { url, key } = config();
  const response = await fetch(`${url}/claim_person_invitation`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      p_proof_id: input.proofId,
      p_proof_hash: hash(input.proof),
      p_token_hash: hash(input.token),
      p_onboarding_token_hash: hash(input.onboardingToken),
    }),
    cache: "no-store",
  });
  if (!response.ok)
    throw new Error(`PERSON_INVITATION_CLAIM_RPC_${response.status}`);
  return (await response.json()) as string;
}
