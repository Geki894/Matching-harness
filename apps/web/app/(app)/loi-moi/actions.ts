"use server";
import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { randomUUID } from "node:crypto";
import {
  reportProposalProblem,
  respondToProfileInvitation,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

export async function respondInvitationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const action = String(formData.get("action")) as
    "ACCEPT" | "COUNTER" | "REJECT";
  const outcome = await respondToProfileInvitation({
    sessionToken: token,
    invitationId: String(formData.get("invitationId")),
    action,
    phaseVersion: Number(formData.get("phaseVersion")),
    idempotencyKey: `candidate-response-${randomUUID()}`,
    slot:
      String(
        formData.get(action === "COUNTER" ? "counterSlot" : "slot") || "",
      ) || undefined,
    mode: String(formData.get("mode") || "") || undefined,
    reason: String(formData.get("reason") || "") || undefined,
  });

  const notice =
    outcome === "ACCEPTED"
      ? "accepted"
      : outcome === "COUNTERED"
        ? "countered"
        : outcome === "REJECTED"
          ? "rejected"
          : outcome === "SLOT_OR_MODE_INVALID"
            ? "invalid-slot"
            : "unavailable";

  revalidatePath("/loi-moi");
  redirect(`/loi-moi?response=${notice}`);
}

export async function reportProposalProblemAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const outcome = await reportProposalProblem({
    sessionToken: token,
    invitationId: String(formData.get("invitationId") ?? ""),
    reason: String(formData.get("proposalProblemReason") ?? ""),
    phaseVersion: Number(formData.get("phaseVersion")),
    idempotencyKey: `proposal-problem-${randomUUID()}`,
  });
  revalidatePath("/loi-moi");
  redirect(`/loi-moi?proposal=${outcome === "REPORTED" ? "reported" : "invalid"}`);
}
