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
  const demoCode = await page.getByTestId("demo-otp-code").textContent();
  await page.getByLabel("Mã xác thực gồm 6 chữ số").fill((demoCode ?? "").replace(/\D/g, ""));
  await page.getByRole("button", { name: "Xác minh và tiếp tục" }).click();
  await expect(page.getByRole("status")).toContainText("Email đã được xác minh");
});

test("S01.3: context selector khong suy dien quyen", async ({ page }) => {
  await page.goto("/dang-nhap?nguCanh=0");
  await expect(page.getByText("Chưa có ngữ cảnh làm việc")).toBeVisible();
  await page.goto("/dang-nhap?nguCanh=2");
  await expect(page.getByText("Chọn ngữ cảnh làm việc")).toBeVisible();
  await expect(
    page.getByRole("button", { name: /Nhóm khởi nghiệp A/ }),
  ).toBeVisible();
  await expect(
    page.getByRole("button", { name: /Mentor công nghệ/ }),
  ).toBeVisible();
});
