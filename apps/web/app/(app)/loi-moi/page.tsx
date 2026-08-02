import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { FlashToast } from "../../../src/ui/foundation/flash-toast";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  readEligibleCounterSlots,
  readProfileInvitations,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import {
  reportProposalProblemAction,
  respondInvitationAction,
} from "./actions";

export default async function LoiMoiPage({
  searchParams,
}: {
  searchParams: Promise<{ response?: string; proposal?: string }>;
}) {
  const { response, proposal } = await searchParams;
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");
  if (session.role === "GROUP_LEADER") redirect("/cong-viec");
  const [data, counterSlots] = await Promise.all([
    readProfileInvitations(token),
    readEligibleCounterSlots(),
  ]);
  const invitations = (data.invitations ?? []) as Array<any>;
  return (
    <main className="auth-shell">
      <section className="otp-card">
        {response === "accepted" ? (
          <FlashToast message="Bạn đã chấp nhận lời mời. Nhóm sẽ tiếp tục xác nhận cuộc gặp." />
        ) : null}
        {response === "countered" ? (
          <FlashToast message="Bạn đã đề xuất khung giờ khác. Nhóm có tối đa 12 giờ để phản hồi." />
        ) : null}
        {response === "rejected" ? (
          <FlashToast message="Bạn đã từ chối lời mời này." />
        ) : null}
        {proposal === "reported" ? (
          <FlashToast message="Đã gửi báo lỗi để nhóm kiểm tra lại tài liệu đề xuất." />
        ) : null}
        {response === "invalid-slot" ? (
          <FlashToast
            tone="error"
            message="Khung giờ không còn hợp lệ. Vui lòng chọn lại một khung giờ được hiển thị trên trang."
          />
        ) : null}
        {response === "unavailable" ? (
          <FlashToast
            tone="error"
            message="Lời mời này đã được xử lý, hết hạn hoặc vừa thay đổi. Trang đã được cập nhật dữ liệu mới nhất."
          />
        ) : null}
        {proposal === "invalid" ? (
          <FlashToast tone="error" message="Chưa thể gửi báo lỗi. Vui lòng tải lại trang và thử lại." />
        ) : null}
        <p className="section-kicker">LỜI MỜI KẾT NỐI</p>
        <h1>Lời mời đang chờ phản hồi</h1>
        {!invitations.length ? (
          <p>Hiện bạn chưa có lời mời nào cần xử lý.</p>
        ) : (
          invitations.map((item) => (
            <article key={item.id} className="matching-summary">
              <h2>{item.projectTitle}</h2>
              <p>{item.description}</p>
              <p>
                Hạn phản hồi:{" "}
                {new Intl.DateTimeFormat("vi-VN", {
                  dateStyle: "short",
                  timeStyle: "short",
                  timeZone: "Asia/Ho_Chi_Minh",
                }).format(new Date(item.deadlineAt))}
              </p>
              {item.phase === "COUNTERED" ? (
                <p role="status">
                  Bạn đã đề xuất thời gian khác. Nhóm có tối đa 12 giờ để phản
                  hồi.
                </p>
              ) : (
                <>
                  <form
                    action={respondInvitationAction}
                    className="admin-login-form"
                  >
                    <input type="hidden" name="invitationId" value={item.id} />
                    <input
                      type="hidden"
                      name="phaseVersion"
                      value={item.phaseVersion}
                    />
                    <label>
                      Chọn khung giờ nhóm đã đề xuất
                      <select name="slot" required>
                        {item.offeredSlots.map((slot: any) => (
                          <option key={slot.value} value={slot.value}>
                            {new Intl.DateTimeFormat("vi-VN", {
                              dateStyle: "short",
                              timeStyle: "short",
                              timeZone: "Asia/Ho_Chi_Minh",
                            }).format(new Date(slot.startsAt))}
                          </option>
                        ))}
                      </select>
                    </label>
                    <label>
                      Khung giờ đề xuất lại (trong 30 ngày tới)
                      <select name="counterSlot">
                        {counterSlots.map((slot: any) => (
                          <option
                            key={`${slot.slotVersionId}|${slot.startsAt}`}
                            value={`${slot.slotVersionId}|${slot.startsAt}`}
                          >
                            {new Intl.DateTimeFormat("vi-VN", {
                              dateStyle: "short",
                              timeStyle: "short",
                              timeZone: "Asia/Ho_Chi_Minh",
                            }).format(new Date(slot.startsAt))}
                          </option>
                        ))}
                      </select>
                    </label>
                    <label>
                      Hình thức
                      <select name="mode">
                        <option value="TRUC_TIEP">Trực tiếp</option>
                        <option value="TRUC_TUYEN">Trực tuyến</option>
                      </select>
                    </label>
                    <div className="button-row">
                      <button
                        className="button button--primary"
                        name="action"
                        value="ACCEPT"
                      >
                        Chấp nhận
                      </button>
                      <button
                        className="button button--secondary"
                        name="action"
                        value="COUNTER"
                      >
                        Đề xuất lại
                      </button>
                    </div>
                    <label>
                      Lý do từ chối (nếu từ chối)
                      <input name="reason" />
                    </label>
                    <button
                      className="link-button"
                      name="action"
                      value="REJECT"
                    >
                      Từ chối lời mời
                    </button>
                  </form>
                  <form
                    action={reportProposalProblemAction}
                    className="admin-login-form"
                  >
                    <input type="hidden" name="invitationId" value={item.id} />
                    <input
                      type="hidden"
                      name="phaseVersion"
                      value={item.phaseVersion}
                    />
                    <label>
                      Báo lỗi proposal (nếu không mở được)
                      <input
                        name="proposalProblemReason"
                        minLength={1}
                        required
                      />
                    </label>
                    <button className="link-button" type="submit">
                      Gửi báo lỗi proposal
                    </button>
                  </form>
                </>
              )}
            </article>
          ))
        )}
      </section>
    </main>
  );
}
