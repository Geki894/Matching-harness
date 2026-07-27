export const OTP_POLICY = {
  ttlMinutes: 10,
  resendSeconds: 60,
  maxVerificationAttempts: 5,
  maxIssuesPerHour: 5,
} as const;
export type LoginContext = { id: string; label: string; role: string };
export type ContextOutcome =
  | { kind: "khong-co-quyen" }
  | { kind: "vao-thang"; context: LoginContext }
  | { kind: "chon-ngu-canh"; contexts: LoginContext[] };
export function resolveLoginContexts(contexts: LoginContext[]): ContextOutcome {
  if (contexts.length === 0) return { kind: "khong-co-quyen" };
  if (contexts.length === 1) return { kind: "vao-thang", context: contexts[0] };
  return { kind: "chon-ngu-canh", contexts };
}
export function isSyntacticallyValidEmail(value: string) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value.trim());
}
