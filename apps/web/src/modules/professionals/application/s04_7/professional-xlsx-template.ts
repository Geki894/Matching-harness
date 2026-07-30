import { tabularXlsxTemplate } from "../../../groups/application/s04_1/xlsx-template";
import { PROFESSIONAL_IMPORT_COLUMNS } from "./professional-import-parser";

export function professionalImportXlsxTemplate() {
  return tabularXlsxTemplate("Chuyen gia", [
    [...PROFESSIONAL_IMPORT_COLUMNS],
    [
      "mentor@example.edu.vn",
      "MENTOR",
      "Nguyen Van Mentor",
      "FPT University",
      "Giảng viên",
      "Chuyên gia công nghệ với kinh nghiệm cố vấn startup.",
      "Công nghệ; sản phẩm",
      "https://example.com/minh-chung",
    ],
    [
      "investor@example.edu.vn",
      "NHA_DAU_TU",
      "Tran Thi Investor",
      "Demo Ventures",
      "Đối tác",
      "Nhà đầu tư quan tâm startup công nghệ giai đoạn sớm.",
      "SaaS; fintech",
      "https://example.com/minh-chung",
    ],
  ]);
}
