import { describe, expect, it } from "vitest";
import {
  createTotpCode,
  generateTotpSecret,
  isValidTotpCode,
} from "../../apps/web/src/modules/identity/application/s01_4/totp";

describe("TOTP cho quản trị viên", () => {
  it("tạo secret Base32 và xác minh mã RFC-compatible trong cửa sổ thời gian", () => {
    const secret = generateTotpSecret();
    const timestamp = 1_700_000_000_000;
    const code = createTotpCode(secret, timestamp);

    expect(secret).toMatch(/^[A-Z2-7]{32}$/);
    expect(isValidTotpCode(secret, code, timestamp)).toBe(true);
    expect(createTotpCode(secret, timestamp)).toHaveLength(6);
  });
});
