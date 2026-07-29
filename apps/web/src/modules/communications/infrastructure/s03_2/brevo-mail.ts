import "server-only";

type Environment = Record<string, string | undefined>;

export type BrevoMailOutcome =
  | "ACCEPTED"
  | "DISARMED"
  | "RECIPIENT_NOT_ALLOWED"
  | "NOT_CONFIGURED"
  | "REJECTED";

export type BrevoMailResult = {
  outcome: BrevoMailOutcome;
  receipt?: string;
  status?: number;
};

type FetchLike = typeof fetch;

function normalizeEmail(value: string) {
  return value.trim().toLowerCase();
}

export function readBrevoDemoConfiguration(
  environment: Environment = process.env,
) {
  const allowlist = new Set(
    (environment.BREVO_DEMO_RECIPIENT_ALLOWLIST ?? "")
      .split(",")
      .map(normalizeEmail)
      .filter((email) => /^\S+@\S+\.\S+$/.test(email)),
  );
  return {
    armed: environment.BREVO_LIVE_EGRESS_ENABLED === "true",
    apiKey: environment.BREVO_API_KEY,
    senderEmail: environment.BREVO_SENDER_EMAIL
      ? normalizeEmail(environment.BREVO_SENDER_EMAIL)
      : undefined,
    senderName: environment.BREVO_SENDER_NAME?.trim() || "Mentor Booking Demo",
    allowlist,
  };
}

export async function sendBrevoDemoEmail(
  input: {
    recipient: string;
    subject: string;
    htmlContent: string;
    textContent: string;
  },
  dependencies: { environment?: Environment; fetch?: FetchLike } = {},
): Promise<BrevoMailResult> {
  const config = readBrevoDemoConfiguration(dependencies.environment);
  const recipient = normalizeEmail(input.recipient);

  if (!config.armed) return { outcome: "DISARMED" };
  if (!config.allowlist.has(recipient))
    return { outcome: "RECIPIENT_NOT_ALLOWED" };
  if (!config.apiKey || !config.senderEmail)
    return { outcome: "NOT_CONFIGURED" };

  const response = await (dependencies.fetch ?? fetch)(
    "https://api.brevo.com/v3/smtp/email",
    {
      method: "POST",
      headers: {
        accept: "application/json",
        "api-key": config.apiKey,
        "content-type": "application/json",
      },
      body: JSON.stringify({
        sender: { email: config.senderEmail, name: config.senderName },
        to: [{ email: recipient }],
        subject: input.subject,
        htmlContent: input.htmlContent,
        textContent: input.textContent,
        tags: ["mentor-booking-demo", "gate-mail-01"],
      }),
      cache: "no-store",
    },
  );

  if (!response.ok) return { outcome: "REJECTED", status: response.status };
  const body = (await response.json()) as { messageId?: string };
  return { outcome: "ACCEPTED", receipt: body.messageId };
}

export async function runBrevoDemoSmoke(
  dependencies: { environment?: Environment; fetch?: FetchLike } = {},
) {
  const config = readBrevoDemoConfiguration(dependencies.environment);
  const recipient = [...config.allowlist][0];
  if (!recipient) return { outcome: "NOT_CONFIGURED" as const };
  return sendBrevoDemoEmail(
    {
      recipient,
      subject: "Mentor Booking · Kiểm tra gửi email demo",
      textContent:
        "Đây là email kiểm tra từ Mentor Booking. Không có lịch họp hoặc dữ liệu dự án nào được tạo.",
      htmlContent:
        "<p>Đây là email kiểm tra từ <strong>Mentor Booking</strong>.</p><p>Không có lịch họp hoặc dữ liệu dự án nào được tạo.</p>",
    },
    dependencies,
  );
}
