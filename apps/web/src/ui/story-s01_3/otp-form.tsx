"use client";

import { useActionState, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { requestOtp, verifyOtp } from "../../../app/(app)/dang-nhap/actions";
import { ContextSelector } from "./context-selector";

const initialState = {
  status: "idle" as const,
  message: "Nhập email để nhận mã xác thực.",
};

export function OtpForm() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [requestState, requestAction, requesting] = useActionState(
    requestOtp,
    initialState,
  );
  const [verifyState, verifyAction, verifying] = useActionState(
    verifyOtp,
    initialState,
  );
  const sent = requestState.status === "sent";
  const state = verifyState.status !== "idle" ? verifyState : requestState;
  useEffect(() => {
    if (verifyState.destination) router.push(verifyState.destination);
  }, [router, verifyState.destination]);
  return (
    <section className="otp-card" aria-labelledby="otp-title">
      <p className="section-kicker">XÁC MINH DANH TÍNH</p>
      <h1 id="otp-title">Đăng nhập bằng mã OTP</h1>
      <p>Mentor Booking chỉ dùng email để xác minh.</p>
      <form action={requestAction} noValidate>
        <label htmlFor="email">Email đã đăng ký</label>
        <input
          id="email"
          name="email"
          type="email"
          autoComplete="email"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
          placeholder="tenban@fpt.edu.vn"
        />
        <button
          className="button button--primary"
          type="submit"
          disabled={requesting}
        >
          {requesting ? "Đang gửi mã…" : "Gửi mã OTP"}
        </button>
      </form>
      {sent && (
        <form action={verifyAction} className="otp-verify">
          <input name="email" type="hidden" value={email} />
          <label htmlFor="otp">Mã xác thực gồm 6 chữ số</label>
          <input id="otp" name="otp" inputMode="numeric" maxLength={6} />
          <button
            className="button button--secondary"
            type="submit"
            disabled={verifying}
          >
            {verifying ? "Đang xác minh…" : "Xác minh và tiếp tục"}
          </button>
        </form>
      )}
      <p className="otp-notice" role="status" aria-live="polite">
        {state.message}
      </p>
      {requestState.demoCode && (
        <p data-testid="demo-otp-code">Mã demo: {requestState.demoCode}</p>
      )}
      {verifyState.status === "verified" && (
        <ContextSelector contexts={verifyState.contexts ?? []} />
      )}
    </section>
  );
}
