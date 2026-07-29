import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { resolvePrivilegedSession } from "../../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import {
  calendarOAuthCookie,
  createAuthorizationRequest,
} from "../../../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";

export async function GET() {
  const adminToken = (await cookies()).get(
    "mentor_booking_admin_session",
  )?.value;
  const origin = process.env.GOOGLE_CALENDAR_REDIRECT_URI;
  if (!origin)
    return NextResponse.json(
      { error: "CALENDAR_OAUTH_NOT_CONFIGURED" },
      { status: 503 },
    );
  if (
    !adminToken ||
    (await resolvePrivilegedSession(adminToken)).outcome !== "AUTHORIZED"
  ) {
    return NextResponse.redirect(new URL("/quan-tri/dang-nhap", origin));
  }
  const request = createAuthorizationRequest();
  const response = NextResponse.redirect(request.authorizationUrl);
  response.cookies.set(calendarOAuthCookie.name, request.cookieValue, {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    maxAge: calendarOAuthCookie.maxAge,
    path: "/api/calendar/oauth",
  });
  return response;
}
