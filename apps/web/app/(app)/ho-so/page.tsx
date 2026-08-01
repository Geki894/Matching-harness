import { cookies } from "next/headers";
import { redirect } from "next/navigation";

export default async function HoSoPage() {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  return (
    <main className="auth-shell profile-page-shell">
      <section
        className="otp-card profile-page-card"
        aria-labelledby="profile-title"
      >
        <p className="section-kicker">HỒ SƠ CỦA TÔI</p>
        <div className="profile-hero">
          <div className="profile-hero__avatar" aria-hidden="true">
            NA
          </div>
          <div>
            <h1 id="profile-title">Nguyễn Hải An</h1>
            <p className="profile-hero__role">Trưởng nhóm · Tài khoản demo</p>
          </div>
        </div>

        <div className="profile-details" aria-label="Thông tin tài khoản">
          <div>
            <span>Email đăng ký</span>
            <strong>leader.demo@mentor-booking.test</strong>
          </div>
          <div>
            <span>Vai trò</span>
            <strong>Trưởng nhóm</strong>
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
