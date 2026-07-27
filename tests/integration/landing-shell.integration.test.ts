import { describe, expect, it } from "vitest";
import {
  landingStates,
  roleOptions,
} from "../../apps/web/src/ui/foundation/landing-model";

describe("landing shell contract", () => {
  it("keeps the role chooser independent from provider state", () => {
    expect(
      roleOptions
        .filter((role) => role.href)
        .every((role) => role.href === "/dang-nhap"),
    ).toBe(true);
    expect(roleOptions.find((role) => role.id === "quan-tri")?.href).toBeNull();
    expect(landingStates.hetHanHoacGiamCap.description).toContain(
      "đăng nhập lại",
    );
  });
});
