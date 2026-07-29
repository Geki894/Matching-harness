"use server";
import { cookies } from "next/headers";
import { randomUUID } from "node:crypto";
import { respondToCounter } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
export async function respondCounterAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) return;
  await respondToCounter({
    sessionToken: token,
    invitationId: String(formData.get("invitationId")),
    phaseVersion: Number(formData.get("phaseVersion")),
    action: String(formData.get("action")) as "ACCEPT" | "REJECT",
    idempotencyKey: `counter-ui-${randomUUID()}`,
  });
}
