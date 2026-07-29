"use server";
import { cookies } from "next/headers";
import { randomUUID } from "node:crypto";
import { confirmRoomMeeting } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
export async function confirmRoomAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) return;
  await confirmRoomMeeting({
    sessionToken: token,
    invitationId: String(formData.get("invitationId")),
    roomCode: String(formData.get("roomCode")),
    phaseVersion: Number(formData.get("phaseVersion")),
    idempotencyKey: `room-ui-${randomUUID()}`,
  });
}
