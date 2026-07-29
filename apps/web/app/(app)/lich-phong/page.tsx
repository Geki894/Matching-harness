import { readScheduleFoundation } from "../../../src/modules/matching/infrastructure/s02_1/schedule-foundation";

const days = ["Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy"];

export default async function LichPhongPage() {
  const foundation = await readScheduleFoundation();
  const slots = foundation.slots;

  return (
    <main className="schedule-shell">
      <header className="schedule-header">
        <div>
          <p className="section-kicker">LỊCH VẬN HÀNH</p>
          <h1>Khung giờ và quỹ phòng</h1>
          <p>Ma trận 4 × 6 theo giờ Việt Nam · {foundation.timezone}</p>
        </div>
        <span className="schedule-status">Đang sẵn sàng đặt lịch</span>
      </header>

      {slots.length ? (
        <section
          className="schedule-matrix"
          aria-label="Ma trận khung giờ tuần"
        >
          <div className="schedule-corner">Khung giờ</div>
          {days.map((day) => (
            <div className="schedule-day" key={day}>
              {day}
            </div>
          ))}
          {[1, 2, 3, 4].flatMap((slotNumber) => {
            const row = slots.filter((slot) => slot.slotNumber === slotNumber);
            const label = row[0]
              ? `${row[0].startsAt} – ${row[0].endsAt}`
              : `Ca ${slotNumber}`;
            return [
              <div className="schedule-time" key={`time-${slotNumber}`}>
                Ca {slotNumber}
                <strong>{label}</strong>
              </div>,
              ...days.map((_, index) => {
                const slot = row.find((item) => item.weekday === index + 1);
                return (
                  <div
                    className="schedule-cell"
                    key={`${slotNumber}-${index}`}
                    aria-label={`${days[index]}, ${label}`}
                  >
                    {slot ? "Có thể chọn" : "Chưa cấu hình"}
                  </div>
                );
              }),
            ];
          })}
        </section>
      ) : (
        <section className="schedule-empty">
          <h2>Chưa thể tải lịch</h2>
          <p>
            Hãy kiểm tra cấu hình Supabase local trước khi tạo yêu cầu ghép.
          </p>
        </section>
      )}

      <section className="room-section" aria-labelledby="room-title">
        <div className="room-section__heading">
          <p className="section-kicker">KHÔNG GIAN CAMPUS</p>
          <h2 id="room-title">Phòng sẵn sàng cho buổi gặp trực tiếp</h2>
        </div>
        <div className="room-grid">
          {foundation.rooms.map((room) => (
            <article className="room-card" key={room.code}>
              <span>{room.code}</span>
              <h3>{room.name}</h3>
              <p>
                Sức chứa tối đa <strong>{room.capacity} người</strong>
              </p>
              <ul>
                {room.capabilities.map((capability) => (
                  <li key={capability}>{capability.replaceAll("_", " ")}</li>
                ))}
              </ul>
            </article>
          ))}
        </div>
      </section>
    </main>
  );
}
