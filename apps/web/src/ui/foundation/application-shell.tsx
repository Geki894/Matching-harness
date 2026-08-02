"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  CalendarDays,
  ClipboardList,
  FileWarning,
  LayoutDashboard,
  LogOut,
  MessageSquareText,
  Settings,
  Users,
  UserRound,
} from "lucide-react";
import type { ReactNode } from "react";
import {
  logoutAllDevices,
  logoutCurrent,
} from "../../../app/(app)/session-actions";

const navigation = [
  { href: "/cong-viec", label: "Ghép cặp", icon: LayoutDashboard },
  { href: "/loi-moi", label: "Lời mời", icon: ClipboardList },
  { href: "/cuoc-hop", label: "Cuộc gặp", icon: CalendarDays },
  {
    href: "/danh-gia-cuoc-hop",
    label: "Đánh giá & ghi chú",
    icon: MessageSquareText,
  },
  { href: "/nhom", label: "Nhóm của tôi", icon: Users },
  {
    href: "/bao-cao-vi-pham",
    label: "Báo cáo & kháng nghị",
    icon: FileWarning,
  },
];

const authRoutes = new Set([
  "/dang-nhap",
  "/quan-tri/dang-nhap",
  "/quan-tri/kich-hoat",
]);

export function ApplicationShell({
  children,
  ordinaryRole,
  ordinaryUser,
}: {
  children: ReactNode;
  ordinaryRole?: string;
  ordinaryUser?: { email: string; displayName: string; role?: string };
}) {
  const pathname = usePathname();
  const isAdminContext = pathname.startsWith("/quan-tri");
  const initials = ordinaryUser?.displayName
    .split(/\s+/)
    .filter(Boolean)
    .slice(-2)
    .map((part) => part[0]?.toUpperCase())
    .join("");
  if (authRoutes.has(pathname)) return <>{children}</>;

  return (
    <div className="application-shell">
      <header className="application-header">
        <Link className="application-brand" href="/cong-viec">
          <img src="/logo.png" alt="" width={32} height={32} />
          <span>Mentor Booking</span>
        </Link>
        <p>
          {isAdminContext
            ? "Không gian quản trị hệ thống"
            : "Không gian kết nối và điều phối cuộc gặp"}
        </p>
        <Link
          className="application-profile"
          href={isAdminContext ? "/quan-tri" : "/ho-so"}
        >
          <span className="application-profile__avatar" aria-hidden="true">
            {isAdminContext ? "AD" : initials || "MB"}
          </span>
          <span className="application-profile__identity">
            <strong>
              {isAdminContext
                ? "Quản trị viên"
                : (ordinaryUser?.displayName ?? "Tài khoản")}
            </strong>
            <small>
              {isAdminContext ? "Phiên Admin" : (ordinaryUser?.email ?? "")}
            </small>
          </span>
          <UserRound size={17} aria-hidden="true" />
        </Link>
      </header>

      <aside className="application-sidebar" aria-label="Điều hướng chính">
        {!isAdminContext ? (
          <nav>
            <p className="application-sidebar__label">Không gian làm việc</p>
            {navigation
              .filter(({ href }) => {
                if (ordinaryRole === "GROUP_LEADER") return true;
                return href !== "/cong-viec" && href !== "/nhom";
              })
              .map(({ href, label, icon: Icon }) => (
                <Link
                  key={href}
                  href={href}
                  className={pathname === href ? "is-active" : undefined}
                >
                  <Icon size={18} aria-hidden="true" />
                  {label}
                </Link>
              ))}
          </nav>
        ) : null}
        {isAdminContext ? (
          <nav>
            <p className="application-sidebar__label">Quản trị</p>
            <Link
              href="/quan-tri"
              className={pathname === "/quan-tri" ? "is-active" : undefined}
            >
              <Settings size={18} aria-hidden="true" />
              Bảng điều phối
            </Link>
            <Link href="/quan-tri/cau-hinh">
              <Settings size={18} aria-hidden="true" />
              Cấu hình hệ thống
            </Link>
          </nav>
        ) : null}
        <div className="application-sidebar__session">
          <form action={logoutCurrent}>
            <button type="submit">
              <LogOut size={18} aria-hidden="true" />
              Đăng xuất
            </button>
          </form>
          <form action={logoutAllDevices}>
            <button type="submit" className="application-sidebar__danger">
              Đăng xuất mọi thiết bị
            </button>
          </form>
        </div>
      </aside>

      <div className="application-content">{children}</div>
    </div>
  );
}
