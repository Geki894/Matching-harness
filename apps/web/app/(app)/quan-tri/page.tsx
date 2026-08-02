import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolvePrivilegedSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  readLateCancellationQueue,
  readResourceRecoveryQueue,
  readProfessionalReviewQueue,
  readRecipientContainmentQueue,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import { readPersonInvitationQueue } from "../../../src/modules/groups/infrastructure/s04_6/person-invitation-adapter";
import { readLeaderRosterProposalQueue } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";
import { readOutboxOperations } from "../../../src/modules/communications/infrastructure/s03_1/outbox-operations-adapter";
import { readAdminDisputes } from "../../../src/modules/feedback/infrastructure/feedback-adapter";
import { readAdminEnforcementDashboard } from "../../../src/modules/enforcement/infrastructure/enforcement-adapter";
import {
  cancelFinalRecoveryAction,
  containRecipientAction,
  decideProfessionalProfileAction,
  provideManualMeetAction,
  reopenProfessionalProfileAction,
  revokeProfessionalProfileAction,
  runBrevoDemoSmokeAction,
  issuePersonInvitationAction,
  issueAdminInvitationAction,
  resolveLateCancellationAction,
  reviewLeaderRosterProposalAction,
  resolveDeadLetterAction,
  resolveOutcomeDisputeAction,
  issueAdminSanctionAction,
  decideSanctionAppealAction,
} from "./actions";
import {
  AdminTabPanel,
  AdminTabs,
} from "../../../src/ui/foundation/admin-tabs";

const mailStatusMessage: Record<string, string> = {
  accepted:
    "Email kiểm tra đã được Brevo tiếp nhận. Hãy kiểm tra hộp thư allowlist.",
  disarmed:
    "Gửi email thật đang tắt. Chỉ bật egress khi bạn muốn gửi email kiểm tra.",
  recipient_not_allowed: "Không có email allowlist hợp lệ để gửi kiểm tra.",
  not_configured:
    "Cấu hình Brevo chưa đủ; kiểm tra sender, API key và allowlist ở server.",
  rejected:
    "Brevo từ chối email kiểm tra. Kiểm tra sender đã xác minh và API key.",
};

const invitationStatusMessage: Record<string, string> = {
  delivered:
    "Brevo đã tiếp nhận email lời mời. Việc nhận email không tự cấp quyền; người nhận vẫn cần hoàn tất luồng phù hợp.",
  queued:
    "Đã tạo lời mời nội bộ và ghi vào outbox demo. Email lời mời chưa được gửi thật; email xác thực cũng không tự cấp quyền.",
  invalid: "Email hoặc loại lời mời chưa hợp lệ.",
  failed: "Không thể tạo lời mời ở thời điểm này. Hãy thử lại sau.",
};

const invitationStatusLabel: Record<string, string> = {
  PENDING: "Chờ người nhận xác nhận",
  CLAIMED: "Đã xác nhận email",
  EXPIRED: "Đã hết hạn",
  CANCELLED: "Đã hủy",
};

const invitationDeliveryLabel: Record<string, string> = {
  DELIVERED: "Email đã được Brevo tiếp nhận",
  QUEUED: "Chưa gửi email thật",
  FAILED: "Email gửi thất bại",
};

const adminInvitationMessage: Record<string, string> = {
  delivered:
    "Đã gửi lời mời Admin. Người nhận cần mở trang kích hoạt và thiết lập mật khẩu cùng Authenticator.",
  queued:
    "Đã tạo lời mời Admin nội bộ. Email thật chưa được gửi; hãy cung cấp mã kích hoạt cho người nhận trong môi trường demo.",
  invalid: "Email Admin chưa hợp lệ.",
  failed: "Không thể tạo lời mời Admin. Hãy tải lại trang và thử lại.",
};

