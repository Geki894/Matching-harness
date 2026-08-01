"use client";

import { useActionState } from "react";
import {
  previewLeaderRosterProposal,
  submitLeaderRosterProposalAction,
} from "../../../app/(app)/nhom/actions";

const initialState = { status: "idle" as const, message: "" };

export function LeaderRosterProposalForm() {
  const [previewState, previewAction, previewing] = useActionState(
    previewLeaderRosterProposal,
    initialState,
  );
  const [submitState, submitAction, submitting] = useActionState(
    submitLeaderRosterProposalAction,
    initialState,
  );
  return (
    <section
      className="roster-proposal-card group-action-card"
      aria-labelledby="leader-roster-title"
    >
      <div className="group-action-card__heading">
        <div>
          <p className="section-kicker">CẬP NHẬT THÀNH VIÊN</p>
          <h2 id="leader-roster-title">Gửi danh sách thành viên mới</h2>
        </div>
        <span className="group-action-card__step">Admin sẽ kiểm tra</span>
      </div>
      <p>
        Danh sách hiện tại chỉ thay đổi sau khi quản trị viên xem và duyệt đề
        xuất của bạn.
      </p>
      <p className="form-hint">
        Bạn có thể tải mẫu, điền thông tin thành viên rồi tải lại file. Chọn
        “Thay toàn bộ” nếu muốn thay danh sách hiện tại; chọn “Cập nhật từng
        dòng” nếu chỉ thêm hoặc sửa một số người.
      </p>
      <div
        className="button-row roster-template-actions"
        aria-label="Tải mẫu danh sách"
      >
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.csv?mode=SNAPSHOT"
        >
          Tải mẫu CSV · Thay toàn bộ
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.xlsx?mode=SNAPSHOT"
        >
          Tải mẫu Excel · Thay toàn bộ
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.csv?mode=DELTA"
        >
          Tải mẫu CSV · Cập nhật từng dòng
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.xlsx?mode=DELTA"
        >
          Tải mẫu Excel · Cập nhật từng dòng
        </a>
      </div>
      {!previewState.proposalId ? (
        <form action={previewAction} className="admin-login-form">
          <label>
            Cách cập nhật danh sách
            <select name="mode" defaultValue="SNAPSHOT">
              <option value="SNAPSHOT">Thay toàn bộ danh sách</option>
              <option value="DELTA">
                Cập nhật từng dòng theo cột thao tác
              </option>
            </select>
          </label>
          <label>
            File danh sách CSV hoặc Excel
            <input
              name="roster"
              type="file"
              accept=".csv,.xlsx,text/csv,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
              required
            />
          </label>
          <button className="button button--secondary" disabled={previewing}>
            {previewing ? "Đang kiểm tra…" : "Kiểm tra danh sách"}
          </button>
        </form>
      ) : (
        <form action={submitAction} className="inline-form">
          <input
            type="hidden"
            name="proposalId"
            value={previewState.proposalId}
          />
          <button className="button button--primary" disabled={submitting}>
            {submitting ? "Đang gửi…" : "Gửi quản trị viên duyệt"}
          </button>
        </form>
      )}
      {previewState.groups?.length ? (
        <p className="form-hint">
          {previewState.groups
            .map(
              (group) =>
                `${group.code}: ${group.members} thành viên, ${group.leaderCount} Leader`,
            )
            .join(" · ")}
        </p>
      ) : null}
      {previewState.message || submitState.message ? (
        <p
          role="status"
          className={
            previewState.status === "error" || submitState.status === "error"
              ? "form-error"
              : "form-hint"
          }
        >
          {submitState.message || previewState.message}
        </p>
      ) : null}
    </section>
  );
}
