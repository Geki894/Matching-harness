"use client";
import { FormEvent, useState } from "react";
import {
  isSyntacticallyValidEmail,
  OTP_POLICY,
} from "../../modules/identity/application/s01_3/otp-service";
export function OtpForm() {
  const [email, setEmail] = useState("");
  const [code, setCode] = useState("");
  const [sent, setSent] = useState(false);
  const [notice, setNotice] = useState("Nhập email để nhận mã xác thực.");
  function requestCode(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!isSyntacticallyValidEmail(email)) {
      setNotice("Hãy nhập một địa chỉ email hợp lệ.");
      return;
    }
    setSent(true);
    setNotice(
      `Mã OTP mô phỏng đã được gửi tới ${email.trim()}. Mã có hiệu lực ${OTP_POLICY.ttlMinutes} phút.`,
    );
  }
  function verifyCode(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setNotice(
      code.length === 6
        ? "Email đã được xác minh. Hãy chọn ngữ cảnh làm việc."
        : "Mã OTP gồm 6 chữ số.",
    );
  }
  return (
    <section className="otp-card" aria-labelledby="otp-title">
      <p className="section-kicker">XÁC MINH DANH TÍNH</p>
      <h1 id="otp-title">Đăng nhập bằng mã OTP</h1>
      <p>Mentor Booking chỉ dùng email để xác minh.</p>
      <form onSubmit={requestCode} noValidate>
        <label htmlFor="email">Email đã đăng ký</label>
        <input
          id="email"
          type="email"
          autoComplete="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          placeholder="tenban@fpt.edu.vn"
        />
        <button className="button button--primary" type="submit">
          Gửi mã OTP
        </button>
      </form>
      {sent && (
        <form onSubmit={verifyCode} className="otp-verify">
          <label htmlFor="otp">Mã xác thực gồm 6 chữ số</label>
          <input
            id="otp"
            inputMode="numeric"
            maxLength={6}
            value={code}
            onChange={(e) => setCode(e.target.value.replace(/\D/g, ""))}
          />
          <button className="button button--secondary" type="submit">
            Xác minh và tiếp tục
          </button>
          <button
            className="text-action"
            type="button"
            onClick={() => setNotice("Bạn có thể gửi lại mã sau 60 giây.")}
          >
            Gửi lại mã
          </button>
        </form>
      )}
      <p className="otp-notice" role="status" aria-live="polite">
        {notice}
      </p>
    </section>
  );
}
