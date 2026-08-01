"use client";

import { useActionState } from "react";
import {
  commitProfessionalPreapprovals,
  previewProfessionalImport,
} from "../../../app/(app)/quan-tri/nhap-chuyen-gia/actions";

const initialState = { status: "idle" as const, message: "" };

export function ProfessionalImportForm() {
  const [preview, previewAction, previewPending] = useActionState(
    previewProfessionalImport,
    initialState,
  );
  const [commit, commitAction, commitPending] = useActionState(
    commitProfessionalPreapprovals,
    initialState,
  );
  const blockedRows = new Set((preview.issues ?? []).map((issue) => issue.row));
  const validRows = (preview.rows ?? []).filter(
    (row) => !blockedRows.has(row.row),
  );
  return (
    <section
      className="admin-card roster-import-card"
      aria-labelledby="professional-import-title"
    >
      <p className="section-kicker">PREAPPROVAL CHUYÊN GIA</p>
      <h1 id="professional-import-title">Import Mentor và Nhà đầu tư</h1>
      <p>
        Mỗi dòng là một vai trò. Một email có thể có cả Mentor và Nhà đầu tư,
        nhưng hai vai trò được cấp độc lập.
      </p>
      <p className="template-actions">
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-chuyen-gia/template.csv"
        >
          Tải template CSV
        </a>
        <a
          className="button button--secondary"
          href="/quan-tri/nhap-chuyen-gia/template.xlsx"
        >
          Tải template XLSX
        </a>
      </p>
      <form action={previewAction} className="admin-login-form">
        <label>
          File chuyên gia CSV hoặc XLSX
          <input
            name="professional"
            type="file"
            accept=".csv,.xlsx,text/csv,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            required
          />
        </label>
        <button className="button button--primary" disabled={previewPending}>
          {previewPending ? "Đang tạo preview…" : "Tạo preview an toàn"}
        </button>
      </form>
      {preview.message ? (
        <p
          className={preview.status === "error" ? "form-error" : "form-hint"}
          role="status"
        >
          {preview.message}
        </p>
      ) : null}
      {preview.issues?.length ? (
        <ul className="issue-list">
          {preview.issues.map((issue, index) => (
            <li key={`${issue.row}-${index}`}>
              Dòng {issue.row} ·{" "}
              <strong>{issue.email || "chưa có email"}</strong> · {issue.field}:{" "}
              {issue.message}
            </li>
          ))}
        </ul>
      ) : null}
      {validRows.length ? (
        <form action={commitAction} className="admin-login-form">
          <input type="hidden" name="rows" value={JSON.stringify(validRows)} />
          <input
            type="hidden"
            name="previewId"
            value={preview.previewId ?? ""}
          />
          <p>
            {validRows.length} dòng hợp lệ sẽ tạo preapproval 30 ngày và gửi lời
            mời claim 7 ngày.
          </p>
          <button className="button button--primary" disabled={commitPending}>
            {commitPending
              ? "Đang tạo lời mời…"
              : "Xác nhận preapproval các dòng hợp lệ"}
          </button>
        </form>
      ) : null}
      {commit.message ? (
        <p
          className={commit.status === "error" ? "form-error" : "form-hint"}
          role="status"
        >
          {commit.message}
        </p>
      ) : null}
      {commit.result ? (
        <ul className="meeting-list">
          {commit.result.map((row, index) => (
            <li key={`${row.email}-${row.role}-${index}`}>
              <strong>{row.email}</strong> · {row.role} · {row.outcome}
            </li>
          ))}
        </ul>
      ) : null}
    </section>
  );
}
