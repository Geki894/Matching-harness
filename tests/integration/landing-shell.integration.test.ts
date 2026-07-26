import { describe, expect, it } from "vitest";
import {
  landingStates,
  roleOptions,
} from "../../apps/web/src/ui/foundation/landing-model";

describe("landing shell contract", () => {
  it("keeps the role chooser independent from provider state", () => {
    expect(roleOptions.every((role) => role.href.startsWith("/"))).toBe(true);
    expect(landingStates.hetHanHoacGiamCap.description).toContain(
      "đăng nhập lại",
    );
  });
});
