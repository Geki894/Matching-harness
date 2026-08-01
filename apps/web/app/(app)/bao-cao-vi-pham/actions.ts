"use server";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import {
  submitUserReport,
  submitSanctionAppeal,
} from "../../../src/modules/enforcement/infrastructure/enforcement-adapter";

export async function submitReportAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const targetType = String(formData.get("targetType") ?? "PROFESSIONAL") as
    "GROUP" | "PROFESSIONAL" | "MEETING";
  const targetId = String(formData.get("targetId") ?? "");
  const category = String(formData.get("category") ?? "OTHER") as
    "NO_SHOW" | "UNPROFESSIONAL" | "POLICY_VIOLATION" | "OTHER";
  const reasonText = String(formData.get("reasonText") ?? "").trim();
  const evidenceUrl = String(formData.get("evidenceUrl") ?? "").trim();

  if (!targetId || !reasonText) {
    redirect("/bao-cao-vi-pham?error=missing_fields");
  }

  await submitUserReport({
    sessionToken: token,
    targetType,
    targetId,
    category,
    reasonText,
    evidenceUrl: evidenceUrl || undefined,
  });

  redirect("/bao-cao-vi-pham?reportSent=true");
}

export async function submitAppealAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const sanctionId = String(formData.get("sanctionId") ?? "");
  const appealReason = String(formData.get("appealReason") ?? "").trim();
  const evidenceUrl = String(formData.get("evidenceUrl") ?? "").trim();

  if (!sanctionId || !appealReason) {
    redirect("/bao-cao-vi-pham?error=missing_appeal_fields");
  }

  await submitSanctionAppeal({
    sessionToken: token,
    sanctionId,
    appealReason,
    evidenceUrl: evidenceUrl || undefined,
  });

  redirect("/bao-cao-vi-pham?appealSent=true");
}
