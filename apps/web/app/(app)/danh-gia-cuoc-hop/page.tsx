import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import Link from "next/link";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { readMeetingFeedbackAndNotes } from "../../../src/modules/feedback/infrastructure/feedback-adapter";
import {
  submitFeedbackAction,
  amendFeedbackAction,
  saveNoteAction,
} from "./actions";

export default async function DanhGiaCuocHopPage({
  searchParams,
}: {
  searchParams: Promise<{
    meetingId?: string;
    submitted?: string;
    amended?: string;
    savedNote?: string;
  }>;
}) {
  const { meetingId, submitted, amended, savedNote } = await searchParams;
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");

  if (!meetingId) {
    return (
      <main className="auth-shell">
        <section className="otp-card">
          <h1>Đánh giá & Ghi chú cuộc gặp</h1>
          <p>
            Không tìm thấy mã cuộc gặp. Vui lòng quay lại danh sách cuộc gặp.
          </p>
          <Link href="/cuoc-hop" className="button button--primary">
            Quay lại Danh sách Cuộc gặp
          </Link>
        </section>
      </main>
    );
  }

  const data = await readMeetingFeedbackAndNotes(token, meetingId);

  if (data.outcome === "FORBIDDEN") {
    return (
      <main className="auth-shell">
        <section className="otp-card">
          <h1>Không có quyền truy cập</h1>
          <p>Bạn không có quyền xem hoặc đánh giá cuộc gặp này.</p>
          <Link href="/cuoc-hop" className="button button--primary">
            Quay lại Danh sách Cuộc gặp
          </Link>
        </section>
      </main>
    );
  }

  const mySub = data.mySubmission;
  const counterpartySub = data.counterpartySubmission;
  const notes = data.notes ?? [];

  return (
    <main className="auth-shell">
      <section className="otp-card" style={{ maxWidth: "800px" }}>
        <div style={{ marginBottom: "1rem" }}>
          <Link href="/cuoc-hop" className="link-button">
            &larr; Quay lại Danh sách cuộc gặp
          </Link>
        </div>

        <p className="section-kicker">KẾT QUẢ & ĐÁNH GIÁ CUỘC GẶP</p>
        <h1>Đánh giá & Ghi chú cuộc gặp</h1>

        {submitted ? (
          <div
            role="status"
            className="alert alert--success"
            style={{ marginBottom: "1rem" }}
          >
            Đã lưu kết quả đánh giá cuộc gặp thành công.
          </div>
        ) : null}
        {amended ? (
          <div
            role="status"
            className="alert alert--success"
            style={{ marginBottom: "1rem" }}
          >
            Đã cập nhật chỉnh sửa đánh giá thành công.
          </div>
        ) : null}
        {savedNote ? (
          <div
            role="status"
            className="alert alert--success"
            style={{ marginBottom: "1rem" }}
          >
            Đã lưu ghi chú cuộc gặp thành công.
          </div>
        ) : null}

        <div className="matching-summary" style={{ marginBottom: "1.5rem" }}>
          <h3>Trạng thái cuộc gặp: {data.meetingStatus}</h3>
          <p>
            Vai trò của bạn:{" "}
            <strong>
              {data.callerRole === "GROUP_LEADER"
                ? "Trưởng nhóm"
                : "Mentor / Nhà đầu tư"}
            </strong>
          </p>

          {counterpartySub ? (
            <p role="status">
              Đối phương đã gửi báo cáo kết quả:{" "}
              <strong>
                {counterpartySub.reportedOutcome === "COMPLETED"
                  ? "Đã diễn ra thành công"
                  : "Báo vắng mặt (No-show)"}
              </strong>
            </p>
          ) : (
            <p role="status">Đối phương chưa gửi báo cáo kết quả.</p>
          )}
        </div>

        {/* SECTION 1: FEEDBACK SUBMISSION */}
        <section style={{ marginBottom: "2rem" }}>
          <h2>1. Báo cáo kết quả cuộc gặp</h2>
          {mySub ? (
            <div className="matching-summary">
              <p>
                Bạn đã báo cáo:{" "}
                <strong>
                  {mySub.reportedOutcome === "COMPLETED"
                    ? "Cuộc gặp thành công (Completed)"
                    : "Không diễn ra / Vắng mặt (No-show)"}
                </strong>
              </p>
              {mySub.rating ? (
                <p>
                  Đánh giá: <strong>{mySub.rating}/5 sao</strong>
                </p>
              ) : null}
              {mySub.privateComment ? (
                <p>
                  Ghi chú riêng: <em>{mySub.privateComment}</em>
                </p>
              ) : null}
              <p className="text-muted" style={{ fontSize: "0.85rem" }}>
                Phiên bản: v{mySub.version} · Gửi lúc:{" "}
                {new Date(mySub.submittedAt).toLocaleString("vi-VN")}
              </p>

              <details style={{ marginTop: "1rem" }}>
                <summary style={{ cursor: "pointer", fontWeight: "bold" }}>
                  Chỉnh sửa báo cáo (trong vòng 24h)
                </summary>
                <form
                  action={amendFeedbackAction}
                  className="admin-login-form"
                  style={{ marginTop: "0.5rem" }}
                >
                  <input type="hidden" name="meetingId" value={meetingId} />
                  <input
                    type="hidden"
                    name="expectedVersion"
                    value={mySub.version}
                  />

                  <label>
                    Kết quả thực tế
                    <select
                      name="reportedOutcome"
                      defaultValue={mySub.reportedOutcome}
                    >
                      <option value="COMPLETED">
                        Cuộc gặp diễn ra thành công
                      </option>
                      <option value="NO_SHOW">
                        Đối phương vắng mặt (No-show)
                      </option>
                    </select>
                  </label>

                  <label>
                    Đánh giá chất lượng (1 - 5 sao)
                    <select name="rating" defaultValue={mySub.rating ?? 5}>
                      <option value="5">5 sao - Rất hài lòng</option>
                      <option value="4">4 sao - Hài lòng</option>
                      <option value="3">3 sao - Bình thường</option>
                      <option value="2">2 sao - Chưa tốt</option>
                      <option value="1">1 sao - Rất kém</option>
                    </select>
                  </label>

                  <label>
                    Ghi chú riêng (Chỉ Admin xem)
                    <textarea
                      name="privateComment"
                      defaultValue={mySub.privateComment ?? ""}
                      rows={3}
                      maxLength={2000}
                      placeholder="Nhập ý kiến riêng hoặc phản hồi..."
                    />
                  </label>

                  <button
                    className="button button--primary"
                    style={{ marginTop: "0.5rem" }}
                  >
                    Cập nhật báo cáo
                  </button>
                </form>
              </details>
            </div>
          ) : (
            <form action={submitFeedbackAction} className="admin-login-form">
              <input type="hidden" name="meetingId" value={meetingId} />

              <label>
                Kết quả thực tế
                <select name="reportedOutcome" defaultValue="COMPLETED">
                  <option value="COMPLETED">Cuộc gặp diễn ra thành công</option>
                  <option value="NO_SHOW">Đối phương vắng mặt (No-show)</option>
                </select>
              </label>

              <label>
                Đánh giá chất lượng (1 - 5 sao)
                <select name="rating" defaultValue="5">
                  <option value="5">5 sao - Rất hài lòng</option>
                  <option value="4">4 sao - Hài lòng</option>
                  <option value="3">3 sao - Bình thường</option>
                  <option value="2">2 sao - Chưa tốt</option>
                  <option value="1">1 sao - Rất kém</option>
                </select>
              </label>

              <label>
                Ghi chú riêng / Ý kiến đóng góp (Bảo mật, chỉ Admin xem)
                <textarea
                  name="privateComment"
                  rows={3}
                  maxLength={2000}
                  placeholder="Nhập ý kiến đóng góp hoặc phản hồi nếu có..."
                />
              </label>

              <button
                className="button button--primary"
                style={{ marginTop: "0.5rem" }}
              >
                Gửi báo cáo đánh giá
              </button>
            </form>
          )}
        </section>

        {/* SECTION 2: MEETING NOTES */}
        <section>
          <h2>2. Ghi chú cuộc gặp (Notes)</h2>

          {!notes.length ? (
            <p>Chưa có ghi chú nào cho cuộc gặp này.</p>
          ) : (
            notes.map((note) => (
              <article
                key={note.id}
                className="matching-summary"
                style={{ marginBottom: "1rem" }}
              >
                <p>
                  <strong>
                    {note.authorRole === "GROUP_LEADER"
                      ? "Trưởng nhóm"
                      : "Mentor/Nhà đầu tư"}
                  </strong>
                  {" · "}
                  <span className="badge">
                    {note.visibility === "SHARED_COUNTERPARTY"
                      ? "Chia sẻ với đối phương"
                      : "Riêng tư (Private)"}
                  </span>
                </p>
                <div
                  style={{
                    whiteSpace: "pre-wrap",
                    background: "#f8fafc",
                    padding: "0.75rem",
                    borderRadius: "6px",
                    margin: "0.5rem 0",
                  }}
                >
                  {note.content}
                </div>
                <p className="text-muted" style={{ fontSize: "0.8rem" }}>
                  Cập nhật: {new Date(note.updatedAt).toLocaleString("vi-VN")}{" "}
                  (v{note.version})
                </p>
              </article>
            ))
          )}

          <details style={{ marginTop: "1rem" }} open={!notes.length}>
            <summary style={{ cursor: "pointer", fontWeight: "bold" }}>
              + Thêm ghi chú mới
            </summary>
            <form
              action={saveNoteAction}
              className="admin-login-form"
              style={{ marginTop: "0.5rem" }}
            >
              <input type="hidden" name="meetingId" value={meetingId} />

              <label>
                Quyền xem ghi chú
                <select name="visibility" defaultValue="SHARED_COUNTERPARTY">
                  <option value="SHARED_COUNTERPARTY">
                    Chia sẻ cho cả hai bên cùng xem
                  </option>
                  <option value="PRIVATE_ADMIN">
                    Chỉ mình tôi và Admin xem
                  </option>
                </select>
              </label>

              <label>
                Nội dung ghi chú
                <textarea
                  name="content"
                  required
                  rows={4}
                  maxLength={4000}
                  placeholder="Nội dung thảo luận, tiếp thu hoặc dặn dò sau cuộc gặp..."
                />
              </label>

              <button
                className="button button--primary"
                style={{ marginTop: "0.5rem" }}
              >
                Lưu ghi chú
              </button>
            </form>
          </details>
        </section>
      </section>
    </main>
  );
}
