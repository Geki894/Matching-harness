import { createHash } from "node:crypto";
import { readSafeTabularFile } from "../../../groups/application/s04_1/roster-parser";

export const PROFESSIONAL_IMPORT_COLUMNS = [
  "email",
  "role",
  "display_name",
  "organization",
  "title",
  "bio",
  "interests",
  "evidence_url",
] as const;

export type ProfessionalImportRow = Record<
  (typeof PROFESSIONAL_IMPORT_COLUMNS)[number],
  string
> & { row: number; componentKey: string };

export type ProfessionalImportIssue = {
  row: number;
  email: string;
  componentKey: string;
  field: string;
  message: string;
};

export type ProfessionalImportPreview = {
  sourceHash: string;
  rows: ProfessionalImportRow[];
  issues: ProfessionalImportIssue[];
};

const normalize = (value: string) => value.replace(/^\uFEFF/, "").trim();
const emailPattern = /^\S+@\S+\.\S+$/;

export function createProfessionalImportPreview(input: {
  fileName: string;
  bytes: Buffer;
}): ProfessionalImportPreview {
  const table = readSafeTabularFile(input);
  const headers = table[0].map((cell) => normalize(cell).toLowerCase());
  if (
    headers.length !== PROFESSIONAL_IMPORT_COLUMNS.length ||
    PROFESSIONAL_IMPORT_COLUMNS.some(
      (column, index) => headers[index] !== column,
    )
  ) {
    throw new Error(
      "PROFESSIONAL_FILE_INVALID: Header phải đúng theo template chuyên gia phiên bản 1.",
    );
  }

  const rows: ProfessionalImportRow[] = [];
  const issues: ProfessionalImportIssue[] = [];
  const uniqueRoles = new Set<string>();
  table.slice(1).forEach((record, index) => {
    const rowNumber = index + 2;
    const row = { row: rowNumber, componentKey: "" } as ProfessionalImportRow;
    PROFESSIONAL_IMPORT_COLUMNS.forEach((column, columnIndex) => {
      const value = normalize(record[columnIndex] ?? "");
      if (value.length > 10_000 || /^[=+@]/.test(value)) {
        issues.push({
          row: rowNumber,
          email: normalize(record[0] ?? "").toLowerCase(),
          componentKey: `${normalize(record[0] ?? "").toLowerCase()}:${normalize(record[1] ?? "").toUpperCase()}`,
          field: column,
          message: "Ô có nội dung không an toàn hoặc vượt giới hạn.",
        });
      }
      row[column] = value;
    });
    row.email = row.email.toLowerCase();
    row.role = row.role.toUpperCase();
    row.componentKey = `${row.email}:${row.role}`;
    if (!emailPattern.test(row.email))
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "email",
        message: "Email không hợp lệ.",
      });
    if (!["MENTOR", "NHA_DAU_TU"].includes(row.role))
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "role",
        message: "Role chỉ là MENTOR hoặc NHA_DAU_TU.",
      });
    if (row.display_name.length < 2)
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "display_name",
        message: "Thiếu họ tên.",
      });
    if (row.bio.length < 20)
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "bio",
        message: "Giới thiệu cần ít nhất 20 ký tự.",
      });
    if (row.interests.length < 2)
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "interests",
        message: "Thiếu lĩnh vực/chủ đề quan tâm.",
      });
    if (!/^https?:\/\//i.test(row.evidence_url))
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "evidence_url",
        message: "Minh chứng phải là URL http/https.",
      });
    const identity = `${row.email}:${row.role}`;
    if (uniqueRoles.has(identity))
      issues.push({
        row: rowNumber,
        email: row.email,
        componentKey: row.componentKey,
        field: "role",
        message: "Trùng email và role trong cùng file.",
      });
    uniqueRoles.add(identity);
    rows.push(row);
  });
  return {
    sourceHash: createHash("sha256").update(input.bytes).digest("hex"),
    rows,
    issues,
  };
}

export const professionalImportTemplate = () =>
  `${PROFESSIONAL_IMPORT_COLUMNS.join(",")}\nmentor@example.edu.vn,MENTOR,Nguyen Van Mentor,FPT University,Giảng viên,"Chuyên gia công nghệ với kinh nghiệm cố vấn startup.",Công nghệ; sản phẩm,https://example.com/minh-chung\ninvestor@example.edu.vn,NHA_DAU_TU,Tran Thi Investor,Demo Ventures,Đối tác,"Nhà đầu tư quan tâm startup công nghệ giai đoạn sớm.",SaaS; fintech,https://example.com/minh-chung\n`;
