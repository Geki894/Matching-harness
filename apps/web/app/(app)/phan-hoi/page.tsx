import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { readGroupCounterInvitations } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import { respondCounterAction } from "./actions";
export default async function PhanHoiPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED" || session.role !== "GROUP_LEADER")
    redirect("/dang-nhap");
  const data = await readGroupCounterInvitations(token);
  const rows = (data.invitations ?? []) as any[];
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">PHẢN HỒI ĐỀ XUẤT LỊCH</p>
        <h1>Counter-proposal đang chờ</h1>
        {!rows.length ? (
          <p>Không có đề xuất lịch nào đang chờ phản hồi.</p>
        ) : (
          rows.map((item) => (
            <article key={item.id} className="matching-summary">
              <h2>{item.projectTitle}</h2>
              <p>
                {item.candidateName} đề xuất: {item.selectedSlot}
              </p>
              <p>
                Hạn:{" "}
                {new Intl.DateTimeFormat("vi-VN", {
                  dateStyle: "short",
                  timeStyle: "short",
                  timeZone: "Asia/Ho_Chi_Minh",
                }).format(new Date(item.deadlineAt))}
              </p>
              <form action={respondCounterAction} className="button-row">
                <input type="hidden" name="invitationId" value={item.id} />
                <input
                  type="hidden"
                  name="phaseVersion"
                  value={item.phaseVersion}
                />
                <button
                  className="button button--primary"
                  name="action"
                  value="ACCEPT"
                >
                  Chấp nhận đề xuất
                </button>
                <button
                  className="button button--secondary"
                  name="action"
                  value="REJECT"
                >
                  Từ chối đề xuất
                </button>
              </form>
            </article>
          ))
        )}
      </section>
    </main>
  );
}
