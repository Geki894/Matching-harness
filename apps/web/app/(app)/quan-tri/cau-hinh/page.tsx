import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolvePrivilegedSession } from "../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { readAdminConfiguration } from "../../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import {
  saveRoomAction,
  saveScheduleAction,
  saveTaxonomyAction,
} from "./actions";

const weekdays = [
  "Thứ Hai",
  "Thứ Ba",
  "Thứ Tư",
  "Thứ Năm",
  "Thứ Sáu",
  "Thứ Bảy",
];
const capabilities = [
  ["MAY_CHIEU", "Máy chiếu"],
  ["BANG_VIET", "Bảng viết"],
  ["VIDEO_CONFERENCE", "Video conference"],
  ["ACCESSIBLE", "Tiếp cận dễ dàng"],
] as const;

const notices: Record<string, string> = {
  "taxonomy:saved": "Đã lưu lĩnh vực. Thay đổi chỉ áp dụng cho lượt ghép mới.",
  "room:saved": "Đã lưu phòng. Cuộc gặp đã xác nhận không bị thay đổi.",
  "schedule:saved": "Đã áp dụng ma trận lịch mới cho lượt ghép mới.",
  "taxonomy:failed":
    "Không thể lưu lĩnh vực. Cấu hình có thể đã được thay đổi ở phiên khác; hãy tải lại và thử lại.",
  "room:failed":
    "Không thể lưu phòng. Kiểm tra sức chứa, thiết bị và tải lại cấu hình trước khi thử lại.",
  "schedule:failed":
    "Không thể áp dụng lịch. Kiểm tra giờ bắt đầu/kết thúc, ít nhất một hình thức cho mỗi ca và tải lại trước khi thử lại.",
};

export default async function CauHinhQuanTriPage({
  searchParams,
}: {
  searchParams: Promise<{ notice?: string }>;
}) {
  const params = await searchParams;
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const session = await resolvePrivilegedSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/quan-tri/dang-nhap");
  const config = await readAdminConfiguration(token);
  if (config.outcome !== "OK" || !config.version) redirect("/quan-tri");
  const slots = new Map(
    (config.slots ?? []).map((item) => [
      `${item.weekday}-${item.slotNumber}`,
      item,
    ]),
  );
  return (
    <main className="admin-shell">
      <section
        className="admin-card admin-card--wide"
        aria-labelledby="configuration-title"
      >
        <p className="section-kicker">ĐIỀU PHỐI NỀN TẢNG</p>
        <h1 id="configuration-title">Lịch, phòng và lĩnh vực ghép</h1>
        <p>
          Thay đổi chỉ áp dụng cho lượt ghép mới. Các cuộc gặp đã xác nhận giữ
          nguyên dữ liệu tại thời điểm chốt.
        </p>
        {params.notice && notices[params.notice] ? (
          <p className="form-notice" role="status">
            {notices[params.notice]}
          </p>
        ) : null}
        <section className="configuration-section">
          <h2>Lĩnh vực và chuyên môn</h2>
          <form
            action={saveTaxonomyAction}
            className="admin-login-form compact-form"
          >
            <input type="hidden" name="version" value={config.version} />
            <label>
              Mã
              <input name="code" placeholder="AI_EDTECH" required />
            </label>
            <label>
              Tên hiển thị
              <input name="label" placeholder="AI trong giáo dục" required />
            </label>
            <label>
              Loại
              <select name="kind" defaultValue="NGANH">
                <option value="NGANH">Ngành</option>
                <option value="CHUYEN_MON">Chuyên môn</option>
                <option value="QUAN_TAM">Mối quan tâm</option>
              </select>
            </label>
            <label className="checkbox-label">
              <input name="active" type="checkbox" defaultChecked />
              Đang sử dụng
            </label>
            <button className="button button--primary">Lưu lĩnh vực</button>
          </form>
          <ul className="configuration-list">
            {(config.taxonomy ?? []).map((item) => (
              <li key={item.code}>
                <strong>{item.label}</strong> <code>{item.code}</code> ·{" "}
                {item.kind} · {item.active ? "Đang dùng" : "Đã ẩn"}
              </li>
            ))}
          </ul>
        </section>
        <section className="configuration-section">
          <h2>Quỹ phòng trực tiếp</h2>
          <form
            action={saveRoomAction}
            className="admin-login-form compact-form"
          >
            <input type="hidden" name="version" value={config.version} />
            <label>
              Mã phòng
              <input name="code" placeholder="HCM-A301" required />
            </label>
            <label>
              Tên phòng
              <input name="name" placeholder="Phòng A301" required />
            </label>
            <label>
              Sức chứa
              <input name="capacity" type="number" min="1" max="500" required />
            </label>
            <fieldset>
              <legend>Thiết bị</legend>
              {capabilities.map(([value, label]) => (
                <label className="checkbox-label" key={value}>
                  <input name="capabilities" type="checkbox" value={value} />
                  {label}
                </label>
              ))}
            </fieldset>
            <button className="button button--primary">Lưu phòng</button>
          </form>
          <ul className="configuration-list">
            {(config.rooms ?? []).map((room) => (
              <li key={room.code}>
                <strong>{room.name}</strong> · {room.code} · {room.capacity} chỗ
                · {room.capabilities.join(", ") || "Không yêu cầu thiết bị"}
              </li>
            ))}
          </ul>
        </section>
        <section className="configuration-section">
          <h2>Lịch làm việc theo ngày</h2>
          <p>
            Cấu hình 4 ca cho 6 ngày trong tuần. Mỗi ca có thể mở trực tiếp,
            trực tuyến hoặc cả hai hình thức.
          </p>
          <form action={saveScheduleAction}>
            <input type="hidden" name="version" value={config.version} />
            <div className="schedule-editor">
              {weekdays.map((day, weekdayIndex) => (
                <section key={day} className="schedule-day">
                  <h3>{day}</h3>
                  {Array.from({ length: 4 }, (_, index) => {
                    const n = index + 1;
                    const slot = slots.get(`${weekdayIndex + 1}-${n}`);
                    return (
                      <fieldset key={n}>
                        <legend>Ca {n}</legend>
                        <label>
                          Bắt đầu
                          <input
                            name={`start-${weekdayIndex + 1}-${n}`}
                            type="time"
                            defaultValue={slot?.startsAt ?? "08:00"}
                            required
                          />
                        </label>
                        <label>
                          Kết thúc
                          <input
                            name={`end-${weekdayIndex + 1}-${n}`}
                            type="time"
                            defaultValue={slot?.endsAt ?? "09:00"}
                            required
                          />
                        </label>
                        <label className="checkbox-label">
                          <input
                            type="checkbox"
                            name={`mode-${weekdayIndex + 1}-${n}`}
                            value="TRUC_TIEP"
                            defaultChecked={
                              slot?.modes.includes("TRUC_TIEP") ?? true
                            }
                          />
                          Trực tiếp
                        </label>
                        <label className="checkbox-label">
                          <input
                            type="checkbox"
                            name={`mode-${weekdayIndex + 1}-${n}`}
                            value="TRUC_TUYEN"
                            defaultChecked={
                              slot?.modes.includes("TRUC_TUYEN") ?? true
                            }
                          />
                          Trực tuyến
                        </label>
                      </fieldset>
                    );
                  })}
                </section>
              ))}
            </div>
            <button className="button button--primary">
              Áp dụng ma trận lịch mới
            </button>
          </form>
        </section>
        <p>
          <a className="link-button" href="/quan-tri">
            Quay lại cổng quản trị
          </a>
        </p>
      </section>
    </main>
  );
}
