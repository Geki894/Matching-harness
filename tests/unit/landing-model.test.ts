import { describe, expect, it } from "vitest";
import {
  isLandingStateKey,
  landingStates,
  roleOptions,
} from "../../apps/web/src/ui/foundation/landing-model";

describe("landing design foundation", () => {
  it("exposes three role-aware entry points", () => {
    expect(roleOptions).toHaveLength(3);
    expect(roleOptions.map((role) => role.id)).toEqual([
      "nhom",
      "chuyen-mon",
      "quan-tri",
    ]);
  });

  it("keeps every required Vietnamese UI state explicit", () => {
    expect(Object.keys(landingStates)).toEqual([
      "dangTai",
      "trong",
      "loi",
      "khongCoQuyen",
      "hetHanHoacGiamCap",
    ]);
    expect(isLandingStateKey("loi")).toBe(true);
    expect(isLandingStateKey("provider_raw_error")).toBe(false);
    expect(isLandingStateKey("constructor")).toBe(false);
    expect(isLandingStateKey("toString")).toBe(false);
    expect(isLandingStateKey("__proto__")).toBe(false);
  });
});
