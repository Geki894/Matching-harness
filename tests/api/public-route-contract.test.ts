import { describe, expect, it } from "vitest";
import { roleOptions } from "../../apps/web/src/ui/foundation/landing-model";

describe("public route contract", () => {
  it("does not expose a role-specific dashboard before authentication", () => {
    expect(roleOptions.map((role) => role.href)).toEqual([
      "/dang-nhap/nguoi-dung",
      "/dang-nhap/nguoi-dung",
      "/quan-tri/dang-nhap",
    ]);
  });
});
