import type { Metadata } from "next";
import type { ReactNode } from "react";
import "../(public)/globals.css";
import { ApplicationShell } from "../../src/ui/foundation/application-shell";

export const metadata: Metadata = {
  title: "Mentor Booking | Không gian làm việc",
  description:
    "Không gian làm việc an toàn cho nhóm, mentor, nhà đầu tư và quản trị viên Mentor Booking.",
  icons: { icon: "/favicon.png" },
};

export default function ApplicationLayout({
  children,
}: Readonly<{ children: ReactNode }>) {
  return (
    <html lang="vi" suppressHydrationWarning>
      <head>
        <link rel="icon" href="/favicon.png" />
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:ital,wght@0,400;0,500;0,600;0,700;0,800;1,400&display=swap"
          rel="stylesheet"
        />
      </head>
      <body suppressHydrationWarning>
        <ApplicationShell>{children}</ApplicationShell>
      </body>
    </html>
  );
}
