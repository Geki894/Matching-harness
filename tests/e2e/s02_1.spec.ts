import { expect, test } from "@playwright/test";

test("S02.1: màn lịch và quỹ phòng hiển thị trạng thái vận hành tiếng Việt", async ({
  page,
}) => {
  await page.goto("/lich-phong");
  await expect(
    page.getByRole("heading", { name: "Khung giờ và quỹ phòng" }),
  ).toBeVisible();
  await expect(page.getByText(/Ma trận 4 × 6 theo giờ Việt Nam/)).toBeVisible();
  await expect(
    page.getByRole("heading", { name: "Chưa thể tải lịch" }),
  ).toBeVisible();
});
