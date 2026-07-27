"use client";

import { useActionState, useState } from "react";
import { loginQuanTri } from "./actions";

export default function QuanTriDangNhapPage() {
  const [stage, setStage] = useState<"password" | "totp">("password");
  const [credentials, setCredentials] = useState({ email: "", password: "" });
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
        <form
          action={stage === "password" ? () => setStage("totp") : action}
          className="admin-login-form"
        >
          {stage === "password" ? (
            <>
              <label>
                Email
                <input
                  name="email"
                  type="email"
                  autoComplete="username"
                  onChange={(event) =>
                    setCredentials((current) => ({
                      ...current,
                      email: event.target.value,
                    }))
                  }
                  required
                />
              </label>
              <label>
                Mật khẩu
                <input
                  name="password"
                  type="password"
                  autoComplete="current-password"
                  onChange={(event) =>
                    setCredentials((current) => ({
                      ...current,
                      password: event.target.value,
                    }))
                  }
                  required
                />
              </label>
            </>
          ) : (
            <>
              <input name="email" type="hidden" value={credentials.email} />
              <input
                name="password"
                type="hidden"
                value={credentials.password}
              />
              <label>
                Mã xác thực
                <input
                  name="totp"
                  inputMode="numeric"
                  pattern="[0-9]{6}"
                  autoComplete="one-time-code"
                  required
                />
              </label>
              <button
                className="link-button"
                type="button"
                onClick={() => setStage("password")}
              >
                Quay lại sửa email hoặc mật khẩu
              </button>
            </>
          )}
          <button className="button button--primary" type="submit">
            {stage === "password" ? "Tiếp tục" : "Đăng nhập quản trị"}
          </button>
        </form>
        <p className="activation-link">
          Lần đầu được mời?{" "}
          <a href="/quan-tri/kich-hoat">Kích hoạt tài khoản</a>
        </p>
        {state.message ? <p role="status">{state.message}</p> : null}
      </section>
    </main>
  );
}
