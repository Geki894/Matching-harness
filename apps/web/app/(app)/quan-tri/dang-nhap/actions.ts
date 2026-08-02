"use server";

import { cookies } from "next/headers";
import { randomBytes } from "node:crypto";
import { redirect } from "next/navigation";
import {
  revokeAppSession,
  verifyPrivilegedLogin,
} from "../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";

export async function loginQuanTri(_: { message: string }, formData: FormData) {
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  const password = String(formData.get("password") ?? "");
  const totp = String(formData.get("totp") ?? "");

  if (!email || !password || !/^\d{6}$/.test(totp)) {
    return { message: "Vui lòng nhập đủ email, mật khẩu và mã 6 chữ số." };
  }

  try {
    const token = randomBytes(32).toString("base64url");
    const result = await verifyPrivilegedLogin({
      email,
      password,
      totp,
      token,
    });

    if (result.outcome !== "AUTHORIZED") {
      return {
        message: "Thông tin quản trị không hợp lệ hoặc chưa được kích hoạt.",
      };
    }

    const jar = await cookies();
    const ordinaryToken = jar.get("mentor_booking_session")?.value;
    if (ordinaryToken) {
      await revokeAppSession(ordinaryToken).catch(() => undefined);
      jar.delete("mentor_booking_session");
    }
    jar.set("mentor_booking_admin_session", token, {
      httpOnly: true,
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
      maxAge: 8 * 60 * 60,
      path: "/",
    });
  } catch {
    return { message: "Không thể xác thực quản trị ở thời điểm này." };
  }

  redirect("/quan-tri");
}
