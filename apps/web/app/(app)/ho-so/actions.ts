"use server";

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { updateOwnProfessionalProfile } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";

export async function updateProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const result = await updateOwnProfessionalProfile({
    token,
    expectedVersion: Number(formData.get("version")),
    displayName: String(formData.get("displayName") ?? ""),
    organization: String(formData.get("organization") ?? ""),
    title: String(formData.get("title") ?? ""),
    bio: String(formData.get("bio") ?? ""),
    interests: String(formData.get("interests") ?? ""),
    taxonomyCodes: formData.getAll("taxonomyCodes").map(String),
  });

  revalidatePath("/ho-so");
  redirect(`/ho-so?profile=${result === "UPDATED" ? "updated" : "invalid"}`);
}
