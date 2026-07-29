"use client";

import { type ReactNode, useActionState, useState } from "react";
import {
  createMatchingDraftAction,
  dispatchInvitationAction,
  saveSlotsAndRankAction,
} from "../../../app/(app)/cong-viec/actions";

type Slot = {
  slotVersionId: string;
  weekday: number;
  slotNumber: number;
  startsAt: string;
  endsAt: string;
  supportedModes: string[];
};

const weekdayLabels = [
  "",
  "Thứ Hai",
  "Thứ Ba",
  "Thứ Tư",
  "Thứ Năm",
  "Thứ Sáu",
  "Thứ Bảy",
];
const draftInitial = { status: "idle" as const, message: "" };
const rankingInitial = { status: "idle" as const, message: "", candidates: [] };
const invitationInitial = { status: "idle" as const, message: "" };

export function MatchingWorkbench({
  sessionControls,
  slots,
}: {
  sessionControls?: ReactNode;
  slots: Slot[];
}) {
  const [step, setStep] = useState(1);
  const [picked, setPicked] = useState<string[]>([]);
  const [person, setPerson] = useState("");
  const [draftState, draftAction, pendingDraft] = useActionState(
    createMatchingDraftAction,
    draftInitial,
  );
  const [rankingState, rankingAction, pendingRanking] = useActionState(
    saveSlotsAndRankAction,
    rankingInitial,
  );
  const [invitationState, invitationAction, pendingInvitation] = useActionState(
    dispatchInvitationAction,
    invitationInitial,
  );

  const slotLabel = (slot: Slot) =>
    `${new Intl.DateTimeFormat("vi-VN", { weekday: "long", day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit", timeZone: "Asia/Ho_Chi_Minh" }).format(new Date(slot.startsAt))} · Ca ${slot.slotNumber}`;
  const selectedCandidate = rankingState.candidates.find(
    (candidate) => candidate.id === person,
  );

  return (
    <main className="auth-shell">
      <section className="otp-card" aria-labelledby="matching-title">
        <p className="section-kicker">YÊU CẦU GHÉP</p>
        <h1 id="matching-title">
          {
            [
              "Khai báo đề tài",
              "Chọn khung giờ",
              "Chọn người phù hợp",
              "Xác nhận lời mời",
            ][step - 1]
          }
        </h1>
        <p>Bước {step}/4 · Mentor Booking</p>

        {step === 1 ? (
          <form action={draftAction} className="admin-login-form">
            <label>
              Tên đề tài
              <input
                name="title"
                defaultValue="Nền tảng kết nối mentor cho startup sinh viên"
                minLength={3}
                required
              />
            </label>
            <label>
              Ngành
              <select name="domainCode" defaultValue="CONG_NGHE">
                <option value="CONG_NGHE">Công nghệ</option>
                <option value="KINH_DOANH">Kinh doanh</option>
                <option value="MARKETING">Marketing</option>
              </select>
            </label>
            <label>
              Mô tả ngắn
              <textarea
                name="description"
                defaultValue="Nhóm cần trao đổi về định hướng sản phẩm, thị trường và kế hoạch phát triển."
                minLength={10}
                maxLength={2000}
                required
              />
            </label>
            <label>
              Cần gặp
              <select name="requestedParticipantType" defaultValue="MENTOR">
                <option value="MENTOR">Mentor</option>
                <option value="NHA_DAU_TU">Nhà đầu tư</option>
              </select>
            </label>
            <label>
              Link proposal Google Drive (tùy chọn)
              <input
                name="proposalUrl"
                placeholder="https://drive.google.com/file/d/..."
              />
            </label>
            <fieldset className="matching-fieldset">
              <legend>Hình thức nhóm có thể tham gia</legend>
              <label>
                <input
                  name="supportedModes"
                  type="checkbox"
                  value="TRUC_TIEP"
                  defaultChecked
                />{" "}
                Trực tiếp
              </label>
              <label>
                <input
                  name="supportedModes"
                  type="checkbox"
                  value="TRUC_TUYEN"
                />{" "}
                Trực tuyến
              </label>
            </fieldset>
            <button
              className="button button--primary"
              type="submit"
              disabled={pendingDraft}
            >
              {pendingDraft ? "Đang lưu…" : "Lưu đề tài"}
            </button>
          </form>
        ) : null}

        {step === 2 && draftState.requestId ? (
          <form action={rankingAction} className="admin-login-form">
            <input
              name="requestId"
              type="hidden"
              value={draftState.requestId}
            />
            <fieldset className="matching-fieldset">
              <legend>Chọn mọi khung giờ nhóm có thể tham gia</legend>
              <p>
                Khung giờ chỉ là đề xuất; chưa được giữ chỗ cho tới khi người
                được mời chấp nhận.
              </p>
              {slots.map((slot) => (
                <label key={`${slot.slotVersionId}-${slot.startsAt}`}>
                  <input
                    name="slotOccurrences"
                    type="checkbox"
                    value={`${slot.slotVersionId}|${slot.startsAt}`}
                    checked={picked.includes(
                      `${slot.slotVersionId}|${slot.startsAt}`,
                    )}
                    onChange={() =>
                      setPicked((current) =>
                        current.includes(
                          `${slot.slotVersionId}|${slot.startsAt}`,
                        )
                          ? current.filter(
                              (id) =>
                                id !== `${slot.slotVersionId}|${slot.startsAt}`,
                            )
                          : [
                              ...current,
                              `${slot.slotVersionId}|${slot.startsAt}`,
                            ],
                      )
                    }
                  />
                  {slotLabel(slot)}
                </label>
              ))}
            </fieldset>
            <button
              className="button button--primary"
              type="submit"
              disabled={pendingRanking || !picked.length}
            >
              {pendingRanking ? "Đang xếp hạng…" : "Lưu khung giờ và xếp hạng"}
            </button>
          </form>
        ) : null}

        {step === 3 ? (
          <fieldset className="matching-fieldset">
            <legend>Chọn một người để gửi lời mời</legend>
            <p>Người nhận có 36 giờ sau khi nhận lời mời để phản hồi.</p>
            {rankingState.candidates.map((candidate) => (
              <label key={candidate.id}>
                <input
                  type="radio"
                  name="person"
                  checked={person === candidate.id}
                  onChange={() => setPerson(candidate.id)}
                />
                {candidate.name} · {candidate.type} · phù hợp{" "}
                {candidate.fitScore}%<small>{candidate.explanation}</small>
              </label>
            ))}
          </fieldset>
        ) : null}

        {step === 4 && selectedCandidate ? (
          <form action={invitationAction} className="admin-login-form">
            <input
              name="suggestionId"
              type="hidden"
              value={selectedCandidate.id}
            />
            <div className="matching-summary">
              <p>
                Hệ thống gửi lời mời qua kênh in-app demo; deadline 36 giờ chỉ
                bắt đầu khi delivery được ghi nhận.
              </p>
              <dl>
                <div>
                  <dt>Người nhận</dt>
                  <dd>{selectedCandidate.name}</dd>
                </div>
                <div>
                  <dt>Khung giờ đề xuất</dt>
                  <dd>{picked.length} khung giờ</dd>
                </div>
              </dl>
            </div>
            <label>
              <input name="proposalAcknowledged" type="checkbox" required /> Tôi
              xác nhận proposal (nếu có) chỉ dùng định dạng .doc, .docx hoặc
              .pdf, đã bật quyền xem qua liên kết và sẽ được đóng băng cho lời
              mời này.
            </label>
            <button
              className="button button--primary"
              type="submit"
              disabled={pendingInvitation}
            >
              {pendingInvitation ? "Đang gửi…" : "Gửi lời mời"}
            </button>
          </form>
        ) : null}

        {[draftState.message, rankingState.message, invitationState.message]
          .filter(Boolean)
          .map((message) => (
            <p key={message} role="status">
              {message}
            </p>
          ))}
        <div className="button-row">
          {step > 1 && invitationState.status !== "offered" ? (
            <button
              className="button button--secondary"
              type="button"
              onClick={() => setStep(step - 1)}
            >
              Quay lại
            </button>
          ) : null}
          {step === 1 && draftState.status === "created" ? (
            <button
              className="button button--primary"
              type="button"
              onClick={() => setStep(2)}
            >
              Tiếp tục
            </button>
          ) : null}
          {step === 2 && rankingState.status === "ranked" ? (
            <button
              className="button button--primary"
              type="button"
              onClick={() => setStep(3)}
            >
              Tiếp tục
            </button>
          ) : null}
          {step === 3 && selectedCandidate ? (
            <button
              className="button button--primary"
              type="button"
              onClick={() => setStep(4)}
            >
              Tiếp tục
            </button>
          ) : null}
        </div>
        {sessionControls}
      </section>
    </main>
  );
}
