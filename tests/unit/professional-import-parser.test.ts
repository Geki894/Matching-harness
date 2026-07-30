import { describe, expect, it } from "vitest";
import { createProfessionalImportPreview } from "../../apps/web/src/modules/professionals/application/s04_7/professional-import-parser";

describe("professional bulk import preview", () => {
  it("cho phép cùng email với hai role độc lập", () => {
    const source = [
      "email,role,display_name,organization,title,bio,interests,evidence_url",
      "tam@example.test,MENTOR,Tam Mentor,FPT,Giảng viên,Chuyên gia cố vấn startup công nghệ nhiều năm.,Công nghệ,https://example.test/mentor",
      "tam@example.test,NHA_DAU_TU,Tam Investor,FPT,Nhà đầu tư,Nhà đầu tư quan tâm startup công nghệ nhiều năm.,SaaS,https://example.test/investor",
    ].join("\n");
    const preview = createProfessionalImportPreview({
      fileName: "professionals.csv",
      bytes: Buffer.from(source),
    });
    expect(preview.rows).toHaveLength(2);
    expect(preview.issues).toEqual([]);
  });

  it("chỉ báo lỗi đúng dòng trùng email và role", () => {
    const source = [
      "email,role,display_name,organization,title,bio,interests,evidence_url",
      "tam@example.test,MENTOR,Tam Mentor,FPT,Giảng viên,Chuyên gia cố vấn startup công nghệ nhiều năm.,Công nghệ,https://example.test/mentor",
      "tam@example.test,MENTOR,Tam Mentor,FPT,Giảng viên,Chuyên gia cố vấn startup công nghệ nhiều năm.,Công nghệ,https://example.test/mentor-2",
    ].join("\n");
    const preview = createProfessionalImportPreview({
      fileName: "professionals.csv",
      bytes: Buffer.from(source),
    });
    expect(preview.issues).toEqual(
      expect.arrayContaining([
        expect.objectContaining({ row: 3, field: "role" }),
      ]),
    );
  });
});
