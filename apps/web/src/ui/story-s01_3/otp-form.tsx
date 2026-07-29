"use client";

import { useActionState, useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import {
  createProfessionalDraft,
  requestOtp,
  submitProfessionalProfile,
  verifyOtp,
} from "../../../app/(app)/dang-nhap/actions";
import { ContextSelector } from "./context-selector";

const initialState = {
  status: "idle" as const,
  message: "Nhập email để nhận mã xác thực.",
};

export function OtpForm({
  initialEmail = "",
  professionalFlow = false,
}: {
  initialEmail?: string;
  professionalFlow?: boolean;
}) {
  const router = useRouter();
  const [email, setEmail] = useState(initialEmail);
  const [requestState, requestAction, requesting] = useActionState(
    requestOtp,
    initialState,
  );
  const [verifyState, verifyAction, verifying] = useActionState(
    verifyOtp,
    initialState,
  );
  const [draftState, draftAction, drafting] = useActionState(
    createProfessionalDraft,
    initialState,
  );
  const [profileState, profileAction, submittingProfile] = useActionState(
    submitProfessionalProfile,
    initialState,
  );
  const sent = requestState.status === "sent";
  const state =
    profileState.status !== "idle"
      ? profileState
      : draftState.status !== "idle"
        ? draftState
        : verifyState.status !== "idle"
          ? verifyState
          : requestState;
  useEffect(() => {
    const destination = verifyState.destination ?? draftState.destination;
    if (destination) router.push(destination);
  }, [draftState.destination, router, verifyState.destination]);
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
          {professionalFlow ? <input name="flow" type="hidden" value="professional" /> : null}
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
      {verifyState.status === "verified" &&
        (verifyState.contexts ?? []).length > 0 &&
        !professionalFlow &&
        !verifyState.professionalDraft && (
          <ContextSelector contexts={verifyState.contexts ?? []} />
        )}
      {verifyState.status === "verified" &&
      ((verifyState.contexts ?? []).length === 0 || professionalFlow) &&
      !verifyState.professionalDraft ? (
        <form action={draftAction} className="otp-verify">
          <input name="email" type="hidden" value={email} />
          <h2>Đăng ký hồ sơ chuyên môn</h2>
          <p>
            Nếu bạn là mentor hoặc nhà đầu tư, hãy tạo hồ sơ để Admin xem xét.
          </p>
          <div className="button-row">
            <button
              className="button button--secondary"
              name="profileType"
              value="MENTOR"
              type="submit"
              disabled={drafting}
            >
              Tôi là Mentor
            </button>
            <button
              className="button button--secondary"
              name="profileType"
              value="NHA_DAU_TU"
              type="submit"
              disabled={drafting}
            >
              Tôi là Nhà đầu tư
            </button>
          </div>
        </form>
      ) : null}
      {verifyState.status === "verified" && verifyState.professionalDraft ? (
        <form action={profileAction} className="otp-verify">
          <h2>
            Hoàn thiện hồ sơ{" "}
            {verifyState.professionalDraft.profileType === "MENTOR"
              ? "Mentor"
              : "Nhà đầu tư"}
          </h2>
          <p>Hồ sơ chỉ được cấp quyền nhận lời mời sau khi Admin duyệt.</p>
          <input
            name="profileId"
            type="hidden"
            value={verifyState.professionalDraft.profileId}
          />
          <input
            name="version"
            type="hidden"
            value={verifyState.professionalDraft.version}
          />
          <label>
            Họ và tên
            <input name="displayName" minLength={2} required />
          </label>
          <label>
            Tổ chức
            <input name="organization" />
          </label>
          <label>
            Chức danh
            <input name="title" />
          </label>
          <label>
            Giới thiệu kinh nghiệm
            <textarea name="bio" minLength={20} required />
          </label>
          <label>
            Lĩnh vực và mối quan tâm
            <input name="interests" minLength={2} required />
          </label>
          <label>
            Link minh chứng
            <input
              name="evidenceUrl"
              type="url"
              required
              placeholder="https://..."
            />
          </label>
          <button
            className="button button--primary"
            type="submit"
            disabled={submittingProfile}
          >
            {submittingProfile ? "Đang gửi hồ sơ…" : "Gửi Admin xét duyệt"}
          </button>
        </form>
      ) : null}
    </section>
  );
}
