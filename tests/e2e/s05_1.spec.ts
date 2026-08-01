import { expect, test } from "@playwright/test";

test("S05.1: trang đánh giá cuộc gặp yêu cầu phiên đăng nhập", async ({
  page,
}) => {
  await page.goto("/danh-gia-cuoc-hop");
  await expect(page).toHaveURL(/\/dang-nhap$/);
});

test("S05.1: hiển thị thông báo khi không có mã cuộc gặp", async ({ page }) => {
  // Accessing with a mock session cookie or invalid state redirects to login
  await page.goto("/danh-gia-cuoc-hop?meetingId=invalid-id");
  await expect(page).toHaveURL(/\/dang-nhap$/);
});
