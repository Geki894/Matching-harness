import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  readGroupRoomConfirmations,
  readProfileConfirmedMeetings,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import { cancelRoomAction, confirmRoomAction } from "./actions";

export default async function CuocHopPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const session = await resolveCourseSession(token);
  const isGroup = session.role === "NHOM";
  const isProfessional =
    session.role === "MENTOR" || session.role === "NHA_DAU_TU";
  if (session.outcome !== "AUTHORIZED" || (!isGroup && !isProfessional)) {
    redirect("/dang-nhap");
  }

  const data = isGroup
    ? await readGroupRoomConfirmations(token)
    : await readProfileConfirmedMeetings(token);
  const pending = ("meetings" in data ? data.meetings : []) as any[];
  const confirmed = (data.confirmedMeetings ?? []) as any[];
  const rooms = ("rooms" in data ? data.rooms : []) as any[];

  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">
          {isGroup ? "XÁC NHẬN PHÒNG" : "LỊCH GẶP"}
        </p>
        <h1>{isGroup ? "Cuộc gặp đã được chấp nhận" : "Cuộc gặp của bạn"}</h1>

        {isGroup &&
          (!pending.length ? (
            <p>Chưa có cuộc gặp trực tiếp nào chờ cấp phòng.</p>
          ) : (
            pending.map((item) => (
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
          ))}

        <h2>Cuộc gặp đã xác nhận</h2>
        {!confirmed.length ? (
          <p>Chưa có cuộc gặp nào đã được cấp phòng.</p>
        ) : (
          confirmed.map((item) => (
            <article key={item.meetingId} className="matching-summary">
              <h3>{item.projectTitle}</h3>
              {!isGroup && item.groupCode ? (
                <p>Nhóm: {item.groupCode}</p>
              ) : null}
              <p>
                {item.roomName} ·{" "}
                {new Intl.DateTimeFormat("vi-VN", {
                  dateStyle: "short",
                  timeStyle: "short",
                  timeZone: "Asia/Ho_Chi_Minh",
                }).format(new Date(item.startsAt))}
              </p>
              <form action={cancelRoomAction} className="admin-login-form">
                <input type="hidden" name="meetingId" value={item.meetingId} />
                <label>
                  Lý do hủy
                  <input name="reason" required minLength={1} />
                </label>
                <button className="link-button">Hủy cuộc gặp</button>
              </form>
            </article>
          ))
        )}
      </section>
    </main>
  );
}
