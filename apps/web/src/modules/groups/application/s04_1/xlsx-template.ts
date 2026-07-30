import { deflateRawSync } from "node:zlib";
import { ROSTER_COLUMNS, type RosterMode } from "./roster-parser";

function crc32(bytes: Buffer) {
  let value = 0xffffffff;
  for (const byte of bytes) {
    value ^= byte;
    for (let bit = 0; bit < 8; bit += 1)
      value = (value >>> 1) ^ (0xedb88320 & -(value & 1));
  }
  return (value ^ 0xffffffff) >>> 0;
}
function entry(name: string, content: string) {
  const raw = Buffer.from(content, "utf8"),
    data = deflateRawSync(raw),
    nameBytes = Buffer.from(name, "utf8"),
    header = Buffer.alloc(30);
  header.writeUInt32LE(0x04034b50, 0);
  header.writeUInt16LE(20, 4);
  header.writeUInt16LE(0, 6);
  header.writeUInt16LE(8, 8);
  header.writeUInt32LE(crc32(raw), 14);
  header.writeUInt32LE(data.length, 18);
  header.writeUInt32LE(raw.length, 22);
  header.writeUInt16LE(nameBytes.length, 26);
  header.writeUInt16LE(0, 28);
  return {
    nameBytes,
    raw,
    data,
    local: Buffer.concat([header, nameBytes, data]),
  };
}
function cell(ref: string, value: string) {
  return `<c r="${ref}" t="inlineStr"><is><t>${value}</t></is></c>`;
}

export function tabularXlsxTemplate(sheetName: string, rows: string[][]) {
  const escapedSheetName = sheetName.replace(/[<>&"']/g, "");
  const sheet = rows
    .map(
      (row, rowIndex) =>
        `<row r="${rowIndex + 1}">${row.map((value, index) => cell(`${String.fromCharCode(65 + index)}${rowIndex + 1}`, value)).join("")}</row>`,
    )
    .join("");
  const files = [
    entry(
      "[Content_Types].xml",
      `<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>`,
    ),
    entry(
      "_rels/.rels",
      `<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>`,
    ),
    entry(
      "xl/workbook.xml",
      `<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="${escapedSheetName}" sheetId="1" r:id="rId1"/></sheets></workbook>`,
    ),
    entry(
      "xl/_rels/workbook.xml.rels",
      `<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>`,
    ),
    entry(
      "xl/worksheets/sheet1.xml",
      `<?xml version="1.0" encoding="UTF-8"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>${sheet}</sheetData></worksheet>`,
    ),
  ];
  let offset = 0;
  const central: Buffer[] = [];
  for (const file of files) {
    const header = Buffer.alloc(46);
    header.writeUInt32LE(0x02014b50, 0);
    header.writeUInt16LE(20, 4);
    header.writeUInt16LE(20, 6);
    header.writeUInt16LE(0, 8);
    header.writeUInt16LE(8, 10);
    header.writeUInt32LE(crc32(file.raw), 16);
    header.writeUInt32LE(file.data.length, 20);
    header.writeUInt32LE(file.raw.length, 24);
    header.writeUInt16LE(file.nameBytes.length, 28);
    header.writeUInt32LE(offset, 42);
    central.push(Buffer.concat([header, file.nameBytes]));
    offset += file.local.length;
  }
  const centralData = Buffer.concat(central),
    end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50, 0);
  end.writeUInt16LE(files.length, 8);
  end.writeUInt16LE(files.length, 10);
  end.writeUInt32LE(centralData.length, 12);
  end.writeUInt32LE(offset, 16);
  return Buffer.concat([...files.map((file) => file.local), centralData, end]);
}

export function rosterXlsxTemplate(mode: RosterMode = "SNAPSHOT") {
  const prefix = mode === "DELTA" ? ["operation"] : [];
  const op = mode === "DELTA" ? ["ADD"] : [];
  return tabularXlsxTemplate("Roster", [
    [...prefix, ...ROSTER_COLUMNS],
    [
      ...op,
      "MB-2026-01",
      "SE184234",
      "Nguyen Minh Tam",
      "LEADER",
      "tam@example.edu.vn",
    ],
    [
      ...op,
      "MB-2026-01",
      "SE184235",
      "Tran Minh Anh",
      "MEMBER",
      "anh@example.edu.vn",
    ],
  ]);
}
