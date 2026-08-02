"use server";
import { cookies } from "next/headers";
import { randomBytes } from "node:crypto";
import { isSyntacticallyValidEmail } from "../../../src/modules/identity/application/s01_3/otp-service";
import {
  createProfessionalDraftFromProof,
  createProfessionalDraftFromOnboardingSession,
  createCourseSession,
  issueReservedOtp,
  readProfessionalDraftFromProof,
  readProfessionalDraftFromOnboardingSession,
  revokeAppSession,
  resolveCourseContexts,
  submitProfessionalProfileFromProof,
  submitProfessionalProfileFromOnboardingSession,
  verifyReservedOtp,
} from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { sendBrevoDemoEmail } from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";

const OTP_PROOF_COOKIE = "mentor_booking_otp_proof";
const PROFESSIONAL_ONBOARDING_COOKIE = "mentor_booking_professional_onboarding";
const SESSION_COOKIE = "mentor_booking_session";
export type OtpActionState = {
  status: "idle" | "sent" | "verified" | "error";
  message: string;
  demoCode?: string;
  contexts?: Array<{ id: string; label: string; role: string }>;
  professionalDraft?: {
    profileId: string;
    profileType: "MENTOR" | "INVESTOR";
    version: number;
  };
  profileSubmitted?: boolean;
  profileActive?: boolean;
  destination?: string;
};

async function clearOtpProof() {
  (await cookies()).delete(OTP_PROOF_COOKIE);
}

async function issueContextSession(contextId: string): Promise<OtpActionState> {
  const jar = await cookies();
  const [proofId, proof] = String(jar.get(OTP_PROOF_COOKIE)?.value ?? "").split(
    ".",
  );
  if (!proofId || !proof)
    return {
      status: "error",
      message: "Phiên xác minh đã hết hạn. Hãy yêu cầu một mã OTP mới.",
    };
  const token = randomBytes(32).toString("base64url");
  const result = await createCourseSession({
    proofId,
    proof,
    contextId,
    token,
  });
  if (result.outcome !== "AUTHORIZED") {
    await clearOtpProof();
    return {
      status: "error",
      message: "Không thể cấp phiên làm việc. Hãy xác minh lại email.",
    };
  }
  const adminToken = jar.get("mentor_booking_admin_session")?.value;
  if (adminToken) {
    await revokeAppSession(adminToken).catch(() => undefined);
    jar.delete("mentor_booking_admin_session");
  }
  jar.set(SESSION_COOKIE, token, {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    maxAge: 7 * 24 * 60 * 60,
    path: "/",
  });
  await clearOtpProof();
  return {
    status: "verified",
    message: `Đã vào ngữ cảnh ${result.contextKey ?? "đã chọn"}.`,
    destination:
      result.role === "MENTOR" || result.role === "INVESTOR"
        ? "/loi-moi"
        : "/cong-viec",
  };
}
export async function requestOtp(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  if (!isSyntacticallyValidEmail(email))
    return { status: "error", message: "Hãy nhập một địa chỉ email hợp lệ." };
  try {
    const result = await issueReservedOtp(email);
    if (
      result.outcome === "ISSUED" &&
      process.env.BREVO_LIVE_EGRESS_ENABLED === "true"
    ) {
      const delivery = await sendBrevoDemoEmail({
        recipient: email,
        subject: "Mentor Booking · Mã xác minh đăng nhập",
        textContent: `Mã xác minh Mentor Booking của bạn là ${result.code}. Mã có hiệu lực trong 10 phút. Không cung cấp mã này cho bất kỳ ai.`,
        htmlContent: `<p>Mã xác minh Mentor Booking của bạn là <strong>${result.code}</strong>.</p><p>Mã có hiệu lực trong 10 phút. Không cung cấp mã này cho bất kỳ ai.</p>`,
      });
      if (delivery.outcome !== "ACCEPTED") {
        return {
          status: "error",
          message:
            "Không thể gửi mã OTP thật đến email này trong môi trường demo. Hãy dùng email nằm trong allowlist.",
        };
      }
    }
    return result.outcome === "ISSUED"
      ? {
          status: "sent",
          message:
            "Mã OTP đã được gửi qua adapter server-only. Hãy nhập mã 6 chữ số.",
          ...(process.env.COURSE_DEMO_OTP_ECHO === "true"
            ? { demoCode: result.code }
            : {}),
        }
      : result.outcome === "RESEND_TOO_SOON"
        ? {
            status: "error",
            message: "Vui lòng chờ ít nhất 60 giây trước khi gửi lại mã OTP.",
          }
        : {
            status: "error",
            message: "Bạn đã chạm quota OTP. Vui lòng thử lại sau.",
          };
  } catch {
    return {
      status: "error",
      message: "Dịch vụ xác minh chưa được cấu hình hoặc đang không khả dụng.",
    };
  }
}
export async function verifyOtp(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  const code = String(formData.get("otp") ?? "");
  const professionalFlow =
    String(formData.get("flow") ?? "") === "professional";
  try {
    const verified = await verifyReservedOtp(email, code);
    if (verified.outcome !== "VERIFIED" || !verified.proofId)
      return {
        status: "error",
        message: "Mã không hợp lệ, đã hết hạn hoặc đã được dùng.",
      };
    const contexts = await resolveCourseContexts(email);
    const jar = await cookies();
    jar.set(OTP_PROOF_COOKIE, `${verified.proofId}.${verified.proof}`, {
      httpOnly: true,
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
      maxAge: 10 * 60,
      path: "/",
    });
    const draft = await readProfessionalDraftFromProof({
      proofId: verified.proofId,
      proof: verified.proof,
    });
    if (
      draft.outcome === "DRAFT" &&
      draft.profileId &&
      draft.profileType &&
      typeof draft.version === "number"
    ) {
      return {
        status: "verified",
        message:
          "Email đã xác minh. Hãy hoàn thiện hồ sơ chuyên môn trước khi chờ Admin duyệt.",
        contexts,
        professionalDraft: {
          profileId: draft.profileId,
          profileType: draft.profileType,
          version: draft.version,
        },
      };
    }
    if (professionalFlow) {
      return {
        status: "verified",
        message:
          "Email đã xác minh. Chọn loại hồ sơ chuyên môn để gửi Admin xem xét.",
        contexts,
      };
    }
    if (contexts.length === 0) {
      return {
        status: "verified",
        message: "Email đã xác minh nhưng chưa có ngữ cảnh làm việc.",
        contexts,
      };
    }
    if (contexts.length === 1) {
      const session = await issueContextSession(contexts[0].id);
      return { ...session, contexts };
    }
    return {
      status: "verified",
      message: "Email đã được xác minh. Hãy chọn ngữ cảnh làm việc.",
      contexts,
    };
  } catch {
    return {
      status: "error",
      message: "Không thể xác minh OTP ở thời điểm này.",
    };
  }
}

