import { professionalImportTemplate } from "../../../../../src/modules/professionals/application/s04_7/professional-import-parser";

export async function GET() {
  return new Response(professionalImportTemplate(), {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition":
        "attachment; filename=mentor-booking-professionals-template.csv",
    },
  });
}