const professionalStatusMessage: Record<string, string> = {
  active:
    "Đã duyệt hồ sơ. Quyền nhận lời mời chỉ có hiệu lực sau khi giao dịch này hoàn tất.",
  rejected: "Đã từ chối hồ sơ và lưu ghi chú quyết định.",
  reopened:
    "Đã mở lại hồ sơ để người đăng ký bổ sung; hồ sơ chưa được kích hoạt.",
  revoked:
    "Đã thu hồi hồ sơ. Các lượt ghép mới bị chặn, lịch sử cuộc gặp vẫn được giữ.",
  "self-review":
    "Bạn không thể tự duyệt hoặc tự từ chối hồ sơ thuộc chính tài khoản Admin này. Hãy dùng một Admin khác để duyệt.",
  "step-up":
    "Để duyệt hồ sơ, hãy đăng xuất rồi đăng nhập Admin lại và thực hiện thao tác trong vòng 15 phút.",
  failed:
    "Không thể áp dụng quyết định. Phiên Admin có thể đã quá 15 phút hoặc hồ sơ đã đổi trạng thái; hãy tải lại và thử lại.",
};

const roleLabel = (role: string | undefined) => {
  switch (role) {
    case "INVESTOR":
    case "NHA_DAU_TU":
      return "Nhà đầu tư";
    case "MENTOR":
      return "Mentor";
    case "GROUP_LEADER":
    case "NHOM":
      return "Trưởng nhóm";
    case "ADMIN":
    case "QUAN_TRI":
      return "Quản trị viên";
    default:
      return role ?? "Chưa xác định";
  }
};

const profileStatusLabel = (status: string | undefined) => {
  switch (status) {
    case "ACTIVE":
      return "Đang hoạt động";
    case "REQUESTED":
      return "Chờ phê duyệt";
    case "REJECTED":
      return "Đã từ chối";
    case "REVOKED":
      return "Đã thu hồi";
    default:
      return status ?? "Chưa xác định";
  }
};

