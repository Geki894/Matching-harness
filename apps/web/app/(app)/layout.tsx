import type { Metadata } from "next";
import type { ReactNode } from "react";
import { cookies } from "next/headers";
import "../(public)/globals.css";
import { ApplicationShell } from "../../src/ui/foundation/application-shell";
import { readCurrentAccountSummary } from "../../src/modules/identity/infrastructure/s01_3/otp-adapter";

export const metadata: Metadata = {
  title: "Mentor Booking | Không gian làm việc",
  description:
    "Không gian làm việc an toàn cho nhóm, mentor, nhà đầu tư và quản trị viên Mentor Booking.",
  icons: { icon: "/favicon.png" },
};

export default async function ApplicationLayout({
  children,
}: Readonly<{ children: ReactNode }>) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  const ordinarySession: {
    outcome: string;
    role?: string;
    email?: string;
    displayName?: string;
  } = token
    ? await readCurrentAccountSummary(token).catch(() => ({
        outcome: "FORBIDDEN",
      }))
    : { outcome: "FORBIDDEN" };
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
        <ApplicationShell
          ordinaryRole={
            ordinarySession.outcome === "AUTHORIZED"
              ? ordinarySession.role
              : undefined
          }
          ordinaryUser={
            ordinarySession.outcome === "AUTHORIZED" && ordinarySession.email
              ? {
                  email: ordinarySession.email,
                  displayName:
                    ordinarySession.displayName ?? ordinarySession.email,
                  role: ordinarySession.role,
                }
              : undefined
          }
        >
          {children}
        </ApplicationShell>
      </body>
    </html>
  );
}
