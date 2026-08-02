import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import {
  readCurrentAccountSummary,
  readOwnProfessionalProfile,
} from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
import { FlashToast } from "../../../src/ui/foundation/flash-toast";
import { updateProfessionalProfileAction } from "./actions";

const roleLabel = (role: string | undefined) =>
  role === "GROUP_LEADER"
    ? "Trưởng nhóm"
    : role === "INVESTOR"
      ? "Nhà đầu tư"
      : role === "MENTOR"
        ? "Mentor"
        : "Tài khoản";

const taxonomyKindLabel: Record<string, string> = {
  NGANH: "Ngành",
  CHUYEN_MON: "Chuyên môn",
  QUAN_TAM: "Mối quan tâm",
};

export default async function HoSoPage({
  searchParams,
}: {
  searchParams: Promise<{ profile?: string }>;
}) {
  const { profile: profileStatus } = await searchParams;
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");
  const account = await readCurrentAccountSummary(token).catch(
    () => ({ outcome: "FORBIDDEN" }) as Awaited<ReturnType<typeof readCurrentAccountSummary>>,
  );
  const email = account.email;
  if (account.outcome !== "AUTHORIZED" || !email) redirect("/dang-nhap");

  const displayName = account.displayName ?? email;
  const initials = displayName
    .split(/\s+/)
    .filter(Boolean)
    .slice(-2)
    .map((part) => part[0]?.toUpperCase())
    .join("");
  const isProfessional = account.role === "MENTOR" || account.role === "INVESTOR";
  const professional: Awaited<ReturnType<typeof readOwnProfessionalProfile>> = isProfessional
    ? await readOwnProfessionalProfile(token).catch(
        () => ({ outcome: "FORBIDDEN" }) as Awaited<ReturnType<typeof readOwnProfessionalProfile>>,
      )
    : { outcome: "FORBIDDEN" };
  const profile = professional.profile;

  return (
    <main className="auth-shell profile-page-shell">
      <section className="otp-card profile-page-card" aria-labelledby="profile-title">
        <p className="section-kicker">HỒ SƠ CỦA TÔI</p>
        <div className="profile-hero">
          <div className="profile-hero__avatar" aria-hidden="true">{initials || "MB"}</div>
          <div>
            <h1 id="profile-title">{displayName}</h1>
            <p className="profile-hero__role">{roleLabel(account.role)}</p>
          </div>
        </div>

        <div className="profile-details" aria-label="Thông tin tài khoản">
          <div><span>Email đăng ký</span><strong>{email}</strong></div>
          <div><span>Vai trò</span><strong>{roleLabel(account.role)}</strong></div>
          <div><span>Trạng thái tài khoản</span><strong className="profile-details__active">Đang hoạt động</strong></div>
        </div>

        {isProfessional && profile ? (
          <section className="professional-profile" aria-labelledby="professional-profile-title">
            <div className="professional-profile__header">
              <div>
                <p className="section-kicker">HỒ SƠ CHUYÊN MÔN</p>
                <h2 id="professional-profile-title">{account.role === "INVESTOR" ? "Hồ sơ Nhà đầu tư" : "Hồ sơ Mentor"}</h2>
                <p>Chuyên môn và mối quan tâm của bạn là dữ liệu đầu vào để hệ thống gợi ý bạn cho các nhóm phù hợp.</p>
              </div>
              <span className="professional-profile__status">{profile.acceptingRequests ? "Đang nhận lời mời" : "Tạm ngừng nhận lời mời"}</span>
            </div>

            {profileStatus === "updated" ? <FlashToast message="Đã cập nhật hồ sơ chuyên môn. Các đề xuất ghép cặp sau đó sẽ dùng thông tin mới." /> : null}
            {profileStatus === "invalid" ? <p className="alert alert--error" role="alert">Không thể lưu hồ sơ. Hãy kiểm tra các thông tin bắt buộc hoặc tải lại trang nếu hồ sơ vừa được cập nhật ở nơi khác.</p> : null}

            <form action={updateProfessionalProfileAction} className="professional-profile__form">
              <input type="hidden" name="version" value={profile.version} />
              <div className="professional-profile__grid">
                <label>Họ và tên hiển thị<input name="displayName" required minLength={2} maxLength={120} defaultValue={profile.displayName} /></label>
                <label>Tổ chức / quỹ<input name="organization" maxLength={160} defaultValue={profile.organization} /></label>
                <label>Chức danh<input name="title" maxLength={160} defaultValue={profile.title} /></label>
                <label>Lĩnh vực quan tâm (mô tả ngắn)<input name="interests" required minLength={2} maxLength={500} defaultValue={profile.interests} /></label>
              </div>
              <label>Giới thiệu kinh nghiệm<textarea name="bio" required minLength={20} maxLength={2000} rows={5} defaultValue={profile.bio} /></label>

              <fieldset className="professional-profile__taxonomy">
                <legend>Ngành, chuyên môn và mối quan tâm</legend>
                <p>Chọn ít nhất một mục. Dữ liệu này được dùng trực tiếp để xếp hạng gợi ý cho nhóm.</p>
                <div className="professional-profile__taxonomy-groups">
                  {Object.entries(taxonomyKindLabel).map(([kind, label]) => {
                    const options = (professional.taxonomy ?? []).filter((item) => item.kind === kind);
                    if (!options.length) return null;
                    return <div key={kind} className="professional-profile__taxonomy-group">
                      <strong>{label}</strong>
                      {options.map((item) => <label key={item.code} className="professional-profile__taxonomy-option">
                        <input type="checkbox" name="taxonomyCodes" value={item.code} defaultChecked={profile.taxonomyCodes.includes(item.code)} />
                        <span>{item.label}</span>
                      </label>)}
                    </div>;
                  })}
                </div>
              </fieldset>
              <div className="professional-profile__actions">
                <button className="button button--primary">Lưu hồ sơ chuyên môn</button>
                <p>Thay đổi áp dụng cho các gợi ý và lời mời tạo sau thời điểm lưu.</p>
              </div>
            </form>
          </section>
        ) : (
          <div className="profile-page__note"><strong>Thông tin hồ sơ</strong><p>Đây là trang thông tin cơ bản của tài khoản.</p></div>
        )}
      </section>
    </main>
  );
}
