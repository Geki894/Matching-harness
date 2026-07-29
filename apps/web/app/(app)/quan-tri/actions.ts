"use server";

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import {
  cancelFinalOnlineRecovery,
  resolveLateCancellation,
  resolveOnlineRecoveryWithManualMeet,
  reviewProfessionalProfile,
  reopenProfessionalProfile,
  revokeProfessionalProfile,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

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
