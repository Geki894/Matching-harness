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
  if (roster.outcome !== "AUTHORIZED") {
    return (
      <main className="auth-shell group-page-shell">
        <section
          className="otp-card group-page-card"
          aria-labelledby="group-access-title"
        >
          <p className="section-kicker">NHÓM CỦA TÔI</p>
          <h1 id="group-access-title">Chưa thể mở không gian nhóm</h1>
          <p>
            Tài khoản hiện tại chưa được nhận diện là Trưởng nhóm của một nhóm
            đang hoạt động. Hãy đăng nhập lại bằng đúng tài khoản Trưởng nhóm
            hoặc liên hệ Admin để được cập nhật quyền.
          </p>
          <div className="button-row">
            <a className="button button--primary" href="/dang-nhap">
              Đăng nhập lại
            </a>
            <a className="button button--secondary" href="/cong-viec">
              Quay về Ghép cặp
            </a>
          </div>
        </section>
      </main>
    );
  }
  const authorizedRoster = roster as Awaited<
    ReturnType<typeof readLeaderRoster>
  >;
  return (
    <main className="auth-shell group-page-shell">
      <section className="otp-card group-page-card">
        <p className="section-kicker">NHÓM CỦA TÔI</p>
        <div className="group-page__heading">
          <div>
            <h1>{authorizedRoster.groupName ?? authorizedRoster.groupCode}</h1>
            <p>
              Quản lý thành viên, chuyển quyền trưởng nhóm và gửi đề xuất cập
              nhật.
            </p>
          </div>
          <span className="group-page__code">
            Mã nhóm: {authorizedRoster.groupCode}
          </span>
        </div>
        <div className="group-page__overview" aria-label="Tổng quan nhóm">
          <div>
            <span>Thành viên</span>
            <strong>{authorizedRoster.members?.length ?? 0}</strong>
          </div>
          <div>
            <span>Quyền hiện tại</span>
            <strong>Trưởng nhóm</strong>
          </div>
          <div>
            <span>Trạng thái</span>
            <strong>Đang hoạt động</strong>
          </div>
        </div>
        <section className="group-action-card" aria-labelledby="transfer-title">
          <div className="group-action-card__heading">
            <div>
              <p className="section-kicker">CHUYỂN QUYỀN</p>
              <h2 id="transfer-title">Chuyển quyền trưởng nhóm</h2>
            </div>
            <span className="group-action-card__step">Xác nhận qua email</span>
          </div>
          <p>
            Chọn một thành viên phù hợp. Người đó sẽ nhận email và có 48 giờ để
            xác nhận.
          </p>
          <GroupTransferForm
            members={(authorizedRoster.members ?? []).filter(
              (member) => member.role === "MEMBER",
            )}
          />
        </section>
        <LeaderRosterProposalForm />
      </section>
    </main>
  );
}
