import { rosterXlsxTemplate } from "../../../../../src/modules/groups/application/s04_1/xlsx-template";
export async function GET(request: Request) {
  const mode =
    new URL(request.url).searchParams.get("mode") === "DELTA"
      ? "DELTA"
      : "SNAPSHOT";
  return new Response(rosterXlsxTemplate(mode), {
    headers: {
      "Content-Type":
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      "Content-Disposition": `attachment; filename=mentor-booking-roster-${mode.toLowerCase()}-template.xlsx`,
    },
  });
}
