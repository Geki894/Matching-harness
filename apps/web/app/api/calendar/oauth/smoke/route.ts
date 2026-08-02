import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { resolvePrivilegedSession } from "../../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  isCalendarOAuthConfigured,
  runCentralCalendarSmoke,
} from "../../../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";

export async function POST(request: Request) {
  const target = new URL("/quan-tri/calendar", request.url);
  if (!isCalendarOAuthConfigured()) {
    target.searchParams.set("status", "not_configured");
    return NextResponse.redirect(target, 303);
  }
  const adminToken = (await cookies()).get(
    "mentor_booking_admin_session",
  )?.value;
  if (
    !adminToken ||
    (await resolvePrivilegedSession(adminToken)).outcome !== "AUTHORIZED"
  ) {
    target.pathname = "/quan-tri/dang-nhap";
    return NextResponse.redirect(target, 303);
  }
  const result = await runCentralCalendarSmoke();
  target.searchParams.set(
    "status",
    result.outcome === "PASS" ? "smoke_pass" : "smoke_fail",
  );
  return NextResponse.redirect(target, 303);
}
