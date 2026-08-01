import { expect, test } from "@playwright/test";

test("S01.3: trang đăng nhập OTP có trạng thái tiếng Việt an toàn", async ({
  page,
}) => {
  await page.goto("/dang-nhap");
  await expect(
    page.getByRole("heading", { name: "Đăng nhập bằng mã OTP" }),
  ).toBeVisible();
  await page.getByLabel("Email đã đăng ký").fill("khong-hop-le");
  await page.getByRole("button", { name: "Gửi mã OTP" }).click();
  await expect(page.getByRole("status")).toContainText("địa chỉ email hợp lệ");
  await expect(page.getByText("Chọn ngữ cảnh làm việc")).toHaveCount(0);
});

test("S01.3: route làm việc tự xác minh lại opaque session", async ({
  page,
}) => {
  await page.goto("/cong-viec");
  await expect(page).toHaveURL(/\/dang-nhap$/);
  await expect(
    page.getByRole("heading", { name: "Đăng nhập bằng mã OTP" }),
  ).toBeVisible();
});

test("S04.4: lời mời chuyên môn chuyển đúng sang OTP hoàn thiện hồ sơ", async ({
  page,
}) => {
  await page.goto(
    "/dang-nhap?flow=professional&email=mentor.demo@example.test",
  );
  await expect(page.getByLabel("Email đã đăng ký")).toHaveValue(
    "mentor.demo@example.test",
  );
  await expect(
    page.getByRole("heading", { name: "Đăng nhập bằng mã OTP" }),
  ).toBeVisible();
});

test("S04.4: email chưa có vai trò có thể bắt đầu đăng ký Mentor/Nhà đầu tư", async ({
  page,
}) => {
  test.skip(
    process.env.COURSE_DEMO_OTP_ECHO !== "true",
    "requires the local OTP adapter",
  );
  await page.goto("/dang-nhap");
  await page.getByLabel("Email đã đăng ký").fill("leader@fpt.edu.vn");
  await page.getByRole("button", { name: "Gửi mã OTP" }).click();
  const demoCode = await page.getByTestId("demo-otp-code").textContent();
  await page
    .getByLabel("Mã xác thực gồm 6 chữ số")
    .fill((demoCode ?? "").replace(/\D/g, ""));
  await page.getByRole("button", { name: "Xác minh và tiếp tục" }).click();
  await expect(
    page.getByRole("heading", { name: "Đăng ký hồ sơ chuyên môn" }),
  ).toBeVisible();
  await expect(
    page.getByRole("button", { name: "Tôi là Mentor" }),
  ).toBeVisible();
  await expect(
    page.getByRole("button", { name: "Tôi là Nhà đầu tư" }),
  ).toBeVisible();
});
