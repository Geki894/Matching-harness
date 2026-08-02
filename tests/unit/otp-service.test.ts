import { describe, expect, it } from "vitest";
import {
  isSyntacticallyValidEmail,
  OTP_POLICY,
  resolveLoginContexts,
} from "../../apps/web/src/modules/identity/application/s01_3/otp-service";

describe("S01.3 OTP policy", () => {
  it("keeps the approved TTL, resend and attempt limits", () => {
    expect(OTP_POLICY).toMatchObject({
      ttlMinutes: 10,
      resendSeconds: 60,
      maxVerificationAttempts: 5,
      maxIssuesPerHour: 5,
    });
  });
  it("resolves zero, one and many contexts without inferring a role", () => {
    expect(resolveLoginContexts([]).kind).toBe("khong-co-quyen");
    expect(
      resolveLoginContexts([{ id: "1", label: "Nhóm A", role: "GROUP_LEADER" }]).kind,
    ).toBe("vao-thang");
    expect(
      resolveLoginContexts([
        { id: "1", label: "Nhóm A", role: "GROUP_LEADER" },
        { id: "2", label: "Mentor", role: "MENTOR" },
      ]).kind,
    ).toBe("chon-ngu-canh");
  });
  it("validates email syntax before a provider call", () => {
    expect(isSyntacticallyValidEmail("leader@fpt.edu.vn")).toBe(true);
    expect(isSyntacticallyValidEmail("not-an-email")).toBe(false);
  });
});
