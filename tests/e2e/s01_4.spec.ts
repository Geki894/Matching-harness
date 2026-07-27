import { expect, test } from "@playwright/test";

test("S01.4: cổng quản trị giữ nguyên hai yếu tố qua bước Authenticator", async ({
  page,
}) => {
  await page.goto("/quan-tri/dang-nhap");
  await expect(
    page.getByRole("heading", { name: "Xác thực quản trị viên" }),
  ).toBeVisible();

  await page.getByLabel("Email").fill("admin@example.test");
  await page.getByLabel("Mật khẩu").fill("MatKhau123");
  await page.getByRole("button", { name: "Tiếp tục" }).click();

  await expect(
    page.getByRole("heading", { name: "Nhập mã Authenticator" }),
  ).toBeVisible();
  await expect(page.locator('input[name="email"][type="hidden"]')).toHaveValue(
    "admin@example.test",
  );
  await expect(
    page.locator('input[name="password"][type="hidden"]'),
  ).toHaveValue("MatKhau123");
  await expect(page.getByLabel("Mã xác thực")).toBeVisible();
});

test("S01.4: trang quản trị từ chối phiên chưa xác thực", async ({ page }) => {
  await page.goto("/quan-tri");
  await expect(page).toHaveURL(/\/quan-tri\/dang-nhap$/);
});

test("S01.4: kích hoạt hiển thị secret Authenticator trước khi nhận recovery code", async ({
  page,
}) => {
  await page.goto("/quan-tri/kich-hoat");
  await expect(
    page.getByRole("heading", { name: "Thiết lập hai lớp bảo vệ" }),
  ).toBeVisible();
  await expect(page.locator(".totp-secret")).toHaveText(/^[A-Z2-7]{32}$/);
  await expect(page.getByLabel("Mã lời mời")).toBeVisible();
  await expect(page.getByLabel("Mã Authenticator")).toBeVisible();
});
