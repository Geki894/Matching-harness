import "server-only";

import { createHash, createHmac, timingSafeEqual } from "node:crypto";

export const runtime = "nodejs";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function configuredRpc() {
  const base = process.env.SUPABASE_URL?.replace(/\/$/, "");
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!base || !key) return undefined;
  return { base: `${base}/rest/v1/rpc`, key };
}

async function rpc<T>(name: string, body: Record<string, unknown>) {
  const config = configuredRpc();
  if (!config) throw new Error("OUTBOX_RPC_NOT_CONFIGURED");
  const response = await fetch(`${config.base}/${name}`, {
    method: "POST",
    headers: {
      apikey: config.key,
      Authorization: `Bearer ${config.key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(body),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`OUTBOX_RPC_${response.status}`);
  return (await response.json()) as T;
}

function validSignature(timestamp: string, nonce: string, signature: string) {
  const secret = process.env.OUTBOX_CRON_SECRET;
  if (
    !secret ||
    !/^\d{10,16}$/.test(timestamp) ||
    !/^[A-Za-z0-9_-]{16,128}$/.test(nonce)
  ) {
    return false;
  }
  const expected = createHmac("sha256", secret)
    .update(`${timestamp}.${nonce}.outbox`)
    .digest("hex");
  if (!/^[a-f0-9]{64}$/i.test(signature)) return false;
  return timingSafeEqual(
    Buffer.from(expected, "hex"),
    Buffer.from(signature, "hex"),
  );
}

export async function POST(request: Request) {
  const timestamp = request.headers.get("x-mentor-booking-timestamp") ?? "";
  const nonce = request.headers.get("x-mentor-booking-nonce") ?? "";
  const signature = request.headers.get("x-mentor-booking-signature") ?? "";
  if (!validSignature(timestamp, nonce, signature)) {
    return Response.json({ outcome: "FORBIDDEN" }, { status: 401 });
  }

  try {
    const claim = await rpc<{ outcome: string; leaseToken?: string }>(
      "claim_outbox_worker",
      {
        p_nonce_hash: hash(nonce),
        p_invoked_at: new Date(Number(timestamp)).toISOString(),
        p_lease_seconds: 60,
      },
    );
    if (claim.outcome !== "LEASED" || !claim.leaseToken) {
      return Response.json({ outcome: claim.outcome }, { status: 202 });
    }
    try {
      const processed = await rpc<number>("process_fake_outbox", {
        p_limit: 20,
      });
      return Response.json({ outcome: "PROCESSED", processed });
    } finally {
      await rpc("release_outbox_worker", {
        p_lease_token: claim.leaseToken,
      }).catch(() => undefined);
    }
  } catch {
    return Response.json({ outcome: "UNAVAILABLE" }, { status: 503 });
  }
}
