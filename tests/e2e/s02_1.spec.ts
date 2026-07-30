import { expect, test } from "@playwright/test";

test("S02.1: lịch và quỹ phòng hiển thị dữ liệu vận hành hoặc trạng thái cấu hình rõ ràng", async ({
  page,
}) => {
  await page.goto("/lich-phong");
  const matrix = page.locator(".schedule-matrix");
  if (await matrix.count()) {
    await expect(matrix).toBeVisible();
    await expect(page.locator(".schedule-cell")).toHaveCount(24);
    await expect(page.locator(".room-card")).toHaveCount(3);
    return;
  }

  await expect(page.locator(".schedule-empty")).toBeVisible();
  await expect(
    page.getByRole("heading", { name: "Chưa thể tải lịch" }),
  ).toBeVisible();
});
