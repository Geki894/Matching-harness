import Link from "next/link";
import {
  logoutAllDevices,
  logoutCurrent,
} from "../../../app/(app)/session-actions";

export function SessionControls() {
  return (
    <nav
      className="session-controls"
      aria-label="Điều hướng và phiên đăng nhập"
      style={{
        display: "flex",
        flexDirection: "column",
        gap: "0.75rem",
        marginTop: "1.5rem",
        borderTop: "1px solid #e2e8f0",
        paddingTop: "1rem",
      }}
    >
      <div
        style={{
          display: "flex",
          flexWrap: "wrap",
          gap: "0.75rem",
          alignItems: "center",
        }}
      >
        <Link href="/cong-viec" className="link-button">
          Trang chủ / Ghép cặp
        </Link>
        <Link href="/cuoc-hop" className="link-button">
          Cuộc gặp của tôi
        </Link>
        <Link href="/phan-hoi" className="link-button">
          Phản hồi đề xuất
        </Link>
        <Link href="/nhom" className="link-button">
          Quản lý nhóm
        </Link>
        <Link href="/bao-cao-vi-pham" className="link-button">
          Báo cáo & Kháng nghị
        </Link>
      </div>

      <div style={{ display: "flex", gap: "1rem", alignItems: "center" }}>
        <form action={logoutCurrent}>
          <button
            className="link-button"
            type="submit"
            style={{ color: "#dc2626" }}
          >
            Đăng xuất
          </button>
        </form>
        <form action={logoutAllDevices}>
          <button
            className="link-button"
            type="submit"
            style={{ color: "#dc2626" }}
          >
            Đăng xuất tất cả thiết bị
          </button>
        </form>
      </div>
    </nav>
  );
}
