import { expect, test } from "@playwright/test";

test("S04.3: người được chọn thấy form xác nhận chuyển nhóm trưởng", async ({
  page,
}) => {
  await page.goto(
    "/nhan-chuyen-nhom?transfer=00000000-0000-0000-0000-000000000001",
  );
  await expect(
    page.getByRole("heading", { name: "Xác nhận nhận quyền đại diện" }),
  ).toBeVisible();
  await expect(page.getByLabel("Email")).toBeVisible();
  await expect(page.getByLabel("Mã OTP")).toBeVisible();
});
