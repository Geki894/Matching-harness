import { expect, test } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

test("S01.1-AC2: landing desktop có CTA, landmark và role chooser bằng tiếng Việt", async ({
  page,
}) => {
  await page.goto("/");
  await expect(
    page.getByText("Môi trường demo học phần · Dữ liệu mô phỏng"),
  ).toBeVisible();
  await expect(
    page.getByRole("heading", {
      level: 1,
      name: "Đưa dự án đến đúng người có thể giúp nó tiến xa",
    }),
  ).toBeVisible();
  await expect(
    page.getByRole("navigation", { name: "Điều hướng trang chủ" }),
  ).toBeVisible();
  await page.getByRole("link", { name: "Đăng nhập" }).first().click();
  await expect(
    page.getByRole("heading", {
      name: "Bạn đang tham gia Mentor Booking với vai trò nào?",
    }),
  ).toBeInViewport();
  await expect(page.locator("html")).toHaveAttribute("lang", "vi");

  const accessibility = await new AxeBuilder({ page }).analyze();
  expect(
    accessibility.violations.filter((violation) =>
      ["critical", "serious"].includes(violation.impact ?? ""),
    ),
  ).toEqual([]);
});

test("S01.1-AC2: runtime failure và trạng thái lỗi có fallback rõ ràng", async ({
  page,
}) => {
  await page.addInitScript(() => {
    window.__MENTOR_BOOKING_FORCE_HERO_FAILURE__ = true;
  });
  await page.goto("/?trang-thai=loi");
  await expect(page.getByTestId("hero-network")).toHaveAttribute(
    "data-motion",
    "static",
  );
  await expect(page.getByTestId("hero-network")).toHaveAttribute(
    "data-fallback",
    "hero-failure",
  );
  await expect(page.locator("aside[role='alert']")).toContainText(
    "Không thể tải dữ liệu",
  );
  await expect(
    page.getByRole("button", { name: "Mô phỏng tạm dừng do lỗi hiển thị" }),
  ).toBeDisabled();
});

test("S01.1-AC2: five Vietnamese state fixtures expose an announced notice", async ({
  page,
}) => {
  const states = [
    "dangTai",
    "trong",
    "loi",
    "khongCoQuyen",
    "hetHanHoacGiamCap",
  ];
  for (const state of states) {
    await page.goto(`/?trang-thai=${state}`);
    await expect(page.locator(".state-notice")).toBeVisible();
    await expect(page.locator(".state-notice")).toHaveText(/.+/);
  }
});

test("S01.1-AC2: các lối vào vai trò không dẫn đến route 404", async ({
  page,
}) => {
  await page.goto("/");
  await page.locator('a.role-card[href="/dang-nhap"]').first().click();
  await expect(page).toHaveURL(/\/dang-nhap$/);
  await expect(page.getByRole("heading")).toContainText("OTP");

  await page.goto("/#chon-loi-vao");
  await page.locator('a.role-card[href="/quan-tri/dang-nhap"]').click();
  await expect(page).toHaveURL(/\/quan-tri\/dang-nhap$/);
});

test("S01.1-AC2: keyboard focus and 200% zoom keep the desktop journey usable", async ({
  page,
}) => {
  await page.goto("/");
  await page.keyboard.press("Tab");
  await expect(
    page.getByRole("link", { name: /Mentor Booking/ }),
  ).toBeFocused();
  await page.keyboard.press("Tab");
  await expect(page.getByRole("link", { name: "Vấn đề" })).toBeFocused();
  await expect(page.locator(":focus")).toHaveCSS("outline-style", "solid");
  // 200% browser zoom on a 1366px canvas yields an effective 683px CSS viewport.
  await page.setViewportSize({ width: 683, height: 384 });
  const width = await page.evaluate(() => ({
    scrollWidth: document.documentElement.scrollWidth,
    viewportWidth: window.innerWidth,
  }));
  expect(width.scrollWidth).toBeLessThanOrEqual(width.viewportWidth);
});

test.describe("S01.1-AC2: reduced motion", () => {
  test("renders static hero and keeps the page within the desktop canvas", async ({
    page,
  }) => {
    await page.emulateMedia({ reducedMotion: "reduce" });
    await page.goto("/");
    await expect(page.getByTestId("hero-network")).toHaveAttribute(
      "data-motion",
      "static",
    );
    const width = await page.evaluate(() => ({
      scrollWidth: document.documentElement.scrollWidth,
      viewportWidth: window.innerWidth,
    }));
    expect(width.scrollWidth).toBeLessThanOrEqual(width.viewportWidth);
  });
});
