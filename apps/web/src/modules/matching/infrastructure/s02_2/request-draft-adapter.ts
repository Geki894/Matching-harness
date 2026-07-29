import "server-only";

import { createHash } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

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

export async function createMatchingDraft(input: {
  sessionToken: string;
  title: string;
  domainCode: string;
  description: string;
  requestedParticipantType: "MENTOR" | "NHA_DAU_TU";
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
