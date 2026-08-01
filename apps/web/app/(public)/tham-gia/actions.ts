"use server";
import { cookies } from "next/headers";
import { randomBytes } from "node:crypto";
import {
  issueReservedOtp,
  verifyReservedOtp,
} from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { sendBrevoDemoEmail } from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";
import { claimPersonInvitation } from "../../../src/modules/groups/infrastructure/s04_6/person-invitation-adapter";

export async function requestInviteOtp(
  _: { message: string; sent?: boolean },
  form: FormData,
) {
  const email = String(form.get("email") ?? "")
    .trim()
    .toLowerCase();
  if (!/^\S+@\S+\.\S+$/.test(email))
    return { message: "Hãy nhập email hợp lệ." };
  const result = await issueReservedOtp(email);
  if (result.outcome === "RESEND_TOO_SOON") {
    return {
      message:
        "Bạn vừa nhận mã OTP. Vui lòng chờ ít nhất 60 giây trước khi gửi lại.",
    };
  }
  if (result.outcome === "RATE_LIMITED") {
    return {
      message:
        "Email này đã dùng hết 5 lượt gửi OTP trong một giờ. Hãy chờ hết cửa sổ giới hạn rồi thử lại.",
    };
  }
  if (result.outcome !== "ISSUED") {
    return { message: "Không thể tạo mã OTP lúc này. Hãy thử lại sau." };
  }
  const mail = await sendBrevoDemoEmail({
    recipient: email,
    subject: "Mentor Booking · Mã xác minh lời mời",
    textContent: `Mã OTP của bạn là ${result.code}. Mã có hiệu lực 10 phút.`,
    htmlContent: `<p>Mã OTP của bạn là <strong>${result.code}</strong>.</p>`,
  });
  return mail.outcome === "ACCEPTED"
    ? { message: "Mã OTP đã được gửi đến email của bạn.", sent: true }
    : {
        message: "Không thể gửi OTP thật đến email này trong môi trường demo.",
      };
}

export async function claimInvite(
  _: { message: string; claimed?: boolean },
  form: FormData,
) {
  const email = String(form.get("email") ?? "")
    .trim()
    .toLowerCase();
  const token = String(form.get("token") ?? "");
  const otp = String(form.get("otp") ?? "");
  try {
    const proof = await verifyReservedOtp(email, otp);
    if (proof.outcome !== "VERIFIED" || !proof.proofId || !proof.proof)
      return { message: "Mã OTP không hợp lệ hoặc đã hết hạn." };
    const onboardingToken = randomBytes(32).toString("base64url");
    const outcome = await claimPersonInvitation({
      proofId: proof.proofId,
      proof: proof.proof,
      token,
      onboardingToken,
    });
    if (outcome === "CLAIMED_NO_AUTHORITY") {
      (await cookies()).set(
        "mentor_booking_professional_onboarding",
        onboardingToken,
        {
          httpOnly: true,
          sameSite: "lax",
          secure: process.env.NODE_ENV === "production",
          maxAge: 24 * 60 * 60,
          path: "/",
        },
      );
      return {
        claimed: true,
        message:
          "Đã xác nhận mailbox. Bạn có thể hoàn thiện hồ sơ trong cùng phiên xác minh này.",
      };
    }
    return {
      message: "Lời mời không hợp lệ, đã hết hạn hoặc email không khớp.",
    };
  } catch {
    return { message: "Không thể xác nhận lời mời lúc này." };
  }
}
