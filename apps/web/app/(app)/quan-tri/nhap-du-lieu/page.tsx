import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolvePrivilegedSession } from "../../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { RosterImportForm } from "../../../../src/ui/story-s04_1/roster-import-form";

export default async function NhapDuLieuPage() {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const session = await resolvePrivilegedSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/quan-tri/dang-nhap");
  return (
    <main className="admin-shell">
      <RosterImportForm />
    </main>
  );
}