async function readOtpProofCookie() {
  return String((await cookies()).get(OTP_PROOF_COOKIE)?.value ?? "").split(
    ".",
  );
}

async function readProfessionalOnboardingCookie() {
  return String(
    (await cookies()).get(PROFESSIONAL_ONBOARDING_COOKIE)?.value ?? "",
  );
}

export async function createProfessionalDraft(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  const onboardingToken = await readProfessionalOnboardingCookie();
  const [proofId, proof] = await readOtpProofCookie();
  const profileType = String(formData.get("profileType") ?? "");
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  if (
    (!onboardingToken && (!proofId || !proof)) ||
    !["MENTOR", "INVESTOR"].includes(profileType)
  ) {
    return {
      status: "error",
      message: "Phiên xác minh đã hết hạn. Hãy nhận OTP mới.",
    };
  }
  let result: { outcome: string; profileId?: string };
  try {
    result = onboardingToken
      ? await createProfessionalDraftFromOnboardingSession({
          token: onboardingToken,
          profileType: profileType as "MENTOR" | "INVESTOR",
        })
      : await createProfessionalDraftFromProof({
          proofId,
          proof,
          profileType: profileType as "MENTOR" | "INVESTOR",
        });
  } catch {
    return {
      status: "error",
      message:
        "Không thể tạo hồ sơ chuyên môn lúc này. Hãy thử lại sau hoặc liên hệ Admin.",
    };
  }
  if (result.outcome === "DRAFT_CREATED") {
    const draft = onboardingToken
      ? await readProfessionalDraftFromOnboardingSession(onboardingToken)
      : await readProfessionalDraftFromProof({ proofId, proof });
    if (
      draft.outcome === "DRAFT" &&
      draft.profileId &&
      draft.profileType &&
      typeof draft.version === "number"
    ) {
      return {
        status: "verified",
        message: "Đã tạo bản nháp. Hoàn thiện hồ sơ và gửi Admin xét duyệt.",
        professionalDraft: {
          profileId: draft.profileId,
          profileType: draft.profileType,
          version: draft.version,
        },
      };
    }
  }
  return {
    status: "error",
    message: "Không thể tạo hồ sơ chuyên môn. Hãy xác minh lại email.",
  };
}

export async function submitProfessionalProfile(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  const onboardingToken = await readProfessionalOnboardingCookie();
  const [proofId, proof] = await readOtpProofCookie();
  if (!onboardingToken && (!proofId || !proof)) {
    return {
      status: "error",
      message: "Phiên xác minh đã hết hạn. Hãy nhận OTP mới.",
    };
  }
  const payload = {
    profileId: String(formData.get("profileId") ?? ""),
    displayName: String(formData.get("displayName") ?? ""),
    organization: String(formData.get("organization") ?? ""),
    title: String(formData.get("title") ?? ""),
    bio: String(formData.get("bio") ?? ""),
    interests: String(formData.get("interests") ?? ""),
    evidenceUrl: String(formData.get("evidenceUrl") ?? ""),
    expectedVersion: Number(formData.get("version")),
  };
  const result = onboardingToken
    ? await submitProfessionalProfileFromOnboardingSession({
        token: onboardingToken,
        ...payload,
      })
    : await submitProfessionalProfileFromProof({ proofId, proof, ...payload });
  if (!onboardingToken) await clearOtpProof();
  return result === "REQUESTED" || result === "ACTIVE"
    ? {
        status: "verified",
        profileSubmitted: true,
        profileActive: result === "ACTIVE",
        message:
          result === "ACTIVE"
            ? "Hồ sơ preapproval đã hoàn tất. Vai trò đã được kích hoạt và bạn có thể nhận lời mời."
            : "Hồ sơ đã được gửi. Admin sẽ xem xét trước khi cấp quyền nhận lời mời.",
      }
    : {
        status: "error",
        message:
          "Không thể gửi hồ sơ. Hãy xác minh lại email và kiểm tra các trường bắt buộc.",
      };
}

export async function selectContext(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  try {
    return await issueContextSession(String(formData.get("contextId") ?? ""));
  } catch {
    return {
      status: "error",
      message:
        "Không thể chọn ngữ cảnh ở thời điểm này. Hãy xác minh lại email.",
    };
  }
}
