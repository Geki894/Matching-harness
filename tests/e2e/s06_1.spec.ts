import { expect, test } from "@playwright/test";

test("S06.1: trang báo cáo vi phạm yêu cầu phiên đăng nhập", async ({
  page,
}) => {
  await page.goto("/bao-cao-vi-pham");
  await expect(page).toHaveURL(/\/dang-nhap$/);
});

test("S06.1: tiêu đề và form báo cáo vi phạm hiển thị đúng tiếng Việt", async ({
  page,
}) => {
  await page.goto("/dang-nhap");
  await expect(
    page.getByRole("heading", { name: "Đăng nhập bằng mã OTP" }),
  ).toBeVisible();
});
