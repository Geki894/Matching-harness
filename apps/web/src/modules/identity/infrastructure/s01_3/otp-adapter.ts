import "server-only";
import { createHash, randomBytes } from "node:crypto";
import { isValidTotpCode } from "../../application/s01_4/totp";
import {
  decryptTotpSecret,
  encryptTotpSecret,
} from "../s01_4/totp-secret-crypto";
const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");
function config() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("OTP_ADAPTER_NOT_CONFIGURED");
  return { url: `${url.replace(/\/$/, "")}/rest/v1/rpc`, key };
}
async function rpc<T>(
  name: string,
  body: Record<string, string | number | string[] | null>,
): Promise<T> {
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

export async function readProfessionalDraftFromProof(input: {
  proofId: string;
  proof: string;
}) {
  return rpc<{
    outcome: "DRAFT" | "NO_DRAFT" | "FORBIDDEN";
    profileId?: string;
    profileType?: "MENTOR" | "INVESTOR";
    version?: number;
  }>("read_professional_draft_from_proof", {
    p_proof_id: input.proofId,
    p_proof_hash: hash(input.proof),
  });
}

export async function readProfessionalDraftFromOnboardingSession(
  token: string,
) {
  return rpc<{
    outcome: "DRAFT" | "NO_DRAFT" | "FORBIDDEN";
    profileId?: string;
    profileType?: "MENTOR" | "INVESTOR";
    version?: number;
  }>("read_professional_draft_from_onboarding_session", {
    p_token_hash: hash(token),
  });
}

export async function createProfessionalDraftFromProof(input: {
  proofId: string;
  proof: string;
  profileType: "MENTOR" | "INVESTOR";
}) {
  return rpc<{ outcome: string; profileId?: string }>(
    "create_professional_draft_from_proof",
    {
      p_proof_id: input.proofId,
      p_proof_hash: hash(input.proof),
      p_profile_type: input.profileType,
    },
  );
}

export async function createProfessionalDraftFromOnboardingSession(input: {
  token: string;
  profileType: "MENTOR" | "INVESTOR";
}) {
  return rpc<{ outcome: string; profileId?: string }>(
    "create_professional_draft_from_onboarding_session",
    { p_token_hash: hash(input.token), p_profile_type: input.profileType },
  );
}

export async function submitProfessionalProfileFromProof(input: {
  proofId: string;
  proof: string;
  profileId: string;
  displayName: string;
  organization: string;
  title: string;
  bio: string;
  interests: string;
  evidenceUrl: string;
  expectedVersion: number;
}) {
  return rpc<string>("submit_professional_profile_from_proof", {
    p_proof_id: input.proofId,
    p_proof_hash: hash(input.proof),
    p_profile_id: input.profileId,
    p_display_name: input.displayName,
    p_organization: input.organization,
    p_title: input.title,
    p_bio: input.bio,
    p_interests: input.interests,
    p_evidence_url: input.evidenceUrl,
    p_expected_version: String(input.expectedVersion),
  });
}

export async function submitProfessionalProfileFromOnboardingSession(input: {
  token: string;
  profileId: string;
  displayName: string;
  organization: string;
  title: string;
  bio: string;
  interests: string;
  evidenceUrl: string;
  expectedVersion: number;
}) {
  return rpc<string>("submit_professional_profile_from_onboarding_session", {
    p_token_hash: hash(input.token),
    p_profile_id: input.profileId,
    p_display_name: input.displayName,
    p_organization: input.organization,
    p_title: input.title,
    p_bio: input.bio,
    p_interests: input.interests,
    p_evidence_url: input.evidenceUrl,
    p_expected_version: String(input.expectedVersion),
  });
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

export async function readCurrentAccountSummary(token: string) {
  return rpc<{
    outcome: string;
    email?: string;
    role?: string;
    contextKey?: string;
    displayName?: string;
  }>("read_current_account_summary", { p_token_hash: hash(token) });
}

export type OwnProfessionalProfile = {
  id: string;
  type: "MENTOR" | "INVESTOR";
  displayName: string;
  organization: string;
  title: string;
  bio: string;
  interests: string;
  status: string;
  acceptingRequests: boolean;
  version: number;
  taxonomyCodes: string[];
};

export type ProfessionalTaxonomy = {
  code: string;
  label: string;
  kind: "NGANH" | "CHUYEN_MON" | "QUAN_TAM";
};

export async function readOwnProfessionalProfile(token: string) {
  return rpc<{
    outcome: string;
    profile?: OwnProfessionalProfile;
    taxonomy?: ProfessionalTaxonomy[];
  }>("read_own_professional_profile", { p_token_hash: hash(token) });
}

export async function updateOwnProfessionalProfile(input: {
  token: string;
  expectedVersion: number;
  displayName: string;
  organization: string;
  title: string;
  bio: string;
  interests: string;
  taxonomyCodes: string[];
}) {
  return rpc<string>("update_own_professional_profile", {
    p_token_hash: hash(input.token),
    p_expected_version: input.expectedVersion,
    p_display_name: input.displayName,
    p_organization: input.organization,
    p_title: input.title,
    p_bio: input.bio,
    p_interests: input.interests,
    p_taxonomy_codes: input.taxonomyCodes,
  });
}

export async function revokeAppSession(token: string, everyDevice = false) {
  return rpc<string>(
    everyDevice ? "revoke_all_app_sessions" : "revoke_current_app_session",
    { p_token_hash: hash(token) },
  );
}

export async function verifyPrivilegedLogin(input: {
  email: string;
  password: string;
  totp: string;
  token: string;
}) {
  const ciphertext = await rpc<string | null>(
    "get_privileged_totp_ciphertext",
    {
      p_email: input.email,
    },
  );
  const secret = ciphertext ? decryptTotpSecret(ciphertext) : null;
  if (secret && !isValidTotpCode(secret, input.totp)) {
    return { outcome: "FORBIDDEN" };
  }
  return rpc<{ outcome: string; contextKey?: string; role?: string }>(
    "verify_privileged_password",
    {
      p_email: input.email,
      p_password: input.password,
      p_totp_hash: secret ? "SERVER_TOTP_VERIFIED" : hash(input.totp),
      p_token_hash: hash(input.token),
    },
  );
}

export async function activatePrivilegedInvitation(input: {
  email: string;
  token: string;
  password: string;
  totpSecret: string;
  recoveryCode: string;
}) {
  return rpc<string>("activate_privileged_invitation", {
    p_email: input.email,
    p_token_hash: hash(input.token),
    p_password_hash: input.password,
    p_totp_secret: encryptTotpSecret(input.totpSecret),
    p_recovery_code_hash: hash(input.recoveryCode),
  });
}

export async function resolvePrivilegedSession(token: string) {
  return rpc<{ outcome: string; contextKey?: string; role?: string }>(
    "resolve_privileged_session",
    { p_token_hash: hash(token) },
  );
}

export async function issueAdminInvitation(input: {
  adminToken: string;
  email: string;
  invitationToken: string;
}) {
  return rpc<{ outcome: string; invitationId?: string }>(
    "issue_admin_invitation_from_session",
    {
      p_token_hash: hash(input.adminToken),
      p_email: input.email,
      p_invitation_token_hash: hash(input.invitationToken),
    },
  );
}
