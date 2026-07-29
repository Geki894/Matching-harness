import { expect, test } from "@playwright/test";

test("S04.1: cổng import roster yêu cầu phiên quản trị", async ({ page }) => {
  await page.goto("/quan-tri/nhap-du-lieu");
  await expect(page).toHaveURL(/\/quan-tri\/dang-nhap$/);
});

test("S04.1: template CSV và XLSX tải được", async ({ page }) => {
  const csv = await page.request.get("/quan-tri/nhap-du-lieu/template.csv");
  const xlsx = await page.request.get("/quan-tri/nhap-du-lieu/template.xlsx");
  expect(csv.ok()).toBeTruthy();
  expect(await csv.text()).toContain("group_code");
  expect(xlsx.ok()).toBeTruthy();
  expect((await xlsx.body()).subarray(0, 2).toString()).toBe("PK");
});
