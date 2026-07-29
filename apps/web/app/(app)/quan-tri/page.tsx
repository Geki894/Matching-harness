import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolvePrivilegedSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { SessionControls } from "../../../src/ui/foundation/session-controls";

export default async function QuanTriPage() {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");

  const session = await resolvePrivilegedSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/quan-tri/dang-nhap");

  return (
    <main className="admin-shell">
      <section className="admin-card" aria-labelledby="admin-home-title">
        <p className="section-kicker">CỔNG QUẢN TRỊ</p>
        <h1 id="admin-home-title">Phiên quản trị đã được xác thực</h1>
        <p>
          Bạn đang làm việc trong ngữ cảnh <strong>{session.contextKey}</strong>
          . Các màn hình điều phối, lời mời và xử lý vi phạm sẽ được mở rộng ở
          các Epic tiếp theo.
        </p>
        <dl className="admin-session-summary">
          <div>
            <dt>Vai trò</dt>
            <dd>{session.role}</dd>
          </div>
          <div>
            <dt>Chính sách phiên</dt>
            <dd>Tự đăng xuất sau 60 phút không hoạt động</dd>
          </div>
        </dl>
        <SessionControls />
      </section>
    </main>
  );
}
