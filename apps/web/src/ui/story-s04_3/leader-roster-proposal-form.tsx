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
      className="roster-proposal-card"
      aria-labelledby="leader-roster-title"
    >
      <h2 id="leader-roster-title">Đề xuất cập nhật thành viên</h2>
      <p>
        Roster chỉ thay đổi sau khi Admin duyệt. Đổi nhóm trưởng dùng luồng
        riêng ở bên dưới.
      </p>
      <p className="form-hint">
        Tải đúng mẫu trước khi nhập. Chế độ Snapshot thay toàn bộ roster của
        nhóm; Delta chỉ áp dụng các thao tác được ghi rõ trong cột thao tác.
      </p>
      <div className="button-row" aria-label="Tải mẫu roster">
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.csv?mode=SNAPSHOT"
        >
          Tải mẫu CSV Snapshot
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.xlsx?mode=SNAPSHOT"
        >
          Tải mẫu Excel Snapshot
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.csv?mode=DELTA"
        >
          Tải mẫu CSV Delta
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.xlsx?mode=DELTA"
        >
          Tải mẫu Excel Delta
        </a>
      </div>
      {!previewState.proposalId ? (
        <form action={previewAction} className="admin-login-form">
          <label>
            Chế độ thay đổi
            <select name="mode" defaultValue="SNAPSHOT">
              <option value="SNAPSHOT">Snapshot — thay roster của nhóm</option>
              <option value="DELTA">
                Delta — thêm, cập nhật hoặc vô hiệu theo cột thao tác
              </option>
            </select>
          </label>
          <label>
            File roster CSV hoặc XLSX
            <input
              name="roster"
              type="file"
              accept=".csv,.xlsx,text/csv,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
              required
            />
          </label>
          <button className="button button--secondary" disabled={previewing}>
            {previewing ? "Đang tạo preview…" : "Xem preview"}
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
            {submitting ? "Đang gửi…" : "Gửi Admin duyệt"}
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
