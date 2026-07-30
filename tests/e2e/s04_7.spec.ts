import { expect, test } from "@playwright/test";

test("S04.7: cổng import chuyên gia yêu cầu phiên quản trị", async ({
  page,
}) => {
  await page.goto("/quan-tri/nhap-chuyen-gia");
  await expect(page).toHaveURL(/\/quan-tri\/dang-nhap$/);
});

test("S04.7: template preapproval chuyên gia tải được", async ({ request }) => {
  const response = await request.get("/quan-tri/nhap-chuyen-gia/template.csv");
  expect(response.ok()).toBeTruthy();
  await expect(await response.text()).toContain("email,role,display_name");
});

test("S04.7: template XLSX chuyên gia tải được", async ({ request }) => {
  const response = await request.get("/quan-tri/nhap-chuyen-gia/template.xlsx");
  expect(response.ok()).toBeTruthy();
  expect(response.headers()["content-type"]).toContain("spreadsheetml.sheet");
});
