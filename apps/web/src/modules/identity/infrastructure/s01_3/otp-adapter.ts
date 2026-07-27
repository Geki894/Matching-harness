import "server-only";
import { createHash, randomBytes } from "node:crypto";
const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");
function config() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("OTP_ADAPTER_NOT_CONFIGURED");
  return { url: `${url.replace(/\/$/, "")}/rest/v1/rpc`, key };
}
async function rpc<T>(name: string, body: Record<string, string>): Promise<T> {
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
  if (!response.ok) throw new Error(`OTP_RPC_${response.status}`);
  return (await response.json()) as T;
}
export async function issueReservedOtp(email: string) {
  const nonce = randomBytes(32).toString("hex");
  const code = String(Math.floor(Math.random() * 1_000_000)).padStart(6, "0");
  await rpc("reserve_course_otp", {
    p_email: email,
    p_nonce_hash: hash(nonce),
  });
  const outcome = await rpc("issue_course_otp", {
    p_email: email,
    p_otp_hash: hash(code),
    p_nonce_hash: hash(nonce),
  });
  return { outcome, code };
}
export async function verifyReservedOtp(email: string, code: string) {
  const proof = randomBytes(32).toString("hex");
  const result = await rpc<{ outcome: string; proofId?: string }>(
    "verify_course_otp",
    {
      p_email: email,
      p_otp_hash: hash(code),
      p_session_proof_hash: hash(proof),
    },
  );
  return { ...result, proof };
}
export async function resolveCourseContexts(email: string) {
  return rpc<Array<{ id: string; label: string; role: string }>>(
    "resolve_course_contexts",
    { p_email: email },
  );
}

export async function createCourseSession(input: {
  proofId: string;
  proof: string;
  contextId: string;
  token: string;
}) {
  return rpc<{ outcome: string; contextKey?: string; role?: string }>(
    "create_ordinary_session_from_proof",
    {
      p_proof_id: input.proofId,
      p_proof_hash: hash(input.proof),
      p_role_assignment_id: input.contextId,
      p_token_hash: hash(input.token),
    },
  );
}

export async function resolveCourseSession(token: string) {
  return rpc<{ outcome: string; contextKey?: string; role?: string }>(
    "resolve_ordinary_session",
    { p_token_hash: hash(token) },
  );
}

export async function verifyPrivilegedLogin(input: {
  email: string;
  password: string;
  totp: string;
  token: string;
}) {
  return rpc<{ outcome: string; contextKey?: string; role?: string }>(
    "verify_privileged_password",
    {
      p_email: input.email,
      p_password: input.password,
      p_totp_hash: hash(input.totp),
      p_token_hash: hash(input.token),
    },
  );
}
