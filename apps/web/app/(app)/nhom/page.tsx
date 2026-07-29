import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { readLeaderRoster } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";
import { GroupTransferForm } from "../../../src/ui/story-s04_3/group-transfer-form";
import { LeaderRosterProposalForm } from "../../../src/ui/story-s04_3/leader-roster-proposal-form";

export default async function NhomPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const roster = await readLeaderRoster(token).catch(() => ({
    outcome: "FORBIDDEN",
  }));
  if (roster.outcome !== "AUTHORIZED") redirect("/cong-viec");
  const authorizedRoster = roster as Awaited<
    ReturnType<typeof readLeaderRoster>
  >;
  return (
    <main className="auth-shell">
      <section className="otp-card">
        <p className="section-kicker">NHÓM CỦA TÔI</p>
        <h1>{authorizedRoster.groupName ?? authorizedRoster.groupCode}</h1>
        <p>
          Chỉ nhóm trưởng hiện tại có thể khởi tạo chuyển giao. Người được chọn
          có 48 giờ để xác nhận bằng email của chính họ.
        </p>
        <GroupTransferForm
          members={(authorizedRoster.members ?? []).filter(
            (member) => member.role === "MEMBER",
          )}
        />
        <LeaderRosterProposalForm />
      </section>
    </main>
  );
}
