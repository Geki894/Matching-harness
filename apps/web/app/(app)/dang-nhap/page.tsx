import { OtpForm } from "../../../src/ui/story-s01_3/otp-form";
export default async function DangNhapPage() {
  return (
    <main className="auth-shell">
      <a className="wordmark" href="/">
        Mentor Booking
      </a>
      <OtpForm />
    </main>
  );
}
