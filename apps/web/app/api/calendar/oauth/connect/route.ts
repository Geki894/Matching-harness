import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { resolvePrivilegedSession } from "../../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  calendarOAuthCookie,
  createAuthorizationRequest,
  isCalendarOAuthConfigured,
} from "../../../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";

export async function GET(request: Request) {
  const adminToken = (await cookies()).get(
    "mentor_booking_admin_session",
  )?.value;
  const target = new URL("/quan-tri/calendar", request.url);
  if (!isCalendarOAuthConfigured()) {
    target.searchParams.set("status", "not_configured");
    return NextResponse.redirect(target, 303);
  }
  if (
    !adminToken ||
    (await resolvePrivilegedSession(adminToken)).outcome !== "AUTHORIZED"
  ) {
    return NextResponse.redirect(new URL("/quan-tri/dang-nhap", request.url));
  }
  const authorizationRequest = createAuthorizationRequest();
  const response = NextResponse.redirect(authorizationRequest.authorizationUrl);
  response.cookies.set(
    calendarOAuthCookie.name,
    authorizationRequest.cookieValue,
    {
      httpOnly: true,
      sameSite: "lax",
      secure: process.env.NODE_ENV === "production",
      maxAge: calendarOAuthCookie.maxAge,
      path: "/api/calendar/oauth",
    },
  );
  return response;
}
