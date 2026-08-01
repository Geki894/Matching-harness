import { afterEach, describe, expect, it } from "vitest";

const secret = "ABCDEFGHIJKLMNOPQRSTUVWX234567";
const key = Buffer.alloc(32, 7).toString("base64");

describe("mã hóa TOTP phía server", () => {
  afterEach(() => delete process.env.TOTP_ENCRYPTION_KEY);

  it("mã hóa AES-GCM không lưu plaintext và phát hiện ciphertext bị sửa", async () => {
    process.env.TOTP_ENCRYPTION_KEY = key;
    const { decryptTotpSecret, encryptTotpSecret } =
      await import("../../apps/web/src/modules/identity/infrastructure/s01_4/totp-secret-crypto");
    const encrypted = encryptTotpSecret(secret);
    expect(encrypted).not.toContain(secret);
    expect(decryptTotpSecret(encrypted)).toBe(secret);
    expect(() =>
      decryptTotpSecret(
        encrypted.replace(/^[a-zA-Z0-9]/, (c) => (c === "A" ? "B" : "A")),
      ),
    ).toThrow();
  });

  it("từ chối khi khóa server không có hoặc sai độ dài", async () => {
    const { encryptTotpSecret } =
      await import("../../apps/web/src/modules/identity/infrastructure/s01_4/totp-secret-crypto");
    expect(() => encryptTotpSecret(secret)).toThrow(
      "TOTP_ENCRYPTION_KEY_NOT_CONFIGURED",
    );
    process.env.TOTP_ENCRYPTION_KEY = "too-short";
    expect(() => encryptTotpSecret(secret)).toThrow(
      "TOTP_ENCRYPTION_KEY_INVALID",
    );
  });
});
