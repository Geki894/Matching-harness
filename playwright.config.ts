import { defineConfig, devices } from "@playwright/test";

const localOtpDemo = process.env.COURSE_DEMO_OTP_ECHO === "true";
const port = localOtpDemo ? 3001 : 3000;

export default defineConfig({
  testDir: "./tests/e2e",
  fullyParallel: true,
  workers: 2,
  forbidOnly: Boolean(process.env.CI),
  retries: process.env.CI ? 2 : 0,
  reporter: process.env.CI ? [["github"], ["html", { open: "never" }]] : "list",
  use: {
    baseURL: `http://127.0.0.1:${port}`,
    trace: "on-first-retry",
    screenshot: "only-on-failure",
  },
  projects: [
    {
      name: "chromium-desktop",
      use: {
        ...devices["Desktop Chrome"],
        viewport: { width: 1366, height: 768 },
      },
    },
  ],
  webServer: {
    command: localOtpDemo
      ? "node tests/e2e/start-local-otp-server.mjs"
      : "npm run dev",
    url: `http://127.0.0.1:${port}`,
    reuseExistingServer: !process.env.CI && !localOtpDemo,
    timeout: 120_000,
  },
});
