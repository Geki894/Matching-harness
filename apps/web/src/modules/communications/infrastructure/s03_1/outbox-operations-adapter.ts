import "server-only";
import { createHash } from "node:crypto";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function config() {
  const base = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!base || !key) throw new Error("OUTBOX_OPERATIONS_NOT_CONFIGURED");
  return { url: `${base.replace(/\/$/, "")}/rest/v1/rpc`, key };
}

async function rpc<T>(name: string, body: Record<string, unknown>) {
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
  if (!response.ok) throw new Error(`OUTBOX_OPERATIONS_RPC_${response.status}`);
  return (await response.json()) as T;
}

export function readOutboxOperations(adminToken: string) {
  return rpc<{ outcome: string; deadLetters?: Array<Record<string, unknown>> }>(
    "read_outbox_operations",
    { p_admin_token_hash: hash(adminToken) },
  );
}

export function resolveDeadLetter(input: {
  adminToken: string;
  deadLetterId: string;
  decision: "ACKNOWLEDGE" | "REQUEUE" | "SUPERSEDE";
  reason: string;
}) {
  return rpc<string>("resolve_dead_letter", {
    p_admin_token_hash: hash(input.adminToken),
    p_dead_letter_id: input.deadLetterId,
    p_decision: input.decision,
    p_reason: input.reason,
  });
}
