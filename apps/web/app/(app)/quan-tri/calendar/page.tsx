import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolvePrivilegedSession } from "../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  isCalendarOAuthConfigured,
  readCentralCalendarStatus,
} from "../../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";

const notices: Record<string, string> = {
  connected:
    "Đã cấp quyền OAuth cho tài khoản organizer. Hãy chạy kiểm tra Calendar trước khi dùng họp trực tuyến.",
  oauth_error:
    "Không thể cấp quyền Google Calendar. Kiểm tra đúng tài khoản FPT, scope và redirect URI rồi thử lại.",
  smoke_pass:
    "Kiểm tra thành công: hệ thống đã tạo, đọc lại và xóa event thử trên Google Calendar.",
  smoke_fail:
    "Kiểm tra chưa đạt. Hệ thống giữ chế độ phòng trực tiếp, không tạo link họp giả.",
  not_configured:
    "Google Calendar chưa được cấu hình cho môi trường này. Hãy bổ sung thông tin kết nối trước khi thử lại.",
};

export default async function CalendarAdminPage({
  searchParams,
}: {
  searchParams: Promise<{ status?: string }>;
}) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (
    !token ||
    (await resolvePrivilegedSession(token)).outcome !== "AUTHORIZED"
  ) {
    redirect("/quan-tri/dang-nhap");
  }
  const { status } = await searchParams;
  const oauthConfigured = isCalendarOAuthConfigured();
  const capability = oauthConfigured
    ? await readCentralCalendarStatus().catch(() => ({
        outcome: "UNAVAILABLE" as const,
        reason: "Chưa thể đọc trạng thái Google Calendar. Hãy thử lại sau.",
      }))
    : {
        outcome: "UNAVAILABLE" as const,
        reason: "Google Calendar chưa được cấu hình cho môi trường này.",
      };
  return (
    <main className="admin-shell">
      <section className="admin-card" aria-labelledby="calendar-title">
        <p className="section-kicker">TÍCH HỢP GOOGLE</p>
        <h1 id="calendar-title">Google Calendar và Meet</h1>
        <p>
          Chỉ tài khoản organizer của trường cấp quyền. Mentor, nhà đầu tư và
          nhóm sinh viên không cần kết nối Google Calendar.
        </p>
        {status && notices[status] ? (
          <p role="status">{notices[status]}</p>
        ) : null}
        <dl
          className="admin-session-summary"
          aria-label="Trạng thái Google Calendar"
        >
          <div>
            <dt>Khả năng họp trực tuyến</dt>
            <dd>
              {capability.outcome === "PASS"
                ? "Đã sẵn sàng"
                : capability.outcome === "FAIL"
                  ? "Chưa sẵn sàng"
                  : "Chưa kiểm tra"}
            </dd>
          </div>
          <div>
            <dt>Kết quả gần nhất</dt>
            <dd>{capability.reason}</dd>
          </div>
        </dl>
        {oauthConfigured ? (
          <div className="button-row">
            <a
              className="button button--primary"
              href="/api/calendar/oauth/connect"
            >
              Kết nối tài khoản organizer
            </a>
            <form action="/api/calendar/oauth/smoke" method="post">
              <button className="button button--secondary" type="submit">
                Kiểm tra tạo cuộc họp thử
              </button>
            </form>
          </div>
        ) : (
          <p className="matching-status" role="status">
            Tính năng kết nối Google Calendar sẽ khả dụng sau khi môi trường
            được cấu hình đầy đủ.
          </p>
        )}
        <p className="activation-link">
          Kiểm tra sẽ tạo, đọc lại và xóa ngay một event thử. Nếu thất bại, tính
          năng họp trực tuyến vẫn bị khóa an toàn.
        </p>
      </section>
    </main>
  );
}
