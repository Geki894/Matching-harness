import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { FlashToast } from "../../../src/ui/foundation/flash-toast";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  readGroupRoomConfirmations,
  readMeetingDeliveryLedger,
  readMeetingHistory,
  readProfileConfirmedMeetings,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import {
  cancelRoomAction,
  confirmOnlineMeetingAction,
  confirmRoomAction,
} from "./actions";

function formatDate(value: string) {
  return new Intl.DateTimeFormat("vi-VN", {
    dateStyle: "short",
    timeStyle: "short",
    timeZone: "Asia/Ho_Chi_Minh",
  }).format(new Date(value));
}

const onlineNotice: Record<string, string> = {
  confirmed:
    "Đã cấp Google Calendar và Google Meet riêng cho cuộc gặp. Link họp đã sẵn sàng trong phần cuộc gặp đã xác nhận.",
  retry:
    "Chưa thể cấp Google Meet ở lần này. Cặp đã ghép vẫn được giữ nguyên; bạn có thể thử lại, tối đa ba lần trước khi Admin nhận yêu cầu hỗ trợ.",
  unavailable:
    "Không thể bắt đầu cấp cuộc họp trực tuyến với trạng thái hiện tại. Hãy tải lại danh sách cuộc gặp hoặc chọn lại phương án phù hợp.",
};

const historyStatusLabel: Record<string, string> = {
  CANCELLED: "Đã hủy",
  COMPLETED: "Đã hoàn thành",
  NO_SHOW: "Có bên vắng mặt",
  AWAITING_FEEDBACK: "Chờ đánh giá",
  DISPUTED: "Đang chờ làm rõ",
};

