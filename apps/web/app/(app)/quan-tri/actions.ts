"use server";

import { cookies } from "next/headers";
import { resolveLateCancellation } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

export async function resolveLateCancellationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await resolveLateCancellation({
    adminToken: token,
    lateRequestId: String(formData.get("lateRequestId") ?? ""),
    decision: String(formData.get("decision")) as "APPROVE" | "DENY",
    reason: String(formData.get("reason") ?? ""),
  });
}
