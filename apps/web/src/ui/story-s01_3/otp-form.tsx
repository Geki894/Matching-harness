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
  hasProfessionalProof = false,
  initialProfessionalDraft,
}: {
  initialEmail?: string;
  professionalFlow?: boolean;
  hasProfessionalProof?: boolean;
  initialProfessionalDraft?: {
    profileId: string;
    profileType: "MENTOR" | "NHA_DAU_TU";
    version: number;
  };
}) {
  const router = useRouter();
  const [email, setEmail] = useState(initialEmail);
  const [otpDialogOpen, setOtpDialogOpen] = useState(false);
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
  const professionalDraft =
    draftState.professionalDraft ??
    verifyState.professionalDraft ??
    initialProfessionalDraft;
  const canContinueProfessionalFlow = professionalFlow && hasProfessionalProof;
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
  useEffect(() => {
    if (sent) setOtpDialogOpen(true);
  }, [sent]);
  useEffect(() => {
    if (!otpDialogOpen) return;
    const closeOnEscape = (event: KeyboardEvent) => {
      if (event.key === "Escape") setOtpDialogOpen(false);
    };
    window.addEventListener("keydown", closeOnEscape);
    return () => window.removeEventListener("keydown", closeOnEscape);
  }, [otpDialogOpen]);
  if (profileState.profileSubmitted) {
    return (
      <section className="otp-card" aria-labelledby="profile-submitted-title">
        <p className="section-kicker">
          {profileState.profileActive ? "HỒ SƠ ĐÃ KÍCH HOẠT" : "HỒ SƠ ĐÃ GỬI"}
        </p>
        <h1 id="profile-submitted-title">
          {profileState.profileActive
            ? "Bạn đã sẵn sàng nhận lời mời"
            : "Admin sẽ xem xét hồ sơ của bạn"}
        </h1>
        <p>{profileState.message}</p>
        <div className="button-row">
          <a className="button button--primary" href="/">
            Về trang chủ
          </a>
          <a
            className="button button--secondary"
            href="/dang-nhap?flow=professional"
          >
            Đăng ký thêm vai trò khác
          </a>
        </div>
      </section>
    );
  }
  return (
    <section className="otp-card" aria-labelledby="otp-title">
      <p className="section-kicker">
        {canContinueProfessionalFlow
          ? "HỒ SƠ CHUYÊN MÔN"
          : "XÁC MINH DANH TÍNH"}
      </p>
      <h1 id="otp-title">
        {canContinueProfessionalFlow
          ? "Hoàn thiện hồ sơ chuyên môn"
          : "Đăng nhập bằng mã OTP"}
      </h1>
      <p>
        {canContinueProfessionalFlow
          ? "Bạn đã xác minh email. Chọn loại hồ sơ để tiếp tục, không cần nhập OTP lần nữa."
          : "Mentor Booking chỉ dùng email để xác minh."}
      </p>
      {!canContinueProfessionalFlow && !professionalDraft ? (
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
      ) : null}
      {sent && otpDialogOpen && (
        <form
          action={verifyAction}
          className="otp-verify otp-verify--dialog"
          role="dialog"
          aria-modal="true"
          aria-label="Nhập mã xác thực"
        >
          <button
            className="otp-dialog-close"
            type="button"
            aria-label="Đóng hộp nhập mã OTP"
            onClick={() => setOtpDialogOpen(false)}
          >
            ×
          </button>
          <input name="email" type="hidden" value={email} />
          {professionalFlow ? (
            <input name="flow" type="hidden" value="professional" />
          ) : null}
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
      {sent && !otpDialogOpen ? (
        <button
          className="button button--secondary"
          type="button"
          onClick={() => setOtpDialogOpen(true)}
        >
          Nhập mã OTP
        </button>
      ) : null}
      <p className="otp-notice" role="status" aria-live="polite">
        {state.message}
      </p>
      {requestState.demoCode && (
        <p data-testid="demo-otp-code">Mã demo: {requestState.demoCode}</p>
      )}
      {(verifyState.status === "verified" || canContinueProfessionalFlow) &&
        (verifyState.contexts ?? []).length > 0 &&
        !professionalFlow &&
        !verifyState.professionalDraft && (
          <ContextSelector contexts={verifyState.contexts ?? []} />
        )}
      {(verifyState.status === "verified" || canContinueProfessionalFlow) &&
      ((verifyState.contexts ?? []).length === 0 || professionalFlow) &&
      !professionalDraft ? (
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
      {professionalDraft ? (
        <form action={profileAction} className="otp-verify">
          <h2>
            Hoàn thiện hồ sơ{" "}
            {professionalDraft.profileType === "MENTOR"
              ? "Mentor"
              : "Nhà đầu tư"}
          </h2>
          <p>Hồ sơ chỉ được cấp quyền nhận lời mời sau khi Admin duyệt.</p>
          <input
            name="profileId"
            type="hidden"
            value={professionalDraft.profileId}
          />
          <input
            name="version"
            type="hidden"
            value={professionalDraft.version}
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
