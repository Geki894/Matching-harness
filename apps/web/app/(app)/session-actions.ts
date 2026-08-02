"use server";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { revokeAppSession } from "../../src/modules/identity/infrastructure/s01_3/otp-adapter";

async function endSession(everyDevice: boolean) {
  const jar = await cookies();
  const tokens = [
    jar.get("mentor_booking_session")?.value,
    jar.get("mentor_booking_admin_session")?.value,
  ].filter((token): token is string => Boolean(token));
  await Promise.all(
    tokens.map((token) =>
      revokeAppSession(token, everyDevice).catch(() => undefined),
    ),
  );
  jar.delete("mentor_booking_session");
  jar.delete("mentor_booking_admin_session");
  redirect("/");
}

export async function logoutCurrent() {
  await endSession(false);
}
export async function logoutAllDevices() {
  await endSession(true);
}
