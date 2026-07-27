"use server";
import { isSyntacticallyValidEmail } from "../../../src/modules/identity/application/s01_3/otp-service";
import {
  issueFakeOtp,
  verifyFakeOtp,
} from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
export type OtpActionState = {
  status: "idle" | "sent" | "verified" | "error";
  message: string;
};
export async function requestOtp(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  if (!isSyntacticallyValidEmail(email))
    return { status: "error", message: "Hãy nhập một địa chỉ email hợp lệ." };
  return issueFakeOtp(email) === "ISSUED"
    ? {
        status: "sent",
        message: "Mã OTP đã được tạo qua adapter demo. Hãy nhập mã 6 chữ số.",
      }
    : { status: "error", message: "Bạn vừa yêu cầu mã. Vui lòng chờ 60 giây." };
}
export async function verifyOtp(
  _: OtpActionState,
  formData: FormData,
): Promise<OtpActionState> {
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  const code = String(formData.get("otp") ?? "");
  return verifyFakeOtp(email, code) === "VERIFIED"
    ? {
        status: "verified",
        message: "Email đã được xác minh. Hãy chọn ngữ cảnh làm việc.",
      }
    : {
        status: "error",
        message: "Mã không hợp lệ, đã hết hạn hoặc đã được dùng.",
      };
}
