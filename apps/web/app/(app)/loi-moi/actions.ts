"use server";
import { cookies } from "next/headers";
import { respondToProfileInvitation } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

export async function respondInvitationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) return;
  const action = String(formData.get("action")) as
    "ACCEPT" | "COUNTER" | "REJECT";
  await respondToProfileInvitation({
    sessionToken: token,
    invitationId: String(formData.get("invitationId")),
    action,
    slot:
      String(
        formData.get(action === "COUNTER" ? "counterSlot" : "slot") || "",
      ) || undefined,
    mode: String(formData.get("mode") || "") || undefined,
    reason: String(formData.get("reason") || "") || undefined,
  });
}
