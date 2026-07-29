import { OtpForm } from "../../../src/ui/story-s01_3/otp-form";
export default async function DangNhapPage({
  searchParams,
}: {
  searchParams: Promise<{ email?: string; flow?: string }>;
}) {
  const params = await searchParams;
  return (
    <main className="auth-shell">
      <a className="wordmark" href="/">
        Mentor Booking
      </a>
      <OtpForm
        initialEmail={params.email ?? ""}
        professionalFlow={params.flow === "professional"}
      />
    </main>
  );
}
