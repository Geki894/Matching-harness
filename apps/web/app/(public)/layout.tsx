import type { Metadata } from "next";
import type { ReactNode } from "react";
import "./globals.css";

export const metadata: Metadata = {
  title: "Mentor Booking | Kết nối đúng người, đúng thời điểm",
  description:
    "Nền tảng kết nối nhóm sinh viên, startup, mentor và nhà đầu tư trong môi trường FPT.",
};

export default function PublicLayout({
  children,
}: Readonly<{ children: ReactNode }>) {
  return (
    <html lang="vi" suppressHydrationWarning>
      <body suppressHydrationWarning>{children}</body>
    </html>
  );
}
