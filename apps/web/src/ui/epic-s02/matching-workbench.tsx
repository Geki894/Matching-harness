"use client";

import { type ReactNode, useActionState, useState } from "react";
import { createMatchingDraftAction } from "../../../app/(app)/cong-viec/actions";

const slots = [
  "Thứ Hai · Ca 3",
  "Thứ Ba · Ca 2",
  "Thứ Tư · Ca 4",
  "Thứ Năm · Ca 1",
  "Thứ Sáu · Ca 3",
  "Thứ Bảy · Ca 2",
];

const people = [
  "TS. Nguyễn Hải An · Mentor công nghệ",
  "Lê Thanh Vy · Nhà đầu tư EdTech",
  "Phạm Minh Khoa · Mentor marketing",
];

const initialDraftState = { status: "idle" as const, message: "" };

export function MatchingWorkbench({
  sessionControls,
}: {
  sessionControls?: ReactNode;
}) {
  const [step, setStep] = useState(1);
  const [picked, setPicked] = useState<string[]>([]);
  const [person, setPerson] = useState("");
  const [sent, setSent] = useState(false);
  const [draftState, draftAction, pendingDraft] = useActionState(
    createMatchingDraftAction,
    initialDraftState,
  );

  const canContinue =
    (step === 1 && draftState.status === "created") ||
    (step === 2 && picked.length > 0) ||
    (step === 3 && person.length > 0);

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

        {step === 2 ? (
          <fieldset className="matching-fieldset">
            <legend>Chọn mọi khung giờ nhóm có thể tham gia</legend>
            <p>
              Khung giờ chỉ là đề xuất; chưa được giữ chỗ cho tới khi người được
              mời chấp nhận.
            </p>
            {slots.map((slot) => (
              <label key={slot}>
                <input
                  type="checkbox"
                  checked={picked.includes(slot)}
                  onChange={() =>
                    setPicked((current) =>
                      current.includes(slot)
                        ? current.filter((item) => item !== slot)
                        : [...current, slot],
                    )
                  }
                />
                {slot}
              </label>
            ))}
          </fieldset>
        ) : null}

        {step === 3 ? (
          <fieldset className="matching-fieldset">
            <legend>Chọn một người để gửi lời mời</legend>
            <p>Người nhận có 36 giờ sau khi nhận lời mời để phản hồi.</p>
            {people.map((candidate) => (
              <label key={candidate}>
                <input
                  type="radio"
                  name="person"
                  checked={person === candidate}
                  onChange={() => setPerson(candidate)}
                />
                {candidate}
              </label>
            ))}
          </fieldset>
        ) : null}

        {step === 4 && !sent ? (
          <div className="matching-summary">
            <p>
              Người nhận có thể nhận, từ chối có lý do hoặc đề xuất thời gian
              khác.
            </p>
            <dl>
              <div>
                <dt>Đã chọn</dt>
                <dd>{person}</dd>
              </div>
              <div>
                <dt>Khung giờ đề xuất</dt>
                <dd>{picked.length} khung giờ</dd>
              </div>
            </dl>
          </div>
        ) : null}

        {sent ? (
          <div className="matching-summary" role="status">
            <h2>Bản xem trước lời mời</h2>
            <p>
              Thông tin đề tài đã được lưu. Bước gửi lời mời sẽ chỉ hoàn tất khi
              tập slot và candidate được commit cùng server action ở phần tiếp
              theo.
            </p>
          </div>
        ) : null}

        {draftState.message ? <p role="status">{draftState.message}</p> : null}
        <div className="button-row">
          {step > 1 && !sent ? (
            <button
              className="button button--secondary"
              type="button"
              onClick={() => setStep(step - 1)}
            >
              Quay lại
            </button>
          ) : null}
          {step < 4 ? (
            <button
              className="button button--primary"
              type="button"
              disabled={!canContinue}
              onClick={() => setStep(step + 1)}
            >
              Tiếp tục
            </button>
          ) : null}
          {step === 4 && !sent ? (
            <button
              className="button button--primary"
              type="button"
              onClick={() => setSent(true)}
            >
              Xem trước lời mời
            </button>
          ) : null}
        </div>
        {sessionControls}
      </section>
    </main>
  );
}
