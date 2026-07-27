"use client";

import { useActionState, useState } from "react";
import { loginQuanTri } from "./actions";

export default function QuanTriDangNhapPage() {
  const [stage, setStage] = useState<"password" | "totp">("password");
  const [state, action] = useActionState(loginQuanTri, { message: "" });
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">CỔNG QUẢN TRỊ</p>
        <h1>
          {stage === "password"
            ? "Xác thực quản trị viên"
            : "Nhập mã Authenticator"}
        </h1>
        <p>
          {stage === "password"
            ? "Dùng email được cấp quyền và mật khẩu riêng."
            : "Nhập mã gồm 6 chữ số từ ứng dụng Authenticator."}
        </p>
        <form action={stage === "password" ? () => setStage("totp") : action}>
          {stage === "password" ? (
            <>
              <label>
                Email
                <input name="email" type="email" required />
              </label>
              <label>
                Mật khẩu
                <input name="password" type="password" required />
              </label>
            </>
          ) : (
            <label>
              Mã xác thực
              <input
                name="totp"
                inputMode="numeric"
                pattern="[0-9]{6}"
                required
              />
            </label>
          )}
          <button type="submit">
            {stage === "password" ? "Tiếp tục" : "Đăng nhập quản trị"}
          </button>
        </form>
        {state.message ? <p role="status">{state.message}</p> : null}
      </section>
    </main>
  );
}
