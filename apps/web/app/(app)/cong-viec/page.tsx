import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";

export default async function CongViecPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">PHIÊN ĐÃ XÁC THỰC</p>
        <h1>Cổng làm việc Mentor Booking</h1>
        <p>Ngữ cảnh: {session.contextKey}</p>
        <p>Vai trò: {session.role}</p>
      </section>
    </main>
  );
}
