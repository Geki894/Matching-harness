"use server";

import { randomBytes } from "node:crypto";
import { isValidTotpCode } from "../../../../src/modules/identity/application/s01_4/totp";
import { activatePrivilegedInvitation } from "../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";

export type ActivationState = {
  status: "idle" | "error" | "activated";
  message: string;
  recoveryCode?: string;
};

export async function activateQuanTri(
  _: ActivationState,
  formData: FormData,
): Promise<ActivationState> {
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  const token = String(formData.get("token") ?? "").trim();
  const password = String(formData.get("password") ?? "");
  const confirmPassword = String(formData.get("confirmPassword") ?? "");
  const totpSecret = String(formData.get("totpSecret") ?? "");
  const totp = String(formData.get("totp") ?? "");

  if (
    !email ||
    !token ||
    password.length < 10 ||
    password !== confirmPassword
  ) {
    return {
      status: "error",
      message: "Hãy nhập email, mã lời mời và mật khẩu từ 10 ký tự khớp nhau.",
    };
  }

  if (!isValidTotpCode(totpSecret, totp)) {
    return {
      status: "error",
      message: "Mã Authenticator chưa hợp lệ. Hãy thêm secret key rồi thử lại.",
    };
  }

  try {
    const recoveryCode = randomBytes(18).toString("base64url");
    const outcome = await activatePrivilegedInvitation({
      email,
      token,
      password,
      totpSecret,
      recoveryCode,
    });
    if (outcome !== "ACTIVATED") {
      return {
        status: "error",
        message: "Lời mời không hợp lệ, đã hết hạn hoặc đã được sử dụng.",
      };
    }
    return {
      status: "activated",
      message:
        "Đã kích hoạt tài khoản quản trị. Lưu recovery code trước khi rời trang này.",
      recoveryCode,
    };
  } catch {
    return {
      status: "error",
      message: "Không thể kích hoạt tài khoản quản trị ở thời điểm này.",
    };
  }
}
