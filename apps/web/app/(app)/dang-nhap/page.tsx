import { OtpForm } from "../../../src/ui/story-s01_3/otp-form";
import { ContextSelector } from "../../../src/ui/story-s01_3/context-selector";
type Props = { searchParams: Promise<{ nguCanh?: string }> };
export default async function DangNhapPage({ searchParams }: Props) {
  const params = await searchParams;
  const sample =
    params.nguCanh === "0"
      ? []
      : params.nguCanh === "2"
        ? [
            {
              id: "nhom-a",
              label: "Nhóm khởi nghiệp A",
              role: "Đại diện nhóm",
            },
            { id: "mentor-a", label: "Mentor công nghệ", role: "Mentor" },
          ]
        : [
            {
              id: "nhom-a",
              label: "Nhóm khởi nghiệp A",
              role: "Đại diện nhóm",
            },
          ];
  return (
    <main className="auth-shell">
      <a className="wordmark" href="/">
        Mentor Booking
      </a>
      <OtpForm />
      <ContextSelector contexts={sample} />
    </main>
  );
}
