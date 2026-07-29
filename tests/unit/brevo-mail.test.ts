import { describe, expect, it, vi } from "vitest";
vi.mock("server-only", () => ({}));
import {
  runBrevoDemoSmoke,
  sendBrevoDemoEmail,
} from "../../apps/web/src/modules/communications/infrastructure/s03_2/brevo-mail";

const baseEnvironment = {
  BREVO_API_KEY: "test-key",
  BREVO_SENDER_EMAIL: "sender@example.test",
  BREVO_SENDER_NAME: "Mentor Booking Demo",
  BREVO_DEMO_RECIPIENT_ALLOWLIST: "allowed@example.test",
};

describe("Brevo demo egress", () => {
  it("không gọi Brevo khi live egress chưa được bật", async () => {
    const request = vi.fn();
    const result = await runBrevoDemoSmoke({
      environment: { ...baseEnvironment, BREVO_LIVE_EGRESS_ENABLED: "false" },
      fetch: request as unknown as typeof fetch,
    });
    expect(result.outcome).toBe("DISARMED");
    expect(request).not.toHaveBeenCalled();
  });

  it("chặn người nhận ngoài allowlist trước khi gọi Brevo", async () => {
    const request = vi.fn();
    const result = await sendBrevoDemoEmail(
      {
        recipient: "outside@example.test",
        subject: "Kiểm tra",
        textContent: "Nội dung",
        htmlContent: "<p>Nội dung</p>",
      },
      {
        environment: { ...baseEnvironment, BREVO_LIVE_EGRESS_ENABLED: "true" },
        fetch: request as unknown as typeof fetch,
      },
    );
    expect(result.outcome).toBe("RECIPIENT_NOT_ALLOWED");
    expect(request).not.toHaveBeenCalled();
  });

  it("gửi payload tiếng Việt chỉ khi egress được bật và người nhận hợp lệ", async () => {
    const request = vi
      .fn()
      .mockResolvedValue(
        new Response(JSON.stringify({ messageId: "brevo-demo-001" }), {
          status: 201,
        }),
      );
    const result = await runBrevoDemoSmoke({
      environment: { ...baseEnvironment, BREVO_LIVE_EGRESS_ENABLED: "true" },
      fetch: request as unknown as typeof fetch,
    });
    expect(result).toEqual({ outcome: "ACCEPTED", receipt: "brevo-demo-001" });
    expect(request).toHaveBeenCalledWith(
      "https://api.brevo.com/v3/smtp/email",
      expect.objectContaining({ method: "POST" }),
    );
  });
});
