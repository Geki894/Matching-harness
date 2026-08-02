"use client";

import { useActionState, useState } from "react";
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

const draftInitial = { status: "idle" as const, message: "" };
const rankingInitial = { status: "idle" as const, message: "", candidates: [] };
const invitationInitial = { status: "idle" as const, message: "" };

export function MatchingWorkbench({ slots }: { slots: Slot[] }) {
  const [step, setStep] = useState(1);
  const [picked, setPicked] = useState<string[]>([]);
  const [weekIndex, setWeekIndex] = useState(0);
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
  const slotDateKey = (slot: Slot) =>
    new Intl.DateTimeFormat("en-CA", {
      day: "2-digit",
      month: "2-digit",
      timeZone: "Asia/Ho_Chi_Minh",
      year: "numeric",
    }).format(new Date(slot.startsAt));
  const dateLabel = (dateKey: string) =>
    new Intl.DateTimeFormat("vi-VN", {
      day: "2-digit",
      month: "2-digit",
      timeZone: "Asia/Ho_Chi_Minh",
      weekday: "short",
    }).format(new Date(`${dateKey}T00:00:00Z`));
  const slotTimeLabel = (slot: Slot) =>
    new Intl.DateTimeFormat("vi-VN", {
      hour: "2-digit",
      minute: "2-digit",
      timeZone: "Asia/Ho_Chi_Minh",
    }).format(new Date(slot.startsAt));
  const slotWeekKey = (slot: Slot) => {
    const date = new Date(`${slotDateKey(slot)}T00:00:00Z`);
    date.setUTCDate(date.getUTCDate() - (slot.weekday - 1));
    return date.toISOString().slice(0, 10);
  };
  const weekKeys = Array.from(new Set(slots.map(slotWeekKey))).sort();
  const activeWeekKey = weekKeys[weekIndex] ?? weekKeys[0];
  const visibleSlots = slots.filter(
    (slot) => slotWeekKey(slot) === activeWeekKey,
  );
  const slotDates = activeWeekKey
    ? Array.from({ length: 7 }, (_, offset) => {
        const date = new Date(`${activeWeekKey}T00:00:00Z`);
        date.setUTCDate(date.getUTCDate() + offset);
        const key = date.toISOString().slice(0, 10);
        return { key, label: dateLabel(key) };
      })
    : [];
  const slotNumbers = Array.from(
    new Set(visibleSlots.map((slot) => slot.slotNumber)),
  ).sort((left, right) => left - right);
  const slotsByDateAndNumber = new Map(
    visibleSlots.map((slot) => [
      `${slotDateKey(slot)}-${slot.slotNumber}`,
      slot,
    ]),
  );
  const selectedCandidate = rankingState.candidates.find(
    (candidate) => candidate.id === person,
  );
  const currentMessage =
    step === 1
      ? draftState.message
      : step === 2 || step === 3
        ? rankingState.message
        : invitationState.message;

  return (
    <main className="auth-shell matching-workbench-shell">
      <section
        className="otp-card matching-workbench-card"
        aria-labelledby="matching-title"
      >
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
                <option value="INVESTOR">Nhà đầu tư</option>
              </select>
            </label>
            <label>
              Link tài liệu Google (tùy chọn)
              <input
                name="proposalUrl"
                type="url"
                placeholder="https://drive.google.com/file/d/.../view"
              />
              <small>Hỗ trợ link một tệp từ Google Drive hoặc Google Docs; không dùng link thư mục.</small>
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
              <div className="slot-week-toolbar">
                <strong>
                  Tuần {weekIndex + 1}/{Math.max(weekKeys.length, 1)}
                </strong>
                <div className="slot-week-toolbar__actions">
                  <button
                    className="button button--secondary"
                    type="button"
                    disabled={weekIndex === 0}
                    onClick={() =>
                      setWeekIndex((current) => Math.max(0, current - 1))
                    }
                  >
                    Tuần trước
                  </button>
                  <button
                    className="button button--secondary"
                    type="button"
                    disabled={weekIndex >= weekKeys.length - 1}
                    onClick={() =>
                      setWeekIndex((current) =>
                        Math.min(Math.max(weekKeys.length - 1, 0), current + 1),
                      )
                    }
                  >
                    Tuần sau
                  </button>
                </div>
              </div>
              <div className="slot-matrix-wrap">
                <div
                  className="slot-matrix"
                  role="group"
                  aria-label="Các khung giờ đề xuất"
                  style={{
                    gridTemplateColumns: `112px repeat(${slotDates.length}, minmax(110px, 1fr))`,
                  }}
                >
                  <div className="slot-matrix__corner">Khung giờ</div>
                  {slotDates.map((date) => (
                    <div className="slot-matrix__date" key={date.key}>
                      {date.label}
                    </div>
                  ))}
                  {slotNumbers.flatMap((slotNumber) => {
                    const representative = visibleSlots.find(
                      (slot) => slot.slotNumber === slotNumber,
                    );
                    return [
                      <div
                        className="slot-matrix__row-label"
                        key={`row-${slotNumber}`}
                      >
                        <strong>Ca {slotNumber}</strong>
                        {representative ? (
                          <span>{slotTimeLabel(representative)}</span>
                        ) : null}
                      </div>,
                      ...slotDates.map((date) => {
                        const slot = slotsByDateAndNumber.get(
                          `${date.key}-${slotNumber}`,
                        );
                        if (!slot) {
                          return (
                            <div
                              aria-hidden="true"
                              className="slot-matrix__empty"
                              key={`${date.key}-${slotNumber}`}
                            />
                          );
                        }

                        const value = `${slot.slotVersionId}|${slot.startsAt}`;
                        const selected = picked.includes(value);
                        return (
                          <label
                            className={`slot-matrix__cell${selected ? " is-selected" : ""}`}
                            key={value}
                          >
                            <input
                              aria-label={slotLabel(slot)}
                              checked={selected}
                              name="slotOccurrences"
                              onChange={(event) => {
                                setPicked((current) =>
                                  event.target.checked
                                    ? [...current, value]
                                    : current.filter((item) => item !== value),
                                );
                              }}
                              type="checkbox"
                              value={value}
                            />
                            <span className="slot-matrix__status">
                              {selected ? "Đã chọn" : "Chọn khung giờ"}
                            </span>
                            <span className="slot-matrix__modes">
                              {slot.supportedModes
                                .map((mode) =>
                                  mode === "TRUC_TIEP"
                                    ? "Trực tiếp"
                                    : "Trực tuyến",
                                )
                                .join(" · ")}
                            </span>
                          </label>
                        );
                      }),
                    ];
                  })}
                </div>
              </div>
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

        {currentMessage ? (
          <p className="matching-status" role="status">
            {currentMessage}
          </p>
        ) : null}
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
      </section>
    </main>
  );
}
