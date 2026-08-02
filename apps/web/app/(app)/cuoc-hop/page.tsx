import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import {
  Bell,
  CalendarClock,
  ClipboardCheck,
  Mail,
  MapPin,
  Video,
} from "lucide-react";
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
  AWAITING_FEEDBACK: "Chờ phía còn lại đánh giá",
  DISPUTED: "Đang chờ làm rõ",
};

function deliveryStatusLabel(status: string) {
  if (status === "DELIVERED") return "Đã gửi";
  if (status === "FAILED") return "Chưa gửi được";
  return "Đang chờ gửi";
}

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
      <section className="otp-card meeting-page-card">
        <p className="section-kicker">
          {isGroup ? "XÁC NHẬN CUỘC GẶP" : "LỊCH GẶP"}
        </p>
        <h1>{isGroup ? "Quản lý cuộc gặp" : "Cuộc gặp của bạn"}</h1>
        {online && onlineNotice[online] ? (
          <FlashToast
            tone={online === "confirmed" ? "success" : "error"}
            message={onlineNotice[online]}
          />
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

        <div className="meeting-section-heading">
          <div>
            <p className="section-kicker">LỊCH HẸN</p>
            <h2>Cuộc gặp cần theo dõi</h2>
          </div>
          {confirmed.length ? <span>{confirmed.length} cuộc gặp</span> : null}
        </div>
        {!confirmed.length ? (
          <div className="meeting-empty-state">
            Chưa có cuộc gặp nào cần bạn theo dõi.
          </div>
        ) : (
          confirmed.map((item) => {
            const deliveries = (delivery.entries ?? []).filter(
              (entry) => entry.meetingId === item.meetingId,
            );

            return (
              <article key={item.meetingId} className="current-meeting-card">
                <header className="meeting-card__header">
                  <div>
                    <p className="section-kicker">CUỘC GẶP</p>
                    <h3>{item.projectTitle}</h3>
                    {!isGroup && item.groupCode ? (
                      <p>Nhóm: <strong>{item.groupCode}</strong></p>
                    ) : null}
                  </div>
                  <span
                    className={`meeting-status ${item.status === "AWAITING_FEEDBACK" ? "meeting-status--attention" : "meeting-status--ready"}`}
                  >
                    {item.status === "AWAITING_FEEDBACK"
                      ? "Cần đánh giá"
                      : "Đã sẵn sàng"}
                  </span>
                </header>

                <div className="meeting-card__details">
                  <div>
                    <CalendarClock size={19} aria-hidden="true" />
                    <span>Thời gian</span>
                    <strong>{formatDate(item.startsAt)}</strong>
                  </div>
                  <div>
                    {item.mode === "TRUC_TUYEN" ? (
                      <Video size={19} aria-hidden="true" />
                    ) : (
                      <MapPin size={19} aria-hidden="true" />
                    )}
                    <span>
                      {item.mode === "TRUC_TUYEN" ? "Hình thức" : "Địa điểm"}
                    </span>
                    <strong>
                      {item.mode === "TRUC_TUYEN"
                        ? "Trực tuyến qua Google Meet"
                        : item.roomName}
                    </strong>
                  </div>
                </div>

                {item.status === "AWAITING_FEEDBACK" ? (
                  <div className="meeting-card__prompt" role="status">
                    <ClipboardCheck size={20} aria-hidden="true" />
                    <div>
                      <strong>Phía nhóm đã gửi đánh giá.</strong>
                      <span>
                        Hãy gửi đánh giá của bạn để hoàn tất kết quả cuộc gặp.
                      </span>
                    </div>
                  </div>
                ) : null}

                <div className="meeting-card__actions">
                  {item.meetUrl ? (
                    <a
                      href={item.meetUrl}
                      target="_blank"
                      rel="noreferrer"
                      className="button button--secondary"
                    >
                      <Video size={18} aria-hidden="true" /> Mở Google Meet
                    </a>
                  ) : null}
                  <a
                    href={`/danh-gia-cuoc-hop?meetingId=${item.meetingId}`}
                    className="button button--primary"
                  >
                    <ClipboardCheck size={18} aria-hidden="true" /> Đánh giá & Ghi chú
                  </a>
                </div>

                <details className="meeting-delivery-log">
                  <summary>
                    <Bell size={17} aria-hidden="true" /> Lịch sử thông báo ({deliveries.length})
                  </summary>
                  <ul>
                    {deliveries.map((entry) => (
                      <li key={`${entry.recipientEmail}-${entry.channel}`}>
                        {entry.channel === "EMAIL" ? (
                          <Mail size={16} aria-hidden="true" />
                        ) : (
                          <Bell size={16} aria-hidden="true" />
                        )}
                        <span>
                          <strong>{entry.recipientEmail}</strong> ·{" "}
                          {entry.channel === "EMAIL" ? "Email" : "Thông báo"}
                        </span>
                        <em className={`delivery-status is-${entry.status.toLowerCase()}`}>
                          {deliveryStatusLabel(entry.status)}
                        </em>
                      </li>
                    ))}
                  </ul>
                </details>

                {item.status === "CONFIRMED" ? (
                  <details className="meeting-cancel">
                    <summary>Hủy cuộc gặp</summary>
                    <form action={cancelRoomAction} className="admin-login-form">
                      <input type="hidden" name="meetingId" value={item.meetingId} />
                      <label>
                        Lý do hủy
                        <input
                          name="reason"
                          required
                          minLength={1}
                          placeholder="Ví dụ: thay đổi kế hoạch"
                        />
                      </label>
                      <button className="button button--secondary">
                        Gửi yêu cầu hủy
                      </button>
                    </form>
                  </details>
                ) : null}
              </article>
            );
          })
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
