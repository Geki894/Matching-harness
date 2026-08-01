import { LandingStateNotice } from "./components/landing-state-notice";
import { NetworkHero } from "./components/network-hero";
import {
  isLandingStateKey,
  roleOptions,
} from "../../src/ui/foundation/landing-model";
import {
  FileText,
  Send,
  CalendarCheck,
  Award,
  Users,
  Briefcase,
  GraduationCap,
  ArrowRight,
  ShieldCheck,
  Sparkles,
} from "lucide-react";

const workflowIcons = [FileText, Send, CalendarCheck, Award];

const workflowSteps = [
  [
    "01",
    "Khai báo nhu cầu",
    "Nhóm mô tả đề tài, lĩnh vực và những khung giờ phù hợp.",
  ],
  [
    "02",
    "Nhận đề xuất",
    "Hệ thống đưa thông tin đến mentor hoặc nhà đầu tư đúng chuyên môn.",
  ],
  [
    "03",
    "Chốt buổi gặp",
    "Chuyên gia chọn thời gian và hình thức gặp phù hợp với lịch của mình.",
  ],
  [
    "04",
    "Ghi nhận kết quả",
    "Hai bên lưu kết luận để hành trình hỗ trợ tiếp tục rõ ràng.",
  ],
] as const;

type LandingPageProps = {
  searchParams: Promise<{ "trang-thai"?: string }>;
};

