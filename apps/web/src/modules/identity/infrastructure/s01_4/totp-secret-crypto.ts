import { createCipheriv, createDecipheriv, randomBytes } from "node:crypto";

const algorithm = "aes-256-gcm";

function key() {
  const raw = process.env.TOTP_ENCRYPTION_KEY;
  if (!raw) throw new Error("TOTP_ENCRYPTION_KEY_NOT_CONFIGURED");
  const value = Buffer.from(raw, "base64");
  if (value.length !== 32) throw new Error("TOTP_ENCRYPTION_KEY_INVALID");
  return value;
}

export function encryptTotpSecret(secret: string) {
  const iv = randomBytes(12);
  const cipher = createCipheriv(algorithm, key(), iv);
  const ciphertext = Buffer.concat([
    cipher.update(secret, "utf8"),
    cipher.final(),
  ]);
  const tag = cipher.getAuthTag();
  return Buffer.concat([iv, tag, ciphertext]).toString("base64url");
}

export function decryptTotpSecret(ciphertext: string) {
  const payload = Buffer.from(ciphertext, "base64url");
  if (payload.length < 29) throw new Error("TOTP_CIPHERTEXT_INVALID");
  const decipher = createDecipheriv(algorithm, key(), payload.subarray(0, 12));
  decipher.setAuthTag(payload.subarray(12, 28));
  return Buffer.concat([
    decipher.update(payload.subarray(28)),
    decipher.final(),
  ]).toString("utf8");
}
