export const roleOptions = [
  {
    id: "nhom",
    title: "Đại diện nhóm sinh viên/khởi nghiệp",
    description:
      "Khai báo đề tài, nhu cầu và những khung giờ phù hợp cho cả nhóm.",
    href: "/dang-nhap/nguoi-dung",
  },
  {
    id: "chuyen-mon",
    title: "Mentor hoặc nhà đầu tư",
    description:
      "Nhận đề xuất phù hợp, cân nhắc lịch và chọn hình thức gặp gỡ.",
    href: "/dang-nhap/nguoi-dung",
  },
  {
    id: "quan-tri",
    title: "Cổng quản trị",
    description:
      "Điều phối danh sách, lịch phòng và hỗ trợ các tình huống cần xử lý.",
    href: "/quan-tri/dang-nhap",
  },
] as const;

export const landingStates = {
  dangTai: {
    title: "Đang chuẩn bị không gian Mentor Booking",
    description:
      "Hệ thống đang tải thông tin cần thiết. Vui lòng chờ trong giây lát.",
    tone: "thong-tin",
  },
  trong: {
    title: "Chưa có dữ liệu để hiển thị",
    description:
      "Bạn có thể quay lại sau hoặc chọn một lối vào phù hợp bên dưới.",
    tone: "trung-tinh",
  },
  loi: {
    title: "Không thể tải dữ liệu",
    description:
      "Vui lòng thử lại. Nếu lỗi tiếp diễn, hãy liên hệ bộ phận hỗ trợ.",
    tone: "loi",
  },
  khongCoQuyen: {
    title: "Bạn chưa có quyền truy cập khu vực này",
    description:
      "Hãy đăng nhập bằng email đã được xác minh hoặc liên hệ quản trị viên.",
    tone: "canh-bao",
  },
  hetHanHoacGiamCap: {
    title: "Phiên đăng nhập đã hết hạn hoặc một dịch vụ đang tạm gián đoạn",
    description:
      "Bạn có thể đăng nhập lại hoặc thử một lựa chọn gặp trực tiếp khi được hỗ trợ.",
    tone: "canh-bao",
  },
} as const;

export type LandingStateKey = keyof typeof landingStates;

export function isLandingStateKey(
  value: string | null,
): value is LandingStateKey {
  return Boolean(value && Object.hasOwn(landingStates, value));
}