export default async function LandingPage({ searchParams }: LandingPageProps) {
  const parameters = await searchParams;
  const stateParameter = parameters["trang-thai"] ?? null;
  const landingState = isLandingStateKey(stateParameter)
    ? stateParameter
    : null;

  return (
    <main>
      <p className="course-demo-badge" role="status">
        Môi trường demo học phần · Dữ liệu mô phỏng
      </p>
      <LandingStateNotice state={landingState} />
      <header className="site-header">
        <a
          className="wordmark"
          href="#dau-trang"
          aria-label="Mentor Booking, về đầu trang"
        >
          <img
            src="/logo.png"
            alt="Logo Mentor Booking"
            style={{
              width: "32px",
              height: "32px",
              borderRadius: "8px",
              objectFit: "cover",
            }}
          />
          Mentor Booking
        </a>
        <nav aria-label="Điều hướng trang chủ">
          <a href="#van-de">Vấn đề</a>
          <a href="#cach-hoat-dong">Cách hoạt động</a>
          <a href="#vai-tro">Vai trò</a>
        </nav>
        <a className="header-login" href="/dang-nhap">
          Đăng nhập
        </a>
      </header>

      <div id="dau-trang" className="landing-shell">
        <NetworkHero />

        <section
          id="van-de"
          className="statement-grid"
          aria-labelledby="statement-title"
        >
          <div>
            <p className="section-kicker">
              TỪ KẾT NỐI RỜI RẠC ĐẾN MỘT HÀNH TRÌNH RÕ RÀNG
            </p>
            <h2 id="statement-title">
              Mỗi buổi gặp nên bắt đầu từ sự phù hợp, không phải từ may mắn.
            </h2>
          </div>
          <p>
            Khi đề tài, năng lực, lĩnh vực quan tâm và thời gian đều được nhìn
            thấy trong cùng một luồng, nhóm có thể tập trung vào điều quan trọng
            nhất: biến ý tưởng thành bước đi tiếp theo.
          </p>
        </section>

        <section
          id="cach-hoat-dong"
          className="workflow"
          aria-labelledby="workflow-title"
        >
          <div className="section-heading">
            <p className="section-kicker">CÁCH HOẠT ĐỘNG</p>
            <h2 id="workflow-title">
              Một hành trình gọn để cuộc gặp tạo ra kết quả.
            </h2>
          </div>
          <ol className="workflow-grid">
            {workflowSteps.map(([number, title, description], index) => {
              const Icon = workflowIcons[index];
              return (
                <li key={number}>
                  <div
                    style={{
                      display: "flex",
                      alignItems: "center",
                      justifyContent: "space-between",
                      marginBottom: "12px",
                    }}
                  >
                    <span
                      style={{
                        fontSize: "14px",
                        fontWeight: 700,
                        color: "#2563eb",
                      }}
                    >
                      {number}
                    </span>
                    <Icon size={20} color="#2563eb" />
                  </div>
                  <h3>{title}</h3>
                  <p>{description}</p>
                </li>
              );
            })}
          </ol>
        </section>

        <section
          id="vai-tro"
          className="benefit-band"
          aria-labelledby="benefit-title"
        >
          <div className="benefit-band__heading">
            <p className="section-kicker">ĐÚNG NGƯỜI, ĐÚNG VAI TRÒ</p>
            <h2 id="benefit-title">
              Tôn trọng thời gian của cả nhóm lẫn chuyên gia.
            </h2>
          </div>
          <div className="benefit-cards">
            <article>
              <div
                style={{
                  display: "flex",
                  alignItems: "center",
                  gap: "10px",
                  marginBottom: "8px",
                }}
              >
                <Users size={20} color="#2563eb" />
                <h3 style={{ margin: 0 }}>Nhóm sinh viên / startup</h3>
              </div>
              <p>Chuẩn bị đề tài và gửi yêu cầu gặp có bối cảnh rõ ràng.</p>
            </article>
            <article>
              <div
                style={{
                  display: "flex",
                  alignItems: "center",
                  gap: "10px",
                  marginBottom: "8px",
                }}
              >
                <Briefcase size={20} color="#2563eb" />
                <h3 style={{ margin: 0 }}>Mentor / nhà đầu tư</h3>
              </div>
              <p>
                Xem đề xuất có chọn lọc, quyết định lịch và hình thức gặp theo
                quỹ thời gian thực tế.
              </p>
            </article>
            <article>
              <div
                style={{
                  display: "flex",
                  alignItems: "center",
                  gap: "10px",
                  marginBottom: "8px",
                }}
              >
                <GraduationCap size={20} color="#2563eb" />
                <h3 style={{ margin: 0 }}>Nhà trường</h3>
              </div>
              <p>
                Theo dõi tiến trình hỗ trợ, điều phối nguồn lực và bảo vệ trải
                nghiệm cộng đồng.
              </p>
            </article>
          </div>
        </section>

        <section
          id="chon-loi-vao"
          className="role-chooser"
          aria-labelledby="role-title"
        >
          <div className="section-heading">
            <p className="section-kicker">BẮT ĐẦU ĐÚNG LỐI VÀO</p>
            <h2 id="role-title">
              Bạn đang tham gia Mentor Booking với vai trò nào?
            </h2>
            <p>
              Chọn lối vào phù hợp. Hệ thống chỉ xác định quyền truy cập sau khi
              email được xác minh.
            </p>
          </div>
          <div className="role-grid">
            {roleOptions.map((role) => (
              <a className="role-card" href={role.href} key={role.id}>
                <span>
                  {role.id === "nhom" ? (
                    <Users size={20} />
                  ) : role.id === "chuyen-mon" ? (
                    <Briefcase size={20} />
                  ) : (
                    <ShieldCheck size={20} />
                  )}
                </span>
                <div>
                  <h3>{role.title}</h3>
                  <p>{role.description}</p>
                </div>
                <strong
                  style={{
                    display: "inline-flex",
                    alignItems: "center",
                    gap: "4px",
                  }}
                >
                  Tiếp tục <ArrowRight size={14} />
                </strong>
              </a>
            ))}
          </div>
        </section>
      </div>

      <footer className="site-footer">
        <span>Mentor Booking · Kết nối đúng người, đúng thời điểm</span>
        <a href="/dang-nhap">Đăng nhập</a>
      </footer>
    </main>
  );
}
