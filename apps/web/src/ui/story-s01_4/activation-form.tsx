"use client";

import { useActionState } from "react";
import { activateQuanTri } from "../../../app/(app)/quan-tri/kich-hoat/actions";

const initialState = { status: "idle" as const, message: "" };

export function ActivationForm({ totpSecret }: { totpSecret: string }) {
  const [state, action, pending] = useActionState(
    activateQuanTri,
    initialState,
  );

  if (state.status === "activated" && state.recoveryCode) {
    return (
      <section className="otp-card" aria-labelledby="recovery-title">
        <p className="section-kicker">KÍCH HOẠT HOÀN TẤT</p>
        <h1 id="recovery-title">Lưu recovery code của bạn</h1>
        <p>
          Mã này chỉ xuất hiện một lần. Không gửi nó cho bất kỳ ai, kể cả người
          tự xưng là quản trị viên.
        </p>
        <output className="recovery-code">{state.recoveryCode}</output>
        <a className="button button--primary" href="/quan-tri/dang-nhap">
          Đến trang đăng nhập quản trị
        </a>
      </section>
    );
  }

  return (
    <section className="otp-card" aria-labelledby="activation-title">
      <p className="section-kicker">KÍCH HOẠT QUẢN TRỊ</p>
      <h1 id="activation-title">Thiết lập hai lớp bảo vệ</h1>
      <p>
        Thêm secret key dưới đây vào ứng dụng Authenticator bằng chế độ thiết
        lập thủ công, rồi nhập mã 6 chữ số ứng dụng tạo ra.
      </p>
      <code className="totp-secret">{totpSecret}</code>
      <form action={action} className="admin-login-form">
        <input name="totpSecret" type="hidden" value={totpSecret} />
        <label>
          Email được mời
          <input name="email" type="email" autoComplete="email" required />
        </label>
        <label>
          Mã lời mời
          <input name="token" autoComplete="off" required />
        </label>
        <label>
          Mật khẩu mới
          <input
            name="password"
            type="password"
            autoComplete="new-password"
            minLength={10}
            required
          />
        </label>
        <label>
          Xác nhận mật khẩu
          <input
            name="confirmPassword"
            type="password"
            autoComplete="new-password"
            minLength={10}
            required
          />
        </label>
        <label>
          Mã Authenticator
          <input
            name="totp"
            inputMode="numeric"
            autoComplete="one-time-code"
            pattern="[0-9]{6}"
            required
          />
        </label>
        <button
          className="button button--primary"
          type="submit"
          disabled={pending}
        >
          {pending ? "Đang kích hoạt…" : "Kích hoạt tài khoản"}
        </button>
      </form>
      {state.message ? <p role="status">{state.message}</p> : null}
    </section>
  );
}
