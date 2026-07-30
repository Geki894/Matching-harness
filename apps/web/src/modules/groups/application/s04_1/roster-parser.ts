import { createHash } from "node:crypto";
import { inflateRawSync } from "node:zlib";

export const ROSTER_COLUMNS = [
  "group_code",
  "member_student_id",
  "member_full_name",
  "member_role",
  "member_email",
] as const;
export type RosterMode = "SNAPSHOT" | "DELTA";
export type ParsedRosterRow = Record<
  (typeof ROSTER_COLUMNS)[number],
  string
> & {
  row: number;
  operation?: "ADD" | "UPDATE" | "DEACTIVATE";
};
export type PreviewIssue = {
  groupCode: string;
  row: number;
  field: string;
  message: string;
};
export type RosterPreview = {
  sourceHash: string;
  rows: ParsedRosterRow[];
  issues: PreviewIssue[];
  groups: Array<{ code: string; members: number; leaderCount: number }>;
};

const parserVersion = "roster-v1";
const schemaVersion = "roster-template-v1";
const maxRows = 2000;
const maxColumns = 50;
const maxCells = 100000;
const maxCellChars = 10000;

function fail(message: string): never {
  throw new Error(`ROSTER_FILE_INVALID: ${message}`);
}
function text(value: string) {
  return value.replace(/^\uFEFF/, "").trim();
}
function xmlDecode(value: string) {
  return value
    .replace(/&quot;/g, '"')
    .replace(/&apos;/g, "'")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&amp;/g, "&");
}

export function parseCsvTable(source: string) {
  const records: string[][] = [[]];
  let value = "";
  let quoted = false;
  for (let i = 0; i < source.length; i += 1) {
    const char = source[i];
    const next = source[i + 1];
    if (quoted && char === '"' && next === '"') {
      value += '"';
      i += 1;
      continue;
    }
    if (char === '"') {
      quoted = !quoted;
      continue;
    }
    if (!quoted && char === ",") {
      records.at(-1)!.push(value);
      value = "";
      continue;
    }
    if (!quoted && (char === "\n" || char === "\r")) {
      if (char === "\r" && next === "\n") i += 1;
      records.at(-1)!.push(value);
      records.push([]);
      value = "";
      continue;
    }
    value += char;
  }
  if (quoted) fail("CSV có dấu nháy kép chưa đóng.");
  records.at(-1)!.push(value);
  return records.filter((record) => record.some((cell) => cell.trim()));
}

type ZipEntry = { name: string; content: Buffer };
function readZip(input: Buffer): Map<string, Buffer> {
  const eocd = input.lastIndexOf(Buffer.from([0x50, 0x4b, 0x05, 0x06]));
  if (eocd < 0) fail("Tệp XLSX không phải gói ZIP hợp lệ.");
  const count = input.readUInt16LE(eocd + 10);
  const offset = input.readUInt32LE(eocd + 16);
  const entries: ZipEntry[] = [];
  let cursor = offset;
  let expanded = 0;
  for (let i = 0; i < count; i += 1) {
    if (input.readUInt32LE(cursor) !== 0x02014b50)
      fail("Mục lục XLSX không hợp lệ.");
    const method = input.readUInt16LE(cursor + 10),
      compressed = input.readUInt32LE(cursor + 20),
      size = input.readUInt32LE(cursor + 24);
    const nameLength = input.readUInt16LE(cursor + 28),
      extraLength = input.readUInt16LE(cursor + 30),
      commentLength = input.readUInt16LE(cursor + 32),
      localOffset = input.readUInt32LE(cursor + 42);
    const name = input
      .subarray(cursor + 46, cursor + 46 + nameLength)
      .toString("utf8");
    cursor += 46 + nameLength + extraLength + commentLength;
    if (
      !name ||
      name.includes("..") ||
      name.startsWith("/") ||
      size > 25 * 1024 * 1024
    )
      fail("XLSX chứa đường dẫn hoặc kích thước không hợp lệ.");
    if (/vbaProject|embeddings|oleObject|externalLinks|customXml/i.test(name))
      fail("XLSX chứa macro, đối tượng nhúng hoặc liên kết ngoài.");
    if (input.readUInt32LE(localOffset) !== 0x04034b50)
      fail("XLSX có mục dữ liệu hỏng.");
    const localName = input.readUInt16LE(localOffset + 26),
      localExtra = input.readUInt16LE(localOffset + 28);
    const raw = input.subarray(
      localOffset + 30 + localName + localExtra,
      localOffset + 30 + localName + localExtra + compressed,
    );
    const content =
      method === 0
        ? raw
        : method === 8
          ? inflateRawSync(raw)
          : fail("XLSX dùng kiểu nén không hỗ trợ.");
    if (content.length !== size)
      fail("XLSX có kích thước giải nén không khớp.");
    expanded += content.length;
    if (expanded > 25 * 1024 * 1024) fail("XLSX vượt quá 25MB sau giải nén.");
    entries.push({ name, content });
  }
  return new Map(entries.map((entry) => [entry.name, entry.content]));
}

