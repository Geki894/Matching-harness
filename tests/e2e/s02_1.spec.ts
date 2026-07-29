import { expect, test } from "@playwright/test";

test("S02.1: lịch và quỹ phòng hiển thị dữ liệu vận hành khi fixture local sẵn sàng", async ({
  page,
}) => {
  await page.goto("/lich-phong");
  await expect(page.locator(".schedule-matrix")).toBeVisible();
  await expect(page.locator(".schedule-cell")).toHaveCount(24);
  await expect(page.locator(".room-card")).toHaveCount(3);
});
