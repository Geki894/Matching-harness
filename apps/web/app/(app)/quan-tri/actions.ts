"use server";

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import {
  cancelFinalOnlineRecovery,
  completeRecipientContainmentWithRecreatedEvent,
  resolveLateCancellation,
  resolveOnlineRecoveryWithManualMeet,
  resolveRecipientContainment,
  reviewProfessionalProfile,
  reopenProfessionalProfile,
  revokeProfessionalProfile,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import {
  recreateOnlineMeetingWithoutAttendee,
  removeOnlineMeetingAttendee,
} from "../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";
import { runBrevoDemoSmoke } from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";

export async function runBrevoDemoSmokeAction() {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const { resolvePrivilegedSession } =
    await import("../../../src/modules/identity/infrastructure/s01_3/otp-adapter");
  if ((await resolvePrivilegedSession(token)).outcome !== "AUTHORIZED") {
    redirect("/quan-tri/dang-nhap");
  }
  const result = await runBrevoDemoSmoke();
  revalidatePath("/quan-tri");
  redirect(`/quan-tri?mail=${result.outcome.toLowerCase()}`);
}

export async function resolveLateCancellationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await resolveLateCancellation({
    adminToken: token,
    lateRequestId: String(formData.get("lateRequestId") ?? ""),
    decision: String(formData.get("decision")) as "APPROVE" | "DENY",
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
}

export async function decideProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await reviewProfessionalProfile({
    adminToken: token,
    profileId: String(formData.get("profileId")),
    expectedVersion: Number(formData.get("version")),
    decision: String(formData.get("decision")) as "APPROVE" | "REJECT",
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
}
export async function reopenProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await reopenProfessionalProfile({
    adminToken: token,
    profileId: String(formData.get("profileId")),
    expectedVersion: Number(formData.get("version")),
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
}
export async function revokeProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await revokeProfessionalProfile({
    adminToken: token,
    profileId: String(formData.get("profileId")),
    expectedVersion: Number(formData.get("version")),
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
}

export async function containRecipientAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  const eventId = String(formData.get("providerEventId") ?? "");
  const email = String(formData.get("recipientEmail") ?? "");
  let removed = false;
  try {
    removed = eventId
      ? await removeOnlineMeetingAttendee(eventId, email)
      : false;
  } catch {
    removed = false;
  }
  if (!removed && eventId) {
    try {
      const replacement = await recreateOnlineMeetingWithoutAttendee(
        eventId,
        email,
        Number(formData.get("generation")),
      );
      await completeRecipientContainmentWithRecreatedEvent({
        adminToken: token,
        incidentId: String(formData.get("incidentId")),
        generation: Number(formData.get("generation")),
        providerEventId: replacement.eventId,
        meetUrl: replacement.meetUrl,
      });
      revalidatePath("/quan-tri");
      return;
    } catch {
      // Keep the containment incident visible; no unverified success is recorded.
    }
  }
  await resolveRecipientContainment({
    adminToken: token,
    incidentId: String(formData.get("incidentId")),
    generation: Number(formData.get("generation")),
    targetAbsent: removed,
    providerProof: { eventId, recipientEmail: email, readBackAbsent: removed },
  });
  revalidatePath("/quan-tri");
}

export async function provideManualMeetAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await resolveOnlineRecoveryWithManualMeet({
    adminToken: token,
    incidentId: String(formData.get("incidentId") ?? ""),
    meetUrl: String(formData.get("meetUrl") ?? ""),
  });
  revalidatePath("/quan-tri");
}

export async function cancelFinalRecoveryAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await cancelFinalOnlineRecovery(
    token,
    String(formData.get("incidentId") ?? ""),
  );
  revalidatePath("/quan-tri");
}
