import { expect, test } from "@playwright/test";

test("S01.3: trang đăng nhập OTP hiển thị luồng xác minh tiếng Việt", async ({
  page,
}) => {
  await page.goto("/dang-nhap");
  await expect(
    page.getByRole("heading", { name: "Đăng nhập bằng mã OTP" }),
  ).toBeVisible();
  await page.getByLabel("Email đã đăng ký").fill("khong-hop-le");
  await page.getByRole("button", { name: "Gửi mã OTP" }).click();
  await expect(page.getByRole("status")).toContainText("địa chỉ email hợp lệ");
  await page.getByLabel("Email đã đăng ký").fill("leader@fpt.edu.vn");
  await page.getByRole("button", { name: "Gửi mã OTP" }).click();
  await expect(page.getByLabel("Mã xác thực gồm 6 chữ số")).toBeVisible();
});
