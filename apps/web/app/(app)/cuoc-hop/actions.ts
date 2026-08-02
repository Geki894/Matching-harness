"use server";
import { cookies } from "next/headers";
import { randomUUID } from "node:crypto";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import {
  deleteOnlineMeetingEvent,
  provisionOnlineMeeting,
} from "../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";
import {
  cancelRoomMeeting,
  completeCalendarCancellation,
  commitOnlineMeetingResource,
  confirmRoomMeeting,
  markCalendarCancellationPending,
  readOnlineMeetingForGroup,
  readCalendarProjectionForSession,
  recordOnlineProvisioningFailure,
  startOnlineMeetingProvisioning,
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
  revalidatePath("/cuoc-hop");
}

export async function confirmOnlineMeetingAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  let prepared: Awaited<ReturnType<typeof startOnlineMeetingProvisioning>>;
  try {
    prepared = await startOnlineMeetingProvisioning({
      sessionToken: token,
      invitationId: String(formData.get("invitationId")),
      phaseVersion: Number(formData.get("phaseVersion")),
      idempotencyKey: "online-ui-" + randomUUID(),
    });
  } catch {
    // A second click after a provider failure reuses the existing reservation.
    const pendingMeetingId = String(formData.get("pendingMeetingId") ?? "");
    if (!pendingMeetingId) {
      revalidatePath("/cuoc-hop");
      redirect("/cuoc-hop?online=unavailable");
    }
    prepared = await readOnlineMeetingForGroup(token, pendingMeetingId);
  }
  if (
    prepared.outcome !== "PROVISIONING" ||
    !prepared.meetingId ||
    !prepared.projectTitle ||
    !prepared.startsAt ||
    !prepared.endsAt
  ) {
    revalidatePath("/cuoc-hop");
    redirect("/cuoc-hop?online=unavailable");
  }

  let resource: { eventId: string; meetUrl: string } | undefined;
  try {
    resource = await provisionOnlineMeeting({
      meetingId: prepared.meetingId,
      projectTitle: prepared.projectTitle,
      startsAt: prepared.startsAt,
      endsAt: prepared.endsAt,
      attendees: prepared.attendees ?? [],
    });
    const committed = await commitOnlineMeetingResource({
      meetingId: prepared.meetingId,
      providerEventId: resource.eventId,
      meetUrl: resource.meetUrl,
    });
    if (committed !== "CONFIRMED") {
      await deleteOnlineMeetingEvent(resource.eventId);
      await recordOnlineProvisioningFailure(
        prepared.meetingId,
        "CALENDAR_RESOURCE_COMMIT_REJECTED",
      );
      revalidatePath("/cuoc-hop");
      redirect("/cuoc-hop?online=retry");
    }
  } catch (error) {
    const code =
      error instanceof Error && /^[A-Z0-9_:-]{1,120}$/.test(error.message)
        ? error.message
        : "CALENDAR_PROVISION_FAILED";
    await recordOnlineProvisioningFailure(prepared.meetingId, code);
    // The reservation remains intact. A future click can retry it and the
    // third failed provider attempt creates an Admin incident.
  }
  revalidatePath("/cuoc-hop");
  redirect(`/cuoc-hop?online=${resource ? "confirmed" : "retry"}`);
}

export async function cancelRoomAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const meetingId = String(formData.get("meetingId"));
  const projection = await readCalendarProjectionForSession(token, meetingId);
  const cancelled = await cancelRoomMeeting({
    sessionToken: token,
    meetingId,
    reason: String(formData.get("reason")),
    idempotencyKey: `cancel-ui-${randomUUID()}`,
  });
  if (cancelled === "CANCELLED" && projection.providerEventId) {
    await markCalendarCancellationPending(meetingId);
    try {
      await deleteOnlineMeetingEvent(projection.providerEventId);
      await completeCalendarCancellation(meetingId);
    } catch {
      // A failed provider cleanup remains visible as CANCEL_PENDING for recovery.
    }
  }
  revalidatePath("/cuoc-hop");
  const cancellation =
    cancelled === "CANCELLED"
      ? "cancelled"
      : cancelled === "LATE_CANCELLATION_REQUESTED" ||
          cancelled === "LATE_CANCELLATION_REQUIRED"
        ? "pending-approval"
        : "unavailable";
  redirect(`/cuoc-hop?cancellation=${cancellation}`);
}
