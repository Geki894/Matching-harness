import { describe, expect, it } from "vitest";
import {
  createRosterPreview,
  rosterTemplate,
} from "../../apps/web/src/modules/groups/application/s04_1/roster-parser";
import { rosterXlsxTemplate } from "../../apps/web/src/modules/groups/application/s04_1/xlsx-template";

describe("roster parser", () => {
  it("đọc template CSV và giữ lỗi theo nhóm/dòng", () => {
    const preview = createRosterPreview({
      fileName: "roster.csv",
      bytes: Buffer.from(rosterTemplate()),
      mode: "SNAPSHOT",
    });
    expect(preview.issues).toEqual([]);
    expect(preview.groups).toEqual([
      { code: "MB-2026-01", members: 2, leaderCount: 1 },
    ]);
  });
  it("từ chối công thức hoặc header không đúng", () => {
    expect(() =>
      createRosterPreview({
        fileName: "bad.csv",
        bytes: Buffer.from("group_code,wrong\nX,=1+1"),
        mode: "DELTA",
      }),
    ).toThrow("ROSTER_FILE_INVALID");
    expect(() =>
      createRosterPreview({
        fileName: "bad.csv",
        bytes: Buffer.from(
          "group_code,member_student_id,member_full_name,member_role,member_email\nMB-01,=1+1,A,LEADER,a@example.test\nMB-01,SE2,B,MEMBER,b@example.test",
        ),
        mode: "DELTA",
      }),
    ).toThrow("ROSTER_FILE_INVALID");
  });
  it("đọc được XLSX template không chứa macro hoặc formula", () => {
    const preview = createRosterPreview({
      fileName: "roster.xlsx",
      bytes: rosterXlsxTemplate(),
      mode: "SNAPSHOT",
    });
    expect(preview.issues).toEqual([]);
    expect(preview.rows).toHaveLength(2);
  });
  it("bắt buộc cột thao tác rõ ràng trong Delta", () => {
    const preview = createRosterPreview({
      fileName: "roster.csv",
      bytes: Buffer.from(rosterTemplate("DELTA")),
      mode: "DELTA",
    });
    expect(preview.issues).toEqual([]);
    expect(preview.rows.every((row) => row.operation === "ADD")).toBe(true);
  });
});
