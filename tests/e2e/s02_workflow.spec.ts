import { expect, test } from "@playwright/test";

test("Epic 2: route công việc yêu cầu opaque session hợp lệ", async ({
  page,
}) => {
  await page.goto("/cong-viec");
  await expect(page).toHaveURL(/\/dang-nhap$/);
});

test("Epic 2: Leader lưu đề tài rồi đi đến bước chọn khung giờ", async ({
  page,
}) => {
  test.skip(
    process.env.COURSE_DEMO_OTP_ECHO !== "true",
    "requires the local OTP adapter and seeded demo group",
  );

  await page.goto("/dang-nhap");
  await page.locator("#email").fill("leader.demo@mentor-booking.test");
  await page.locator('form button[type="submit"]').click();
  const demoCode = await page.getByTestId("demo-otp-code").textContent();
  await page.locator("#otp").fill((demoCode ?? "").replace(/\D/g, ""));
  await page.locator('form.otp-verify button[type="submit"]').click();
  await expect(page).toHaveURL(/\/cong-viec$/);

  await expect(
    page.getByRole("heading", { name: "Khai báo đề tài" }),
  ).toBeVisible();
  await page.getByRole("button", { name: "Lưu đề tài" }).click();
  await expect(page.getByRole("status")).toContainText("Đã lưu đề tài");
  await page.getByRole("button", { name: "Tiếp tục" }).click();
  await expect(
    page.getByRole("heading", { name: "Chọn khung giờ" }),
  ).toBeVisible();
  await page.locator('input[name="slotOccurrences"]').first().check();
  await page.getByRole("button", { name: "Lưu khung giờ và xếp hạng" }).click();
  await expect(
    page.getByText("Đã lưu khung giờ và xếp hạng người phù hợp."),
  ).toBeVisible();
  await page.getByRole("button", { name: "Tiếp tục" }).click();
  await expect(
    page.getByRole("heading", { name: "Chọn người phù hợp" }),
  ).toBeVisible();
  await page.locator('input[name="person"]').first().check();
  await page.getByRole("button", { name: "Tiếp tục" }).click();
  await page.locator('input[name="proposalAcknowledged"]').check();
  await page.getByRole("button", { name: "Gửi lời mời" }).click();
  await expect(
    page.getByText(
      "Đã tạo lời mời nội bộ nhưng chưa gửi email thật vì egress demo hoặc allowlist không cho phép người nhận này. Deadline 36 giờ chưa bắt đầu.",
    ),
  ).toBeVisible();
});

test("Epic 2: Mentor được dẫn đến hộp lời mời riêng", async ({ page }) => {
  test.skip(
    process.env.COURSE_DEMO_OTP_ECHO !== "true",
    "requires the local OTP adapter and seeded demo mentor",
  );
  await page.goto("/dang-nhap");
  await page.locator("#email").fill("mentor.demo@mentor-booking.test");
  await page.locator('form button[type="submit"]').click();
  const code = await page.getByTestId("demo-otp-code").textContent();
  await page.locator("#otp").fill((code ?? "").replace(/\D/g, ""));
  await page.locator('form.otp-verify button[type="submit"]').click();
  await expect(page).toHaveURL(/\/loi-moi$/);
  await expect(
    page.getByRole("heading", { name: "Lời mời đang chờ phản hồi" }),
  ).toBeVisible();
});
