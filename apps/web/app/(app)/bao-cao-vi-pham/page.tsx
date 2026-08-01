import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { readUserSanctionsAndAppeals } from "../../../src/modules/enforcement/infrastructure/enforcement-adapter";
import { submitReportAction, submitAppealAction } from "./actions";

export default async function BaoCaoViPhamPage({
  searchParams,
}: {
  searchParams: Promise<{
    reportSent?: string;
    appealSent?: string;
    error?: string;
  }>;
}) {
  const { reportSent, appealSent, error } = await searchParams;
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");

  const data = await readUserSanctionsAndAppeals(token);
  const sanctions = data.sanctions ?? [];
  const appeals = data.appeals ?? [];

  return (
    <main className="auth-shell report-page-shell">
      <section className="otp-card report-page-card">
        <div className="report-page__header">
          <p className="section-kicker">KỶ LUẬT & BÁO CÁO VI PHẠM</p>
          <h1>Báo cáo vi phạm & Kháng nghị quyết định</h1>
          <p>
            Gửi thông tin để đội ngũ quản trị kiểm tra và hỗ trợ bạn công bằng.
          </p>
        </div>

        {reportSent ? (
          <div
            role="status"
            className="alert alert--success"
            style={{ marginBottom: "1rem" }}
          >
            Đã gửi báo cáo vi phạm thành công. Ban quản trị (Admin) sẽ xem xét
            và giải quyết.
          </div>
        ) : null}
        {appealSent ? (
          <div
            role="status"
            className="alert alert--success"
            style={{ marginBottom: "1rem" }}
          >
            Đã gửi đơn kháng nghị thành công. Admin sẽ kiểm tra đơn của bạn.
          </div>
        ) : null}
        {error ? (
          <div
            role="status"
            className="alert alert--error"
            style={{ marginBottom: "1rem" }}
          >
            Vui lòng điền đầy đủ các thông tin bắt buộc.
          </div>
        ) : null}

        {/* SECTION 1: ACTIVE SANCTIONS & APPEALS */}
        {sanctions.length > 0 ? (
          <section
            className="sanctions-panel"
            style={{
              marginBottom: "2.5rem",
              border: "1px solid #fecaca",
              background: "#fef2f2",
              padding: "1.25rem",
              borderRadius: "8px",
            }}
          >
            <h2 style={{ color: "#991b1b", marginTop: 0 }}>
              ⚠️ Quyết định xử lý / Cảnh cáo hiện có
            </h2>
            {sanctions.map((sanction) => {
              const existingAppeal = appeals.find(
                (a) => a.sanctionId === sanction.sanctionId,
              );
              return (
                <article
                  key={sanction.sanctionId}
                  className="sanction-card"
                  style={{
                    background: "#ffffff",
                    padding: "1rem",
                    borderRadius: "6px",
                    marginBottom: "1rem",
                    border: "1px solid #fca5a5",
                  }}
                >
                  <p>
                    <strong>Loại quyết định:</strong>{" "}
                    <span className="badge">{sanction.sanctionType}</span>
                  </p>
                  <p>
                    <strong>Lý do:</strong> {sanction.reason}
                  </p>
                  {sanction.durationDays ? (
                    <p>
                      <strong>Thời hạn áp dụng:</strong> {sanction.durationDays}{" "}
                      ngày
                    </p>
                  ) : (
                    <p>
                      <strong>Thời hạn:</strong> Vĩnh viễn (Indefinite)
                    </p>
                  )}
                  <p className="text-muted" style={{ fontSize: "0.85rem" }}>
                    Có hiệu lực từ:{" "}
                    {new Date(sanction.effectiveFrom).toLocaleDateString(
                      "vi-VN",
                    )}
                    {sanction.effectiveUntil
                      ? ` đến ${new Date(sanction.effectiveUntil).toLocaleDateString("vi-VN")}`
                      : ""}
                  </p>

                  {/* APPEAL FORM */}
                  {existingAppeal ? (
                    <div
                      style={{
                        marginTop: "1rem",
                        background: "#f8fafc",
                        padding: "0.75rem",
                        borderRadius: "6px",
                      }}
                    >
                      <p>
                        <strong>
                          Đơn kháng nghị của bạn ({existingAppeal.status}):
                        </strong>
                      </p>
                      <p style={{ fontStyle: "italic" }}>
                        "{existingAppeal.appealReason}"
                      </p>
                      {existingAppeal.decision ? (
                        <p
                          role="status"
                          style={{ color: "#166534", marginTop: "0.5rem" }}
                        >
                          Quyết định của Admin (
                          {new Date(
                            existingAppeal.decision.decidedAt,
                          ).toLocaleDateString("vi-VN")}
                          ): <strong>{existingAppeal.decision.decision}</strong>{" "}
                          — {existingAppeal.decision.reason}
                        </p>
                      ) : (
                        <p role="status" style={{ color: "#854d0e" }}>
                          Đang chờ Admin xem xét đơn kháng nghị...
                        </p>
                      )}
                    </div>
                  ) : (
                    <details style={{ marginTop: "1rem" }}>
                      <summary
                        style={{
                          cursor: "pointer",
                          fontWeight: "bold",
                          color: "#1d4ed8",
                        }}
                      >
                        Gửi đơn kháng nghị quyết định này
                      </summary>
                      <form
                        action={submitAppealAction}
                        className="admin-login-form report-form"
                        style={{ marginTop: "0.5rem" }}
                      >
                        <input
                          type="hidden"
                          name="sanctionId"
                          value={sanction.sanctionId}
                        />
                        <label>
                          Lý do kháng nghị (Chi tiết căn cứ hoặc minh chứng)
                          <textarea
                            name="appealReason"
                            required
                            rows={4}
                            minLength={5}
                            maxLength={2000}
                            placeholder="Trình bày lý do bạn cho rằng quyết định xử lý chưa chính xác..."
                          />
                        </label>
                        <label>
                          Link bằng chứng chứng minh (Google Drive / Ảnh minh
                          chứng tùy chọn)
                          <input
                            type="url"
                            name="evidenceUrl"
                            placeholder="https://drive.google.com/file/d/..."
                          />
                        </label>
                        <button
                          className="button button--primary"
                          style={{ marginTop: "0.5rem" }}
                        >
                          Gửi đơn kháng nghị
                        </button>
                      </form>
                    </details>
                  )}
                </article>
              );
            })}
          </section>
        ) : null}

        {/* SECTION 2: SUBMIT NEW REPORT */}
        <section className="report-form-section">
          <h2>Tạo báo cáo vi phạm đối phương</h2>
          <p className="report-form-section__intro">
            Nếu bạn gặp tình trạng đối phương không tham gia buổi họp (No-show),
            thái độ không phù hợp hoặc vi phạm quy định, hãy gửi báo cáo để
            Admin xác minh.
          </p>

          <form
            action={submitReportAction}
            className="admin-login-form report-form"
          >
            <label>
              Đối tượng báo cáo
              <select name="targetType" defaultValue="PROFESSIONAL">
                <option value="PROFESSIONAL">Mentor / Nhà đầu tư</option>
                <option value="GROUP">Nhóm sinh viên / Dự án</option>
                <option value="MEETING">Cuộc gặp cụ thể</option>
              </select>
            </label>

            <label>
              Mã đối tượng / ID cuộc gặp / Mã nhóm (Hoặc tên đối tác)
              <input
                name="targetId"
                required
                placeholder="Nhập mã hoặc thông tin đối tượng bị báo cáo..."
              />
            </label>

            <label>
              Loại vi phạm
              <select name="category" defaultValue="NO_SHOW">
                <option value="NO_SHOW">
                  Vắng mặt không báo trước (No-show)
                </option>
                <option value="UNPROFESSIONAL">
                  Thái độ không phù hợp / Thiếu chuyên nghiệp
                </option>
                <option value="POLICY_VIOLATION">
                  Vi phạm quy định của hệ thống
                </option>
                <option value="OTHER">Lý do khác</option>
              </select>
            </label>

            <label>
              Mô tả chi tiết vi phạm (Bắt buộc)
              <textarea
                name="reasonText"
                required
                rows={4}
                minLength={5}
                maxLength={2000}
                placeholder="Mô tả hoàn cảnh, thời gian và chi tiết vụ việc..."
              />
            </label>

            <label>
              Link tài liệu / Bằng chứng (Google Drive / Ảnh chụp màn hình tùy
              chọn)
              <input
                type="url"
                name="evidenceUrl"
                placeholder="https://drive.google.com/file/d/..."
              />
            </label>

            <button
              className="button button--primary"
              style={{ marginTop: "0.5rem" }}
            >
              Gửi báo cáo vi phạm
            </button>
          </form>
        </section>
      </section>
    </main>
  );
}
