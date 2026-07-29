import {
  rosterTemplate,
  type RosterMode,
} from "../../../../../src/modules/groups/application/s04_1/roster-parser";
export async function GET(request: Request) {
  const mode: RosterMode =
    new URL(request.url).searchParams.get("mode") === "DELTA"
      ? "DELTA"
      : "SNAPSHOT";
  return new Response(rosterTemplate(mode), {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename=mentor-booking-roster-${mode.toLowerCase()}-template.csv`,
    },
  });
}