export function parseXlsxTable(input: Buffer): string[][] {
  const zip = readZip(input);
  const workbook = zip.get("xl/workbook.xml")?.toString("utf8");
  if (!workbook) fail("XLSX thiếu workbook.");
  if (
    /<(?:f|ddeLink|oleObject)\b/i.test(workbook) ||
    /TargetMode=["']External/i.test([...zip.values()].map(String).join(""))
  )
    fail("XLSX chứa công thức hoặc liên kết ngoài.");
  const sheets = [...workbook.matchAll(/<sheet\b([^>]*)\/>/g)];
  if (
    sheets.length !== 1 ||
    /state=["'](?:hidden|veryHidden)/i.test(sheets[0]?.[1] ?? "")
  )
    fail("Chỉ chấp nhận một worksheet hiển thị.");
  const shared = zip.get("xl/sharedStrings.xml")?.toString("utf8") ?? "";
  const strings = [...shared.matchAll(/<si[^>]*>([\s\S]*?)<\/si>/g)].map(
    (match) =>
      xmlDecode(
        [...match[1].matchAll(/<t[^>]*>([\s\S]*?)<\/t>/g)]
          .map((piece) => piece[1])
          .join(""),
      ),
  );
  const sheet = [...zip.entries()]
    .find(([name]) => /^xl\/worksheets\/sheet\d+\.xml$/.test(name))?.[1]
    ?.toString("utf8");
  if (!sheet || /<(?:f|ddeLink|oleObject)\b/i.test(sheet))
    fail("Worksheet không hợp lệ hoặc chứa công thức.");
  const rows: string[][] = [];
  for (const row of sheet.matchAll(/<row\b[^>]*>([\s\S]*?)<\/row>/g)) {
    const cells: string[] = [];
    for (const cell of row[1].matchAll(/<c\b([^>]*)>([\s\S]*?)<\/c>/g)) {
      const attrs = cell[1],
        body = cell[2];
      const ref = /r=["']([A-Z]+)\d+["']/.exec(attrs)?.[1];
      const index = ref
        ? ref
            .split("")
            .reduce(
              (result, letter) => result * 26 + letter.charCodeAt(0) - 64,
              0,
            ) - 1
        : cells.length;
      while (cells.length <= index) cells.push("");
      const raw =
        /<v>([\s\S]*?)<\/v>/.exec(body)?.[1] ??
        /<t[^>]*>([\s\S]*?)<\/t>/.exec(body)?.[1] ??
        "";
      cells[index] = xmlDecode(
        /t=["']s["']/.test(attrs) ? (strings[Number(raw)] ?? "") : raw,
      );
    }
    if (cells.some((cell) => cell.trim())) rows.push(cells);
  }
  return rows;
}

export function readSafeTabularFile(input: {
  fileName: string;
  bytes: Buffer;
  csvLimitMb?: number;
  xlsxLimitMb?: number;
}) {
  const isCsv = /\.csv$/i.test(input.fileName);
  const isXlsx = /\.xlsx$/i.test(input.fileName);
  if (!isCsv && !isXlsx) fail("Chỉ nhận CSV hoặc XLSX.");
  const limitMb = isCsv ? (input.csvLimitMb ?? 2) : (input.xlsxLimitMb ?? 5);
  if (input.bytes.length > limitMb * 1024 * 1024)
    fail("Tệp vượt giới hạn dung lượng.");
  const table = isCsv
    ? parseCsvTable(input.bytes.toString("utf8"))
    : parseXlsxTable(input.bytes);
  if (
    table.length < 2 ||
    table.length - 1 > maxRows ||
    table[0].length > maxColumns ||
    table.length * table[0].length > maxCells
  )
    fail("Tệp vượt giới hạn hàng, cột hoặc ô.");
  return table;
}

export function createRosterPreview(input: {
  fileName: string;
  bytes: Buffer;
  mode: RosterMode;
}): RosterPreview {
  const table = readSafeTabularFile(input);
  const headers = table[0].map((cell) => text(cell).toLowerCase());
  const expectedHeaders =
    input.mode === "DELTA"
      ? ["operation", ...ROSTER_COLUMNS]
      : [...ROSTER_COLUMNS];
  if (
    expectedHeaders.some((column, index) => headers[index] !== column) ||
    headers.length !== expectedHeaders.length
  )
    fail("Header phải theo đúng template roster-template-v1.");
  const rows: ParsedRosterRow[] = [];
  const issues: PreviewIssue[] = [];
  const leaderCount = new Map<string, number>();
  table.slice(1).forEach((record, index) => {
    const row = index + 2;
    const item = { row } as ParsedRosterRow;
    const offset = input.mode === "DELTA" ? 1 : 0;
    if (input.mode === "DELTA") {
      const operation = text(record[0] ?? "").toUpperCase();
      if (!["ADD", "UPDATE", "DEACTIVATE"].includes(operation))
        issues.push({
          groupCode: "Chưa xác định",
          row,
          field: "operation",
          message: "Delta phải ghi rõ ADD, UPDATE hoặc DEACTIVATE.",
        });
      else item.operation = operation as ParsedRosterRow["operation"];
    }
    ROSTER_COLUMNS.forEach((column, columnIndex) => {
      const value = text(record[columnIndex + offset] ?? "");
      if (value.length > maxCellChars) fail("Ô vượt 10.000 ký tự.");
      if (/^[=+@]/.test(value)) fail("Không nhận ô có thể thực thi công thức.");
      item[column] = value;
    });
    const code = item.group_code.toUpperCase();
    item.group_code = code;
    if (!/^[A-Z0-9_-]{3,32}$/.test(code))
      issues.push({
        groupCode: code || "Chưa xác định",
        row,
        field: "group_code",
        message:
          "Mã nhóm phải gồm 3–32 ký tự in hoa, số, gạch dưới hoặc gạch ngang.",
      });
    if (!item.member_full_name)
      issues.push({
        groupCode: code || "Chưa xác định",
        row,
        field: "member_full_name",
        message: "Thiếu họ tên thành viên.",
      });
    if (!item.member_student_id)
      issues.push({
        groupCode: code || "Chưa xác định",
        row,
        field: "member_student_id",
        message: "Thiếu mã sinh viên/thành viên.",
      });
    if (!/^\S+@\S+\.\S+$/.test(item.member_email))
      issues.push({
        groupCode: code || "Chưa xác định",
        row,
        field: "member_email",
        message: "Email không hợp lệ.",
      });
    if (!["LEADER", "MEMBER"].includes(item.member_role.toUpperCase()))
      issues.push({
        groupCode: code || "Chưa xác định",
        row,
        field: "member_role",
        message: "Vai trò chỉ là LEADER hoặc MEMBER.",
      });
    item.member_role = item.member_role.toUpperCase();
    if (item.member_role === "LEADER")
      leaderCount.set(code, (leaderCount.get(code) ?? 0) + 1);
    rows.push(item);
  });
  const groups = [...new Set(rows.map((row) => row.group_code))].map(
    (code) => ({
      code,
      members: rows.filter((row) => row.group_code === code).length,
      leaderCount: leaderCount.get(code) ?? 0,
    }),
  );
  for (const group of groups) {
    if (group.members < 2)
      issues.push({
        groupCode: group.code,
        row: 0,
        field: "group",
        message: "Nhóm phải có ít nhất 2 thành viên active.",
      });
    if (group.leaderCount !== 1)
      issues.push({
        groupCode: group.code,
        row: 0,
        field: "member_role",
        message: "Mỗi nhóm phải có đúng 1 LEADER.",
      });
  }
  return {
    sourceHash: createHash("sha256").update(input.bytes).digest("hex"),
    rows,
    issues,
    groups,
  };
}

export const rosterTemplate = (mode: RosterMode = "SNAPSHOT") =>
  `${mode === "DELTA" ? "operation," : ""}${ROSTER_COLUMNS.join(",")}\n${mode === "DELTA" ? "ADD," : ""}MB-2026-01,SE184234,Nguyen Minh Tam,LEADER,tam@example.edu.vn\n${mode === "DELTA" ? "ADD," : ""}MB-2026-01,SE184235,Tran Minh Anh,MEMBER,anh@example.edu.vn\n`;
export const rosterParserInfo = { parserVersion, schemaVersion };
