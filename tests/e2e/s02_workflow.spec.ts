import { expect, test } from "@playwright/test";

test("Epic 2: nhóm tạo yêu cầu ghép từ đề tài đến lời mời", async ({
  page,
}) => {
  await page.goto("/cong-viec");
  await expect(
    page.getByRole("heading", { name: "Khai báo đề tài" }),
  ).toBeVisible();
  await page.getByRole("button", { name: "Tiếp tục" }).click();
  await expect(
    page.getByRole("heading", { name: "Chọn khung giờ" }),
  ).toBeVisible();
  await page.getByLabel("Thứ Hai · Ca 3").check();
  await page.getByRole("button", { name: "Tiếp tục" }).click();
  await expect(
    page.getByRole("heading", { name: "Chọn người phù hợp" }),
  ).toBeVisible();
  await page.getByLabel(/TS. Nguyễn Hải An/).check();
  await page.getByRole("button", { name: "Tiếp tục" }).click();
  await page.getByRole("button", { name: "Gửi lời mời" }).click();
  await expect(
    page.getByRole("heading", { name: "Đã tạo lời mời" }),
  ).toBeVisible();
});
