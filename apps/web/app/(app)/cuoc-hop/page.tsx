import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { readGroupRoomConfirmations } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import { confirmRoomAction } from "./actions";
export default async function CuocHopPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED" || session.role !== "NHOM")
    redirect("/dang-nhap");
  const data = await readGroupRoomConfirmations(token);
  const meetings = (data.meetings ?? []) as any[];
  const rooms = (data.rooms ?? []) as any[];
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">XÁC NHẬN PHÒNG</p>
        <h1>Cuộc gặp đã được chấp nhận</h1>
        {!meetings.length ? (
          <p>Chưa có cuộc gặp trực tiếp nào chờ cấp phòng.</p>
        ) : (
          meetings.map((item) => (
            <article key={item.invitationId} className="matching-summary">
              <h2>{item.projectTitle}</h2>
              <p>Đồng hành cùng: {item.candidateName}</p>
              <form action={confirmRoomAction} className="admin-login-form">
                <input
                  type="hidden"
                  name="invitationId"
                  value={item.invitationId}
                />
                <input
                  type="hidden"
                  name="phaseVersion"
                  value={item.phaseVersion}
                />
                <label>
                  Phòng họp
                  <select name="roomCode">
                    {rooms.map((room) => (
                      <option key={room.code} value={room.code}>
                        {room.name} · {room.capacity} chỗ
                      </option>
                    ))}
                  </select>
                </label>
                <button className="button button--primary">
                  Xác nhận phòng
                </button>
              </form>
            </article>
          ))
        )}
      </section>
    </main>
  );
}
