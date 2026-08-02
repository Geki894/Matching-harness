import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { MatchingWorkbench } from "../../../src/ui/epic-s02/matching-workbench";
import { readScheduleFoundation } from "../../../src/modules/matching/infrastructure/s02_1/schedule-foundation";
import { readGroupCounterInvitations } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import { FlashToast } from "../../../src/ui/foundation/flash-toast";
import { respondToCounterAction } from "./actions";

export default async function CongViecPage({
  searchParams,
}: {
  searchParams: Promise<{ response?: string }>;
}) {
  const { response } = await searchParams;
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");
  if (session.role !== "GROUP_LEADER") redirect("/loi-moi");
  const [schedule, counterData] = await Promise.all([
    readScheduleFoundation(),
    readGroupCounterInvitations(token),
  ]);
  const counterInvitations = (counterData.invitations ?? []) as Array<{
    id: string;
    phaseVersion: number;
    projectTitle: string;
    candidateName: string;
    selectedSlot: string;
    mode: string;
    deadlineAt: string;
  }>;

  const formatDate = (value: string) =>
    new Intl.DateTimeFormat("vi-VN", {
      dateStyle: "full",
      timeStyle: "short",
      timeZone: "Asia/Ho_Chi_Minh",
    }).format(new Date(value));
  const formatSelectedSlot = (value: string) => formatDate(value.split("|")[1] ?? value);
  return (
    <>
      {session.role === "GROUP_LEADER" ? (
        <p className="course-demo-badge">
          <a href="/nhom">Quản lý nhóm</a>
        </p>
      ) : null}
      {response === "counter-accepted" ? (
        <FlashToast message="Đã xác nhận thời gian Mentor đề xuất. Bạn có thể tiếp tục chuẩn bị cuộc gặp." />
      ) : null}
      {response === "counter-rejected" ? (
        <FlashToast message="Bạn đã từ chối thời gian đề xuất lại. Hệ thống sẽ quay về bước chọn người phù hợp." />
      ) : null}
      {response === "counter-unavailable" ? (
        <FlashToast
          tone="error"
          message="Đề xuất này đã hết hạn hoặc vừa được thay đổi. Trang đã được cập nhật dữ liệu mới nhất."
        />
      ) : null}
      {counterInvitations.length ? (
        <section className="matching-summary counter-response-panel" aria-labelledby="counter-response-heading">
          <div className="counter-response-panel__heading">
            <div>
              <p className="section-kicker">CẦN XÁC NHẬN</p>
              <h2 id="counter-response-heading">Mentor đã đề xuất thời gian khác</h2>
              <p>Hãy xem và phản hồi trước thời hạn để giữ tiến độ ghép cặp.</p>
            </div>
          </div>
          {counterInvitations.map((invitation) => (
            <article className="counter-response-card" key={invitation.id}>
              <dl>
                <div><dt>Đề tài</dt><dd>{invitation.projectTitle}</dd></div>
                <div><dt>Người hỗ trợ</dt><dd>{invitation.candidateName}</dd></div>
                <div><dt>Thời gian đề xuất</dt><dd>{formatSelectedSlot(invitation.selectedSlot)}</dd></div>
                <div><dt>Hình thức</dt><dd>{invitation.mode === "TRUC_TUYEN" ? "Trực tuyến" : "Trực tiếp"}</dd></div>
                <div><dt>Hạn phản hồi</dt><dd>{formatDate(invitation.deadlineAt)}</dd></div>
              </dl>
              <form action={respondToCounterAction} className="button-row">
                <input type="hidden" name="invitationId" value={invitation.id} />
                <input type="hidden" name="phaseVersion" value={invitation.phaseVersion} />
                <button className="button button--primary" name="action" value="ACCEPT">Xác nhận thời gian này</button>
                <button className="button button--secondary" name="action" value="REJECT">Từ chối và chọn người khác</button>
              </form>
            </article>
          ))}
        </section>
      ) : null}
      <MatchingWorkbench slots={schedule.slots} />
    </>
  );
}
