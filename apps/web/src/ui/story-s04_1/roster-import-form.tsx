"use client";

import { useActionState } from "react";
import {
  applyRosterComponentAction,
  previewRosterImport,
} from "../../../app/(app)/quan-tri/nhap-du-lieu/actions";

const initialState = { status: "idle" as const, message: "" };
const initialApplyState = { outcome: "idle" as const, message: "" };

function RosterApplyButton({
  previewId,
  groupCode,
}: {
  previewId: string;
  groupCode: string;
}) {
  const [state, action, pending] = useActionState(
    applyRosterComponentAction,
    initialApplyState,
  );
  return (
    <form action={action} className="inline-form">
      <input type="hidden" name="previewId" value={previewId} />
      <input type="hidden" name="groupCode" value={groupCode} />
      <button className="link-button" type="submit" disabled={pending}>
        {pending ? "Đang áp…" : "Áp nhóm này"}
      </button>
      {state.outcome !== "idle" ? (
        <span
          className={state.outcome === "error" ? "form-error" : "form-hint"}
          role="status"
        >
          {state.message}
        </span>
      ) : null}
    </form>
  );
}

export function RosterImportForm() {
  const [state, action, pending] = useActionState(
    previewRosterImport,
    initialState,
  );
  return (
    <section
      className="admin-card roster-import-card"
      aria-labelledby="roster-import-title"
    >
      <p className="section-kicker">DANH SÁCH NHÓM</p>
      <h1 id="roster-import-title">Preview roster trước khi import</h1>
      <p>
        Tải template chuẩn, chọn rõ chế độ và xem lỗi theo nhóm/dòng trước khi
        dữ liệu được áp dụng.
      </p>
      <div className="template-actions">
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.csv?mode=SNAPSHOT"
        >
          CSV Snapshot
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.xlsx?mode=SNAPSHOT"
        >
          XLSX Snapshot
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.csv?mode=DELTA"
        >
          CSV Delta
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-du-lieu/template.xlsx?mode=DELTA"
        >
          XLSX Delta
        </a>
      </div>
      <form action={action} className="admin-login-form">
        <label>
          Chế độ import
          <select name="mode" defaultValue="SNAPSHOT">
            <option value="SNAPSHOT">
              Snapshot — thay roster trong phạm vi khai báo
            </option>
            <option value="DELTA">
              Delta — chỉ thêm/cập nhật/vô hiệu theo cột thao tác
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
        <p className="form-hint">
          CSV tối đa 2MB; XLSX tối đa 5MB. Không nhận macro, công thức, sheet ẩn
          hoặc liên kết ngoài.
        </p>
        <button
          className="button button--primary"
          type="submit"
          disabled={pending}
        >
          {pending ? "Đang tạo preview…" : "Tạo preview an toàn"}
        </button>
      </form>
      {state.message ? (
        <p
          className={state.status === "error" ? "form-error" : "form-hint"}
          role="status"
        >
          {state.message}
        </p>
      ) : null}
      {state.preview ? (
        <div className="roster-preview">
          <h2>Kết quả preview</h2>
          <p>
            {state.preview.rows} dòng · {state.preview.groups.length} nhóm{" "}
            {state.preview.expiresAt
              ? `· hết hạn ${new Intl.DateTimeFormat("vi-VN", { dateStyle: "short", timeStyle: "short" }).format(new Date(state.preview.expiresAt))}`
              : ""}
          </p>
          <ul>
            {state.preview.groups.map((group) => (
              <li key={group.code}>
                <strong>{group.code}</strong>: {group.members} thành viên,{" "}
                {group.leaderCount} leader{" "}
                {state.preview?.id &&
                !state.preview.issues.some(
                  (issue) => issue.groupCode === group.code,
                ) ? (
                  <RosterApplyButton
                    previewId={state.preview.id}
                    groupCode={group.code}
                  />
                ) : null}
              </li>
            ))}
          </ul>
          {state.preview.issues.length ? (
            <>
              <h3>Lỗi cần sửa</h3>
              <ul className="issue-list">
                {state.preview.issues.map((issue, index) => (
                  <li key={`${issue.groupCode}-${issue.row}-${index}`}>
                    <strong>{issue.groupCode}</strong>
                    {issue.row ? ` · dòng ${issue.row}` : ""} · {issue.field}:{" "}
                    {issue.message}
                  </li>
                ))}
              </ul>
            </>
          ) : (
            <p className="preview-ok">
              Roster hợp lệ. Chưa có dữ liệu nào được thay đổi.
            </p>
          )}
        </div>
      ) : null}
    </section>
  );
}
