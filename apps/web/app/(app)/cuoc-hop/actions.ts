"use server";
import { cookies } from "next/headers";
import { randomUUID } from "node:crypto";
import {
  cancelRoomMeeting,
  confirmRoomMeeting,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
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

export async function cancelRoomAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) return;
  await cancelRoomMeeting({
    sessionToken: token,
    meetingId: String(formData.get("meetingId")),
    reason: String(formData.get("reason")),
    idempotencyKey: `cancel-ui-${randomUUID()}`,
  });
}
