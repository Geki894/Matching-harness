"use client";
import { use, useActionState, useState } from "react";
import { claimInvite, requestInviteOtp } from "./actions";

export default function ThamGiaPage({
  searchParams,
}: {
  searchParams: Promise<{ token?: string }>;
}) {
  const params = use(searchParams);
  const [email, setEmail] = useState("");
  const [requestState, requestAction] = useActionState(requestInviteOtp, {
    message: "",
  });
  const [claimState, claimAction] = useActionState(claimInvite, {
    message: "",
  });
  if (!params.token)
    return (
      <main className="auth-shell">
        <section className="otp-card">
          <h1>Liên kết lời mời không hợp lệ</h1>
          <p>Hãy dùng liên kết trong email lời mời.</p>
        </section>
      </main>
    );
  if (claimState.claimed)
    return (
      <main className="auth-shell">
        <section className="otp-card">
          <p className="section-kicker">ĐÃ XÁC NHẬN</p>
          <h1>Mailbox đã được xác minh</h1>
          <p>{claimState.message}</p>
          <a
            className="button button--primary"
            href={`/dang-nhap?flow=professional&email=${encodeURIComponent(email)}`}
          >
            Tiếp tục hoàn thiện hồ sơ chuyên môn
          </a>
        </section>
      </main>
    );
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">XÁC NHẬN LỜI MỜI</p>
        <h1>Xác minh email của bạn</h1>
        <p>Việc xác minh chỉ xác nhận mailbox, không tự cấp quyền hệ thống.</p>
        <form action={requestAction} className="otp-verify">
          <label>
            Email
            <input
              name="email"
              type="email"
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              required
            />
          </label>
          <button className="button button--primary">Gửi mã OTP</button>
        </form>
        {requestState.sent ? (
          <form action={claimAction} className="otp-verify">
            <input name="email" type="hidden" value={email} />
            <input name="token" type="hidden" value={params.token} />
            <label>
              Mã OTP
              <input
                name="otp"
                inputMode="numeric"
                pattern="[0-9]{6}"
                required
              />
            </label>
            <button className="button button--secondary">
              Xác nhận lời mời
            </button>
          </form>
        ) : null}
        <p role="status">{claimState.message || requestState.message}</p>
        {email ? (
          <p className="form-hint">
            Đã xác nhận email ở lần trước?{" "}
            <a
              href={`/dang-nhap?flow=professional&email=${encodeURIComponent(email)}`}
            >
              Tiếp tục hoàn thiện hồ sơ chuyên môn
            </a>
            .
          </p>
        ) : null}
      </section>
    </main>
  );
}
