import { expect, test } from "@playwright/test";
import AxeBuilder from "@axe-core/playwright";

test("S01.1-AC2: landing desktop có CTA, landmark và role chooser bằng tiếng Việt", async ({
  page,
}) => {
  await page.goto("/");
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
  await page.goto("/?hero=tinh&trang-thai=loi");
  await expect(page.getByTestId("hero-network")).toHaveAttribute(
    "data-motion",
    "static",
  );
  await expect(page.locator("aside[role='alert']")).toContainText(
    "Không thể tải dữ liệu",
  );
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
