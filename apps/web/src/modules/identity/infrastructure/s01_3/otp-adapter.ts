import "server-only";
import { createHash, randomInt } from "node:crypto";
type PendingOtp = {
  code: string;
  expiresAt: number;
  attempts: number;
  issuedAt: number;
};
const pending = new Map<string, PendingOtp>();
export type OtpAdapterResult =
  | "ISSUED"
  | "RATE_LIMITED"
  | "VERIFIED"
  | "INVALID"
  | "EXPIRED_OR_INVALID"
  | "LOCKED";
export function hashOtp(value: string) {
  return createHash("sha256").update(value).digest("hex");
}
export function issueFakeOtp(
  email: string,
  now = Date.now(),
): OtpAdapterResult {
  const current = pending.get(email);
  if (current && now - current.issuedAt < 60_000) return "RATE_LIMITED";
  pending.set(email, {
    code: String(randomInt(0, 1_000_000)).padStart(6, "0"),
    expiresAt: now + 600_000,
    attempts: 0,
    issuedAt: now,
  });
  return "ISSUED";
}
export function verifyFakeOtp(
  email: string,
  code: string,
  now = Date.now(),
): OtpAdapterResult {
  const current = pending.get(email);
  if (!current || current.expiresAt <= now) return "EXPIRED_OR_INVALID";
  if (current.attempts >= 5) return "LOCKED";
  if (current.code !== code) {
    current.attempts += 1;
    return "INVALID";
  }
  pending.delete(email);
  return "VERIFIED";
}
