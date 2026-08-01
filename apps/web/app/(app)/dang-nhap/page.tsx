import { cookies } from "next/headers";
import { OtpForm } from "../../../src/ui/story-s01_3/otp-form";
import { readProfessionalDraftFromOnboardingSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
export default async function DangNhapPage({
  searchParams,
}: {
  searchParams: Promise<{ email?: string; flow?: string }>;
}) {
  const params = await searchParams;
  const onboardingToken = (await cookies()).get(
    "mentor_booking_professional_onboarding",
  )?.value;
  const existingDraft =
    params.flow === "professional" && onboardingToken
      ? await readProfessionalDraftFromOnboardingSession(onboardingToken).catch(
          () => ({ outcome: "FORBIDDEN" as const }),
        )
      : { outcome: "FORBIDDEN" as const };
  return (
    <main className="auth-shell">
      <a className="wordmark" href="/">
        Mentor Booking
      </a>
      <OtpForm
        initialEmail={params.email ?? ""}
        professionalFlow={params.flow === "professional"}
        hasProfessionalProof={
          existingDraft.outcome === "NO_DRAFT" ||
          existingDraft.outcome === "DRAFT"
        }
        initialProfessionalDraft={
          existingDraft.outcome === "DRAFT" &&
          existingDraft.profileId &&
          existingDraft.profileType &&
          typeof existingDraft.version === "number"
            ? {
                profileId: existingDraft.profileId,
                profileType: existingDraft.profileType,
                version: existingDraft.version,
              }
            : undefined
        }
      />
    </main>
  );
}
