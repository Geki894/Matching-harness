import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { resolveCourseSession } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { MatchingWorkbench } from "../../../src/ui/epic-s02/matching-workbench";
import { SessionControls } from "../../../src/ui/foundation/session-controls";
import { readScheduleFoundation } from "../../../src/modules/matching/infrastructure/s02_1/schedule-foundation";

export default async function CongViecPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const session = await resolveCourseSession(token);
  if (session.outcome !== "AUTHORIZED") redirect("/dang-nhap");
  const schedule = await readScheduleFoundation();
  return (
    <>
      {session.role === "NHOM" ? (
        <p className="course-demo-badge">
          <a href="/nhom">Quản lý nhóm</a>
        </p>
      ) : null}
      <MatchingWorkbench
        sessionControls={<SessionControls />}
        slots={schedule.slots}
      />
    </>
  );
}
