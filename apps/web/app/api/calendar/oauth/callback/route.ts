import { cookies } from "next/headers";
import { NextRequest, NextResponse } from "next/server";
import { resolvePrivilegedSession } from "../../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  calendarOAuthCookie,
  exchangeAuthorizationCode,
  verifyAuthorizationState,
} from "../../../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";

export async function GET(request: NextRequest) {
  const target = new URL("/quan-tri/calendar", request.url);
  const jar = await cookies();
  const adminToken = jar.get("mentor_booking_admin_session")?.value;
  const verifier = verifyAuthorizationState(
    jar.get(calendarOAuthCookie.name)?.value,
    request.nextUrl.searchParams.get("state"),
  );
  const code = request.nextUrl.searchParams.get("code");
  if (
    !adminToken ||
    (await resolvePrivilegedSession(adminToken)).outcome !== "AUTHORIZED" ||
    !verifier ||
    !code ||
    request.nextUrl.searchParams.has("error")
  ) {
    target.searchParams.set("status", "oauth_error");
  } else {
    try {
      await exchangeAuthorizationCode(code, verifier);
      target.searchParams.set("status", "connected");
    } catch {
      target.searchParams.set("status", "oauth_error");
    }
  }
  const response = NextResponse.redirect(target);
  response.cookies.set(calendarOAuthCookie.name, "", {
    maxAge: 0,
    path: "/api/calendar/oauth",
  });
  return response;
}