export default async function QuanTriPage({
  searchParams,
}: {
  searchParams: Promise<{
    mail?: string;
    invite?: string;
    adminInvite?: string;
    professional?: string;
    outbox?: string;
  }>;
}) {
  const params = await searchParams;
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");

  const session = await resolvePrivilegedSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/quan-tri/dang-nhap");
  const queueResults = await Promise.allSettled([
    readLateCancellationQueue(token),
    readResourceRecoveryQueue(token),
    readProfessionalReviewQueue(token),
    readRecipientContainmentQueue(token),
    readPersonInvitationQueue(token),
    readLeaderRosterProposalQueue(token),
    readOutboxOperations(token),
    readAdminDisputes(token),
    readAdminEnforcementDashboard(token),
  ]);
  const [
    lateQueue,
    recoveryQueue,
    profileQueue,
    containmentQueue,
    invitationQueue,
    rosterProposalQueue,
    outboxOperations,
    disputesData,
    enforcementData,
  ] = queueResults.map((result) =>
    result.status === "fulfilled" ? result.value : {},
  ) as Array<Record<string, unknown>>;
  const hasUnavailableQueue = queueResults.some(
    (result) => result.status === "rejected",
  );
  const lateRequests = (lateQueue.requests ?? []) as Array<any>;
  const recoveryIncidents = (recoveryQueue.incidents ?? []) as Array<any>;
  const profiles = (profileQueue.profiles ?? []) as Array<any>;
  const containmentIncidents = (containmentQueue.incidents ?? []) as Array<any>;
  const issuedInvitations = (invitationQueue.invitations ?? []) as Array<any>;
  const rosterProposals = (rosterProposalQueue.proposals ?? []) as Array<any>;
  const deadLetters = (outboxOperations.deadLetters ?? []) as Array<any>;
  const disputes = (disputesData.disputes ?? []) as Array<any>;
  const reports = (enforcementData.reports ?? []) as Array<any>;
  const sanctions = (enforcementData.sanctions ?? []) as Array<any>;
  const adminAppeals = (enforcementData.appeals ?? []) as Array<any>;

  return (
    <main className="admin-shell">
      <section className="admin-card" aria-labelledby="admin-home-title">
        <p className="section-kicker">CỔNG QUẢN TRỊ</p>
        <h1 id="admin-home-title">Phiên quản trị đã được xác thực</h1>
        <p>
          Bạn đang làm việc trong <strong>không gian quản trị hệ thống</strong>.
          Từ đây, bạn có thể theo dõi hàng đợi, quản lý lời mời và xử lý các yêu
          cầu cần phê duyệt.
        </p>
        <dl className="admin-session-summary">
          <div>
            <dt>Vai trò</dt>
            <dd>{roleLabel(session.role)}</dd>
          </div>
          <div>
            <dt>Chính sách phiên</dt>
            <dd>Tự đăng xuất sau 60 phút không hoạt động</dd>
          </div>
        </dl>
        {hasUnavailableQueue ? (
          <p role="status">
            Một hàng đợi vận hành tạm thời chưa tải được. Các chức năng quản trị
            khác vẫn hoạt động; hãy tải lại trang sau ít phút.
          </p>
        ) : null}
        <AdminTabs>
          <AdminTabPanel value="overview">
            <h2>Kiểm tra email demo</h2>
            <p>
              Email chỉ được gửi đến allowlist khi egress thật đã được bật trong
              cấu hình server. Nội dung kiểm tra không chứa proposal hoặc dữ
              liệu cuộc họp.
            </p>
            <form action={runBrevoDemoSmokeAction}>
              <button className="button button--secondary">
                Gửi email kiểm tra Brevo
              </button>
            </form>
            {params.mail && mailStatusMessage[params.mail] ? (
              <p role="status">{mailStatusMessage[params.mail]}</p>
            ) : null}
            <h2>Mời người tham gia</h2>
            <p>
              Lời mời chỉ xác nhận email; không tự cấp quyền Nhóm, Mentor hoặc
              Nhà đầu tư. Quyền chỉ xuất hiện sau roster hoặc quy trình duyệt
              phù hợp.
            </p>
            <form
              action={issuePersonInvitationAction}
              className="admin-login-form"
            >
              <label>
                Email người nhận
                <input
                  name="email"
                  type="email"
                  required
                  placeholder="tennguoinhan@example.com"
                />
              </label>
              <label>
                Mục đích lời mời
                <select name="targetKind" defaultValue="MENTOR">
                  <option value="MENTOR">Mentor</option>
                  <option value="INVESTOR">Nhà đầu tư</option>
                  <option value="LEADER">Nhóm trưởng</option>
                </select>
              </label>
              <button className="button button--secondary">Tạo lời mời</button>
            </form>
            {params.invite && invitationStatusMessage[params.invite] ? (
              <p role="status">{invitationStatusMessage[params.invite]}</p>
            ) : null}
            <h2>Mời quản trị viên</h2>
            <p>
              Chỉ Admin hiện tại mới có thể tạo lời mời quản trị viên. Người
              nhận vẫn phải tự kích hoạt mật khẩu và lớp bảo vệ Authenticator;
              lời mời không cấp quyền ngay lập tức.
            </p>
            <form
              action={issueAdminInvitationAction}
              className="admin-login-form admin-invite-form"
            >
              <label>
                Email quản trị viên mới
                <input
                  name="email"
                  type="email"
                  required
                  placeholder="admin-moi@example.com"
                />
              </label>
              <button className="button button--primary">
                Tạo lời mời Admin
              </button>
            </form>
            {params.adminInvite &&
            adminInvitationMessage[params.adminInvite] ? (
              <p className="form-notice" role="status">
                {adminInvitationMessage[params.adminInvite]}
              </p>
            ) : null}
            {params.professional &&
            professionalStatusMessage[params.professional] ? (
              <p role="status">
                {professionalStatusMessage[params.professional]}
              </p>
            ) : null}
            {params.outbox === "resolved" ? (
              <p role="status">Đã lưu quyết định xử lý lỗi delivery.</p>
            ) : null}
            {params.outbox === "failed" ? (
              <p className="form-error" role="status">
                Không thể xử lý lỗi delivery; hãy tải lại và thử lại.
              </p>
            ) : null}
            {issuedInvitations.length ? (
              <ul className="meeting-list" aria-label="Lời mời đã tạo">
                {issuedInvitations.slice(0, 5).map((invitation) => (
                  <li key={invitation.id}>
                    <strong>{invitation.email}</strong> ·{" "}
                    {invitation.targetKind} ·{" "}
                    {invitationStatusLabel[invitation.status] ??
                      "Không xác định"}{" "}
                    ·{" "}
                    {invitationDeliveryLabel[invitation.deliveryStatus] ??
                      "Không rõ delivery"}
                  </li>
                ))}
              </ul>
            ) : null}
            <p>
              <a
                className="button button--primary"
                href="/quan-tri/nhap-du-lieu"
              >
                Import roster nhóm
              </a>
            </p>
            <p>
              <a
                className="button button--secondary"
                href="/quan-tri/nhap-chuyen-gia"
              >
                Import Mentor và Nhà đầu tư
              </a>
            </p>
          </AdminTabPanel>
          <AdminTabPanel value="approval">
            <h2>Đề xuất roster từ Leader</h2>
            {!rosterProposals.length ? (
              <p>Không có đề xuất roster nào đang chờ duyệt.</p>
            ) : (
              rosterProposals.map((proposal) => (
                <article key={proposal.id} className="matching-summary">
                  <p>
                    <strong>{proposal.groupCode}</strong> · {proposal.mode} ·{" "}
                    {proposal.rows} dòng
                  </p>
                  <form
                    action={reviewLeaderRosterProposalAction}
                    className="admin-login-form"
                  >
                    <input
                      type="hidden"
                      name="proposalId"
                      value={proposal.id}
                    />
                    <label>
                      Ghi chú quyết định
                      <input name="reason" minLength={1} required />
                    </label>
                    <div className="button-row">
                      <button
                        className="button button--primary"
                        name="decision"
                        value="APPROVE"
                      >
                        Duyệt roster
                      </button>
                      <button
                        className="button button--secondary"
                        name="decision"
                        value="REJECT"
                      >
                        Từ chối
                      </button>
                    </div>
                  </form>
                </article>
              ))
            )}
            <div className="admin-quick-links">
              <a className="button button--secondary" href="/quan-tri/calendar">
                Kết nối Google Calendar
              </a>
              <a className="button button--secondary" href="/quan-tri/cau-hinh">
                Cấu hình lịch, phòng và lĩnh vực
              </a>
            </div>
            <h2>Duyệt mentor và nhà đầu tư</h2>
            {params.professional &&
            professionalStatusMessage[params.professional] ? (
              <p className="form-notice" role="status">
                {professionalStatusMessage[params.professional]}
              </p>
            ) : null}
            {!profiles.length ? (
              <p>Không có hồ sơ chuyên gia cần xử lý.</p>
            ) : (
              profiles.map((profile) => (
                <article key={profile.id} className="matching-summary">
                  <h3>
                    {profile.name || profile.email} · {roleLabel(profile.type)}
                  </h3>
                  <p>
                    {profile.organization || ""}{" "}
                    {profile.title ? `· ${profile.title}` : ""}
                  </p>
                  <p>
                    Trạng thái:{" "}
                    <strong>{profileStatusLabel(profile.status)}</strong>
                  </p>
                  {profile.evidenceUrl ? (
                    <p>
                      <a
                        href={profile.evidenceUrl}
                        target="_blank"
                        rel="noreferrer"
                      >
                        Xem minh chứng hồ sơ
                      </a>
                    </p>
                  ) : null}
                  <form
                    action={
                      profile.status === "REQUESTED"
                        ? decideProfessionalProfileAction
                        : profile.status === "ACTIVE"
                          ? revokeProfessionalProfileAction
                          : reopenProfessionalProfileAction
                    }
                    className="admin-login-form"
                  >
                    <input type="hidden" name="profileId" value={profile.id} />
                    <input
                      type="hidden"
                      name="version"
                      value={profile.version}
                    />
                    <label>
                      Ghi chú quyết định
                      <input name="reason" minLength={1} required />
                    </label>
                    {profile.status === "REQUESTED" ? (
                      <div className="button-row">
                        <button
                          className="button button--primary"
                          name="decision"
                          value="APPROVE"
                        >
                          Duyệt hồ sơ
                        </button>
                        <button
                          className="button button--secondary"
                          name="decision"
                          value="REJECT"
                        >
                          Từ chối
                        </button>
                      </div>
                    ) : profile.status === "ACTIVE" ? (
                      <button className="button button--secondary">
                        Thu hồi profile
                      </button>
                    ) : (
                      <button className="button button--primary">
                        Mở lại để bổ sung
                      </button>
                    )}
                  </form>
                </article>
              ))
            )}
          </AdminTabPanel>
          <AdminTabPanel value="operations">
            <h2>Delivery cần xử lý</h2>
            {!deadLetters.length ? (
              <p>Không có delivery lỗi cần xử lý thủ công.</p>
            ) : (
              deadLetters.map((item) => (
                <article key={item.id} className="matching-summary">
                  <p>
                    <strong>{item.kind || "DELIVERY"}</strong> ·{" "}
                    {item.subject || "Không có tiêu đề"}
                  </p>
                  <p>{item.reason}</p>
                  <form
                    action={resolveDeadLetterAction}
                    className="admin-login-form"
                  >
                    <input type="hidden" name="deadLetterId" value={item.id} />
                    <label>
                      Ghi chú xử lý
                      <input
                        name="reason"
                        required
                        minLength={1}
                        placeholder="Lý do hoặc hướng xử lý"
                      />
                    </label>
                    <div className="button-row">
                      <button
                        className="button button--primary"
                        name="decision"
                        value="REQUEUE"
                      >
                        Thử gửi lại
                      </button>
                      <button
                        className="button button--secondary"
                        name="decision"
                        value="ACKNOWLEDGE"
                      >
                        Đã ghi nhận
                      </button>
                      <button
                        className="link-button"
                        name="decision"
                        value="SUPERSEDE"
                      >
                        Không gửi nữa
                      </button>
                    </div>
                  </form>
                </article>
              ))
            )}
            <h2>Khoanh vùng người nhận</h2>
            {!containmentIncidents.length ? (
              <p>Không có recipient nào đang cần gỡ khỏi Calendar.</p>
            ) : (
              containmentIncidents.map((incident) => (
                <article key={incident.id} className="matching-summary">
                  <p>
                    <strong>{incident.recipientEmail}</strong> đã bị thu hồi;
                    chỉ hoàn tất khi Calendar read-back xác nhận đã gỡ người
                    này.
                  </p>
                  <form action={containRecipientAction}>
                    <input
                      type="hidden"
                      name="incidentId"
                      value={incident.id}
                    />
                    <input
                      type="hidden"
                      name="generation"
                      value={incident.generation}
                    />
                    <input
                      type="hidden"
                      name="recipientEmail"
                      value={incident.recipientEmail}
                    />
                    <input
                      type="hidden"
                      name="providerEventId"
                      value={incident.providerEventId ?? ""}
                    />
                    <button className="button button--secondary">
                      Gỡ khỏi Google Calendar và xác minh
                    </button>
                  </form>
                </article>
              ))
            )}
            <h2>Khôi phục tài nguyên cuộc họp</h2>
            {!recoveryIncidents.length ? (
              <p>Không có lỗi Google Meet/Calendar nào cần xử lý thủ công.</p>
            ) : (
              recoveryIncidents.map((incident) => (
                <article key={incident.id} className="matching-summary">
                  <h3>{incident.projectTitle}</h3>
                  <p>
                    Google chưa cấp được tài nguyên sau {incident.attemptCount}
                    /3 lần thử. Mã lỗi: <code>{incident.lastErrorCode}</code>
                  </p>
                  <p>
                    Cuộc gặp:{" "}
                    {new Intl.DateTimeFormat("vi-VN", {
                      dateStyle: "short",
                      timeStyle: "short",
                      timeZone: "Asia/Ho_Chi_Minh",
                    }).format(new Date(incident.startsAt))}
                  </p>
                  <p>
                    Cặp nhóm và mentor/nhà đầu tư vẫn được giữ nguyên. Công cụ
                    cấp link Meet thủ công hoặc hủy không quy lỗi đang khả dụng.
                  </p>
                  <form
                    action={provideManualMeetAction}
                    className="admin-login-form"
                  >
                    <input
                      type="hidden"
                      name="incidentId"
                      value={incident.id}
                    />
                    <label>
                      Link Google Meet đã kiểm tra
                      <input
                        name="meetUrl"
                        type="url"
                        required
                        placeholder="https://meet.google.com/xxx-xxxx-xxx"
                      />
                    </label>
                    <button className="button button--primary">
                      Cấp link thủ công
                    </button>
                  </form>
                  <form action={cancelFinalRecoveryAction}>
                    <input
                      type="hidden"
                      name="incidentId"
                      value={incident.id}
                    />
                    <button className="link-button">
                      Hủy không quy lỗi khi đã vào mốc 6 giờ
                    </button>
                  </form>
                </article>
              ))
            )}
            <h2>Yêu cầu hủy muộn</h2>
            {!lateRequests.length ? (
              <p>Không có yêu cầu hủy muộn nào đang chờ xử lý.</p>
            ) : (
              lateRequests.map((request) => (
                <article key={request.id} className="matching-summary">
                  <h3>{request.projectTitle}</h3>
                  <p>
                    Lý do từ {request.requestedBy}: {request.reason}
                  </p>
                  <p>
                    Giờ họp:{" "}
                    {new Intl.DateTimeFormat("vi-VN", {
                      dateStyle: "short",
                      timeStyle: "short",
                      timeZone: "Asia/Ho_Chi_Minh",
                    }).format(new Date(request.startsAt))}
                  </p>
                  <form
                    action={resolveLateCancellationAction}
                    className="admin-login-form"
                  >
                    <input
                      type="hidden"
                      name="lateRequestId"
                      value={request.id}
                    />
                    <label>
                      Ghi chú quyết định
                      <input name="reason" required minLength={1} />
                    </label>
                    <div className="button-row">
                      <button
                        className="button button--primary"
                        name="decision"
                        value="APPROVE"
                      >
                        Duyệt hủy muộn
                      </button>
                      <button
                        className="button button--secondary"
                        name="decision"
                        value="DENY"
                      >
                        Từ chối yêu cầu
                      </button>
                    </div>
                  </form>
                </article>
              ))
            )}
          </AdminTabPanel>
          <AdminTabPanel value="enforcement">
            <h2>Tranh chấp & Mâu thuẫn cuộc gặp (Disputes)</h2>
            {!disputes.length ? (
              <p>Không có tranh chấp báo cáo cuộc gặp nào.</p>
            ) : (
              disputes.map((item) => (
                <article
                  key={item.disputeId}
                  className="matching-summary"
                  style={{ marginBottom: "1rem" }}
                >
                  <h3>Dự án: {item.projectTitle}</h3>
                  <p>
                    Nhóm: {item.groupCode} · Đối tác: {item.candidateName}
                  </p>
                  <p>
                    Trạng thái tranh chấp:{" "}
                    <strong>
                      {item.disputeStatus === "RESOLVED"
                        ? "Đã xử lý"
                        : "Mở (Chờ Admin xử lý)"}
                    </strong>
                  </p>

                  <div
                    style={{
                      background: "#f8fafc",
                      padding: "0.75rem",
                      borderRadius: "6px",
                      margin: "0.5rem 0",
                    }}
                  >
                    <p>
                      <strong>Lời khai các bên (Testimonies):</strong>
                    </p>
                    {(item.submissions ?? []).map((sub: any, idx: number) => (
                      <p
                        key={idx}
                        style={{ fontSize: "0.9rem", marginBottom: "0.25rem" }}
                      >
                        •{" "}
                        <strong>
                          {sub.actorRole === "GROUP_LEADER"
                            ? "Trưởng nhóm"
                            : "Mentor/Nhà đầu tư"}
                          :
                        </strong>{" "}
                        Báo cáo{" "}
                        {sub.reportedOutcome === "COMPLETED"
                          ? "Đã diễn ra thành công"
                          : "Vắng mặt (No-show)"}
                        {sub.rating ? ` (${sub.rating} sao)` : ""}
                        {sub.privateComment
                          ? ` — Ghi chú: "${sub.privateComment}"`
                          : ""}
                      </p>
                    ))}
                  </div>

                  {item.resolution ? (
                    <p role="status" style={{ color: "#166534" }}>
                      Đã giải quyết ngày{" "}
                      {new Date(item.resolution.resolvedAt).toLocaleString(
                        "vi-VN",
                      )}
                      : <strong>{item.resolution.resolution}</strong> (
                      {item.resolution.reason})
                    </p>
                  ) : (
                    <form
                      action={resolveOutcomeDisputeAction}
                      className="admin-login-form"
                      style={{ marginTop: "0.5rem" }}
                    >
                      <input
                        type="hidden"
                        name="disputeId"
                        value={item.disputeId}
                      />

                      <label>
                        Quyết định của Admin
                        <select name="resolution">
                          <option value="COMPLETED">
                            Cuộc gặp đã diễn ra (Bỏ qua mâu thuẫn nhỏ)
                          </option>
                          <option value="IDENTIFIED_SIDE_NO_SHOW">
                            Xác định một bên vắng mặt (No-show)
                          </option>
                          <option value="INSUFFICIENT_EVIDENCE">
                            Không đủ bằng chứng (Khép hồ sơ)
                          </option>
                        </select>
                      </label>

                      <label>
                        Bên chịu trách nhiệm / Vi phạm
                        <select name="faultSide">
                          <option value="NONE">Không áp lỗi cho bên nào</option>
                          <option value="GROUP">Phía Nhóm sinh viên</option>
                          <option value="PROFESSIONAL">
                            Phía Mentor / Nhà đầu tư
                          </option>
                          <option value="BOTH">Cả hai phía</option>
                        </select>
                      </label>

                      <label>
                        Lý do giải quyết của Admin (Bắt buộc)
                        <input
                          name="reason"
                          required
                          minLength={5}
                          placeholder="Nhập lý do kết luận căn cứ theo bằng chứng..."
                        />
                      </label>

                      <button
                        className="button button--primary"
                        style={{ marginTop: "0.5rem" }}
                      >
                        Xác nhận giải quyết tranh chấp
                      </button>
                    </form>
                  )}
                </article>
              ))
            )}
            <h2>Báo cáo vi phạm từ người dùng</h2>
            {!reports.length ? (
              <p>Chưa có báo cáo vi phạm nào từ người dùng.</p>
            ) : (
              reports.map((item) => (
                <article
                  key={item.id}
                  className="matching-summary"
                  style={{ marginBottom: "1rem" }}
                >
                  <h3>
                    Báo cáo từ {item.reporterRole}: {item.category}
                  </h3>
                  <p>
                    Đối tượng bị báo cáo:{" "}
                    <strong>
                      {item.targetType} ({item.targetId})
                    </strong>
                  </p>
                  <p>
                    Mô tả vi phạm: <em>"{item.reasonText}"</em>
                  </p>
                  {item.evidenceUrl ? (
                    <p>
                      <a
                        href={item.evidenceUrl}
                        target="_blank"
                        rel="noreferrer"
                      >
                        Xem minh chứng đính kèm
                      </a>
                    </p>
                  ) : null}
                  <p className="text-muted" style={{ fontSize: "0.8rem" }}>
                    Ngày gửi: {new Date(item.createdAt).toLocaleString("vi-VN")}
                  </p>
                </article>
              ))
            )}

            <h2>Xử lý kỷ luật & Cảnh cáo (Issue Sanction)</h2>
            <form
              action={issueAdminSanctionAction}
              className="admin-login-form"
              style={{
                marginBottom: "1.5rem",
                background: "#f8fafc",
                padding: "1rem",
                borderRadius: "6px",
              }}
            >
              <label>
                Đối tượng áp dụng kỷ luật
                <select name="targetType">
                  <option value="PROFESSIONAL">Mentor / Nhà đầu tư</option>
                  <option value="GROUP">Nhóm sinh viên</option>
                </select>
              </label>

              <label>
                Mã ID đối tượng (Profile ID hoặc Group ID)
                <input
                  name="targetId"
                  required
                  placeholder="Nhập UUID đối tượng..."
                />
              </label>

              <label>
                Hình thức xử lý
                <select name="sanctionType">
                  <option value="WARNING">Cảnh cáo (Warning)</option>
                  <option value="RESTRICT_MATCHING">
                    Tạm hạn chế ghép nối (Restrict Matching)
                  </option>
                  <option value="SOFT_BAN_TEMPORARY">
                    Soft-ban có thời hạn (Temporary Ban)
                  </option>
                  <option value="SOFT_BAN_INDEFINITE">
                    Soft-ban vĩnh viễn (Indefinite Ban)
                  </option>
                </select>
              </label>

              <label>
                Thời hạn (Số ngày, để trống nếu vĩnh viễn)
                <input
                  type="number"
                  name="durationDays"
                  min={1}
                  placeholder="Ví dụ: 30"
                />
              </label>

              <label>
                Lý do xử lý kỷ luật (Bắt buộc)
                <input
                  name="reason"
                  required
                  minLength={5}
                  placeholder="Nhập lý do chi tiết căn cứ quyết định..."
                />
              </label>

              <button
                className="button button--primary"
                style={{ marginTop: "0.5rem" }}
              >
                Ban hành quyết định xử lý
              </button>
            </form>

            <h2>Đơn kháng nghị kỷ luật (Appeals Queue)</h2>
            {!adminAppeals.length ? (
              <p>Không có đơn kháng nghị nào đang chờ xử lý.</p>
            ) : (
              adminAppeals.map((appeal) => (
                <article
                  key={appeal.id}
                  className="matching-summary"
                  style={{ marginBottom: "1rem" }}
                >
                  <h3>Đơn kháng nghị từ {appeal.appellantType}</h3>
                  <p>
                    Mã quyết định bị kháng nghị:{" "}
                    <code>{appeal.sanctionId}</code>
                  </p>
                  <p>
                    Lý do kháng nghị: <em>"{appeal.appealReason}"</em>
                  </p>
                  {appeal.evidenceUrl ? (
                    <p>
                      <a
                        href={appeal.evidenceUrl}
                        target="_blank"
                        rel="noreferrer"
                      >
                        Xem minh chứng kháng nghị
                      </a>
                    </p>
                  ) : null}
                  <p>
                    Trạng thái đơn: <strong>{appeal.status}</strong>
                  </p>

                  {appeal.decision ? (
                    <p role="status" style={{ color: "#166534" }}>
                      Đã quyết định ngày{" "}
                      {new Date(appeal.decision.decidedAt).toLocaleString(
                        "vi-VN",
                      )}
                      : <strong>{appeal.decision.decision}</strong> (
                      {appeal.decision.reason})
                    </p>
                  ) : (
                    <form
                      action={decideSanctionAppealAction}
                      className="admin-login-form"
                      style={{ marginTop: "0.5rem" }}
                    >
                      <input type="hidden" name="appealId" value={appeal.id} />

                      <label>
                        Quyết định giải quyết đơn
                        <select name="decision">
                          <option value="UPHOLD">
                            Giữ nguyên án phạt (Uphold)
                          </option>
                          <option value="SHORTEN">
                            Giảm thời hạn xử phạt (Shorten)
                          </option>
                          <option value="NARROW">
                            Hẹp phạm vi xử phạt (Narrow)
                          </option>
                          <option value="LIFT">
                            Hủy bỏ án phạt (Lift Sanction)
                          </option>
                        </select>
                      </label>

                      <label>
                        Thời hạn mới (Số ngày - chỉ dùng khi Giảm thời hạn)
                        <input
                          type="number"
                          name="newDurationDays"
                          min={1}
                          placeholder="Số ngày mới..."
                        />
                      </label>

                      <label>
                        Lý do kết luận đơn kháng nghị (Bắt buộc)
                        <input
                          name="reason"
                          required
                          minLength={5}
                          placeholder="Nhập căn cứ xử lý đơn kháng nghị..."
                        />
                      </label>

                      <button
                        className="button button--primary"
                        style={{ marginTop: "0.5rem" }}
                      >
                        Xác nhận quyết định đơn kháng nghị
                      </button>
                    </form>
                  )}
                </article>
              ))
            )}
          </AdminTabPanel>
        </AdminTabs>
      </section>
    </main>
  );
}
