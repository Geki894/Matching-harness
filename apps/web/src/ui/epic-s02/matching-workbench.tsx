"use client";
import { type ReactNode, useState } from "react";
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
export function MatchingWorkbench({
  sessionControls,
}: {
  sessionControls?: ReactNode;
}) {
  const [step, setStep] = useState(1);
  const [picked, setPicked] = useState<string[]>([]);
  const [person, setPerson] = useState("");
  const [sent, setSent] = useState(false);
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">YÊU CẦU GHÉP</p>
        <h1>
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
        {step === 1 && (
          <>
            <label>
              Tên đề tài
              <input defaultValue="Nền tảng kết nối mentor cho startup sinh viên" />
            </label>
            <label>
              Link proposal Google Drive (tùy chọn)
              <input placeholder="https://drive.google.com/file/d/..." />
            </label>
          </>
        )}
        {step === 2 && (
          <>
            <p>Chọn mọi khung giờ nhóm có thể tham gia.</p>
            {slots.map((x) => (
              <label key={x}>
                <input
                  type="checkbox"
                  checked={picked.includes(x)}
                  onChange={() =>
                    setPicked((a) =>
                      a.includes(x) ? a.filter((i) => i !== x) : [...a, x],
                    )
                  }
                />
                {x}
              </label>
            ))}
          </>
        )}
        {step === 3 &&
          people.map((x) => (
            <label key={x}>
              <input
                type="radio"
                name="person"
                checked={person === x}
                onChange={() => setPerson(x)}
              />
              {x}
            </label>
          ))}
        {step === 4 && !sent && (
          <>
            <p>
              Người nhận có 36 giờ để chọn slot và chốt hình thức online/trực
              tiếp.
            </p>
            <p>
              Đã chọn: {person || "Chưa chọn"} · {picked.length} khung giờ
            </p>
          </>
        )}
        {sent && (
          <>
            <h2>Đã tạo lời mời</h2>
            <p>
              Lời mời đang chờ phản hồi. Khi chấp nhận, hệ thống sẽ kiểm tra
              phòng trước khi xác nhận cuộc gặp.
            </p>
          </>
        )}
        <div className="button-row">
          {step > 1 && !sent && (
            <button
              className="button button--secondary"
              onClick={() => setStep(step - 1)}
            >
              Quay lại
            </button>
          )}
          {!sent && (
            <button
              className="button button--primary"
              disabled={
                (step === 2 && !picked.length) || (step === 3 && !person)
              }
              onClick={() => (step === 4 ? setSent(true) : setStep(step + 1))}
            >
              {step === 4 ? "Gửi lời mời" : "Tiếp tục"}
            </button>
          )}
        </div>
        {sessionControls}
      </section>
    </main>
  );
}
