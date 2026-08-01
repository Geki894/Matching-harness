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

export function ApplicationShell({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  if (authRoutes.has(pathname)) return <>{children}</>;

  return (
    <div className="application-shell">
      <header className="application-header">
        <Link className="application-brand" href="/cong-viec">
          <img src="/logo.png" alt="" width={32} height={32} />
          <span>Mentor Booking</span>
        </Link>
        <p>Không gian kết nối và điều phối cuộc gặp</p>
        <Link className="application-profile" href="/ho-so">
          <span className="application-profile__avatar" aria-hidden="true">
            NA
          </span>
          <span className="application-profile__identity">
            <strong>Nguyễn Hải An</strong>
            <small>Tài khoản demo</small>
          </span>
          <UserRound size={17} aria-hidden="true" />
        </Link>
      </header>

      <aside className="application-sidebar" aria-label="Điều hướng chính">
        <nav>
          <p className="application-sidebar__label">Không gian làm việc</p>
          {navigation.map(({ href, label, icon: Icon }) => (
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
