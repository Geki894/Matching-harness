import { professionalImportXlsxTemplate } from "../../../../../src/modules/professionals/application/s04_7/professional-xlsx-template";

export async function GET() {
  return new Response(professionalImportXlsxTemplate(), {
    headers: {
      "Content-Type":
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      "Content-Disposition":
        "attachment; filename=mentor-booking-professionals-template.xlsx",
    },
  });
}
