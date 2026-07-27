import { createHmac, randomBytes } from "node:crypto";

const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
const periodSeconds = 30;

function decodeBase32(secret: string) {
  const normalized = secret.toUpperCase().replace(/[^A-Z2-7]/g, "");
  let bits = "";
  for (const character of normalized) {
    const index = alphabet.indexOf(character);
    if (index === -1) throw new Error("INVALID_TOTP_SECRET");
    bits += index.toString(2).padStart(5, "0");
  }

  const bytes: number[] = [];
  for (let offset = 0; offset + 8 <= bits.length; offset += 8) {
    bytes.push(Number.parseInt(bits.slice(offset, offset + 8), 2));
  }
  return Buffer.from(bytes);
}

function encodeBase32(bytes: Buffer) {
  let bits = "";
  for (const byte of bytes) bits += byte.toString(2).padStart(8, "0");

  let result = "";
  for (let offset = 0; offset < bits.length; offset += 5) {
    const value = bits.slice(offset, offset + 5);
    result += alphabet[Number.parseInt(value.padEnd(5, "0"), 2)];
  }
  return result;
}

export function generateTotpSecret() {
  return encodeBase32(randomBytes(20));
}

export function createTotpCode(secret: string, timestamp = Date.now()) {
  const counter = Math.floor(timestamp / 1000 / periodSeconds);
  const counterBuffer = Buffer.alloc(8);
  counterBuffer.writeBigUInt64BE(BigInt(counter));
  const digest = createHmac("sha1", decodeBase32(secret))
    .update(counterBuffer)
    .digest();
  const offset = digest[digest.length - 1] & 0x0f;
  const binary =
    ((digest[offset] & 0x7f) << 24) |
    (digest[offset + 1] << 16) |
    (digest[offset + 2] << 8) |
    digest[offset + 3];
  return String(binary % 1_000_000).padStart(6, "0");
}

export function isValidTotpCode(
  secret: string,
  candidate: string,
  timestamp = Date.now(),
) {
  if (!/^\d{6}$/.test(candidate)) return false;
  return [-1, 0, 1].some(
    (step) =>
      createTotpCode(secret, timestamp + step * periodSeconds * 1000) ===
      candidate,
  );
}