export default async function CuocHopPage({
  searchParams,
}: {
  searchParams: Promise<{ online?: string; cancellation?: string }>;
}) {
  const { online, cancellation } = await searchParams;
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const session = await resolveCourseSession(token);
  const isGroup = session.role === "GROUP_LEADER";
  const isProfessional =
    session.role === "MENTOR" || session.role === "INVESTOR";
  if (session.outcome !== "AUTHORIZED" || (!isGroup && !isProfessional)) {
    redirect("/dang-nhap");
  }

  const [data, delivery, historyData] = await Promise.all([
    isGroup
      ? readGroupRoomConfirmations(token)
      : readProfileConfirmedMeetings(token),
    readMeetingDeliveryLedger(token),
    readMeetingHistory(token),
  ]);
  const pending = ("meetings" in data ? data.meetings : []) as any[];
  const confirmed = (data.confirmedMeetings ?? []) as any[];
  const rooms = ("rooms" in data ? data.rooms : []) as any[];
  const history = historyData.meetings ?? [];

  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">
          {isGroup ? "XÁC NHẬN CUỘC GẶP" : "LỊCH GẶP"}
        </p>
        <h1>{isGroup ? "Quản lý cuộc gặp" : "Cuộc gặp của bạn"}</h1>
        {online && onlineNotice[online] ? (
          <p role="status">{onlineNotice[online]}</p>
        ) : null}
        {cancellation === "cancelled" ? (
          <FlashToast message="Đã hủy cuộc gặp và giải phóng lịch/phòng liên quan." />
        ) : null}
        {cancellation === "pending-approval" ? (
          <FlashToast
            tone="error"
            message="Cuộc gặp còn dưới 12 giờ. Yêu cầu hủy đã được gửi để Admin xem xét."
          />
        ) : null}
        {cancellation === "unavailable" ? (
          <FlashToast
            tone="error"
            message="Chưa thể hủy vì cuộc gặp đã bắt đầu, đã được xử lý hoặc vừa thay đổi."
          />
        ) : null}

        {isGroup &&
          (!pending.length ? (
            <p>Chưa có cuộc gặp nào cần chọn phòng hoặc tạo Google Meet.</p>
          ) : (
            <>
              <h2>Cần chuẩn bị cuộc gặp</h2>
              {pending.map((item) => (
              <article key={item.invitationId} className="matching-summary">
                <h2>{item.projectTitle}</h2>
                <p>Đồng hành cùng: {item.candidateName}</p>
                {item.mode === "TRUC_TUYEN" ? (
                  <>
                    <p>
                      Hình thức online đã được mentor/nhà đầu tư chọn. Hệ thống
                      sẽ tạo Calendar event và Google Meet riêng cho cuộc gặp.
                    </p>
                    <form
                      action={confirmOnlineMeetingAction}
                      className="admin-login-form"
                    >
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
                      {item.pendingMeetingId ? (
                        <input
                          type="hidden"
                          name="pendingMeetingId"
                          value={item.pendingMeetingId}
                        />
                      ) : null}
                      {item.recoveryAttempts ? (
                        <p role="status">
                          Đã thử tạo tài nguyên {item.recoveryAttempts}/3 lần.
                          Hệ thống vẫn giữ nguyên cặp đã ghép.
                        </p>
                      ) : null}
                      <button className="button button--primary">
                        {item.pendingMeetingId
                          ? "Thử tạo Google Meet lại"
                          : "Tạo Google Meet"}
                      </button>
                    </form>
                  </>
                ) : (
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
                )}
              </article>
              ))}
            </>
          ))}

        <h2>Cuộc gặp đã xác nhận</h2>
        {!confirmed.length ? (
          <p>Chưa có cuộc gặp nào được cấp tài nguyên.</p>
        ) : (
          confirmed.map((item) => (
            <article key={item.meetingId} className="matching-summary">
              <h3>{item.projectTitle}</h3>
              {!isGroup && item.groupCode ? (
                <p>Nhóm: {item.groupCode}</p>
              ) : null}
              <p>
                {item.mode === "TRUC_TUYEN"
                  ? "Trực tuyến qua Google Meet"
                  : item.roomName}
                {" · "}
                {formatDate(item.startsAt)}
              </p>
              {item.meetUrl ? (
                <p>
                  <a href={item.meetUrl} target="_blank" rel="noreferrer">
                    Mở Google Meet
                  </a>
                </p>
              ) : null}
              {(delivery.entries ?? [])
                .filter((entry) => entry.meetingId === item.meetingId)
                .map((entry) => (
                  <p
                    key={`${entry.recipientEmail}-${entry.channel}`}
                    role="status"
                  >
                    {entry.channel === "EMAIL" ? "Email" : "Thông báo"} tới{" "}
                    {entry.recipientEmail}:{" "}
                    {entry.status === "DELIVERED"
                      ? "đã gửi"
                      : entry.status === "FAILED"
                        ? "chưa gửi được"
                        : "đang chờ gửi"}
                    .
                  </p>
                ))}
              <div className="button-row" style={{ marginTop: "0.5rem" }}>
                <a
                  href={`/danh-gia-cuoc-hop?meetingId=${item.meetingId}`}
                  className="button button--secondary"
                >
                  Đánh giá & Ghi chú
                </a>
              </div>
              <form
                action={cancelRoomAction}
                className="admin-login-form"
                style={{ marginTop: "0.5rem" }}
              >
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

        <section className="meeting-history" aria-labelledby="meeting-history-title">
          <div className="meeting-history__heading">
            <div>
              <p className="section-kicker">LỊCH SỬ</p>
              <h2 id="meeting-history-title">Lịch sử cuộc gặp</h2>
            </div>
            <span>{history.length} cuộc gặp gần nhất</span>
          </div>
          {!history.length ? (
            <p className="form-hint">Chưa có cuộc gặp nào trong lịch sử.</p>
          ) : (
            <div className="meeting-history__list">
              {history.map((item) => (
                <article key={item.meetingId} className="meeting-history__item">
                  <div>
                    <h3>{item.projectTitle}</h3>
                    <p>
                      {isGroup ? "Đồng hành cùng" : "Nhóm"}: {item.counterpartyName}
                      {" · "}{formatDate(item.startsAt)}
                    </p>
                  </div>
                  <div className="meeting-history__meta">
                    <span className={`meeting-history__status is-${item.status.toLowerCase()}`}>
                      {historyStatusLabel[item.status] ?? item.status}
                    </span>
                    <span>{item.mode === "TRUC_TUYEN" ? "Trực tuyến" : "Trực tiếp"}</span>
                  </div>
                  {item.cancellationReason ? (
                    <p className="meeting-history__reason">Lý do hủy: {item.cancellationReason}</p>
                  ) : null}
                </article>
              ))}
            </div>
          )}
        </section>
      </section>
    </main>
  );
}
