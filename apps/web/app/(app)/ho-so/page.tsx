import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { readCurrentAccountSummary } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";

const roleLabel = (role: string | undefined) =>
  role === "GROUP_LEADER"
    ? "Trưởng nhóm"
    : role === "INVESTOR"
      ? "Nhà đầu tư"
      : role === "MENTOR"
        ? "Mentor"
        : "Tài khoản";

export default async function HoSoPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const account: {
    outcome: string;
    email?: string;
    role?: string;
    displayName?: string;
  } = await readCurrentAccountSummary(token).catch(() => ({
    outcome: "FORBIDDEN",
  }));
  const email = account.email;
  if (account.outcome !== "AUTHORIZED" || !email) {
    redirect("/dang-nhap");
  }
  const displayName = account.displayName ?? email;
  const initials = displayName
    .split(/\s+/)
    .filter(Boolean)
    .slice(-2)
    .map((part) => part[0]?.toUpperCase())
    .join("");

  return (
    <main className="auth-shell profile-page-shell">
      <section
        className="otp-card profile-page-card"
        aria-labelledby="profile-title"
      >
        <p className="section-kicker">HỒ SƠ CỦA TÔI</p>
        <div className="profile-hero">
          <div className="profile-hero__avatar" aria-hidden="true">
            {initials || "MB"}
          </div>
          <div>
            <h1 id="profile-title">{displayName}</h1>
            <p className="profile-hero__role">{roleLabel(account.role)}</p>
          </div>
        </div>

        <div className="profile-details" aria-label="Thông tin tài khoản">
          <div>
            <span>Email đăng ký</span>
            <strong>{email}</strong>
          </div>
          <div>
            <span>Vai trò</span>
            <strong>{roleLabel(account.role)}</strong>
          </div>
          <div>
            <span>Trạng thái tài khoản</span>
            <strong className="profile-details__active">Đang hoạt động</strong>
          </div>
        </div>

        <div className="profile-page__note">
          <strong>Thông tin hồ sơ</strong>
          <p>
            Đây là trang thông tin cơ bản của tài khoản. Bạn có thể cập nhật
            thêm thông tin cá nhân khi tính năng chỉnh sửa hồ sơ được mở.
          </p>
        </div>
      </section>
    </main>
  );
}
