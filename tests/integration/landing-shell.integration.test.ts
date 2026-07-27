import { describe, expect, it } from "vitest";
import {
  landingStates,
  roleOptions,
} from "../../apps/web/src/ui/foundation/landing-model";

describe("landing shell contract", () => {
  it("keeps the role chooser independent from provider state", () => {
    expect(roleOptions.find((role) => role.id === "nhom")?.href).toBe(
      "/dang-nhap",
    );
    expect(roleOptions.find((role) => role.id === "chuyen-mon")?.href).toBe(
      "/dang-nhap",
    );
    expect(roleOptions.find((role) => role.id === "quan-tri")?.href).toBe(
      "/quan-tri/dang-nhap",
    );
    expect(landingStates.hetHanHoacGiamCap.description).toContain(
      "đăng nhập lại",
    );
  });
});
