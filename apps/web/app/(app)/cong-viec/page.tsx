import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { MatchingWorkbench } from "../../../src/ui/epic-s02/matching-workbench";

export default async function CongViecPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");
  return <MatchingWorkbench />;
}
