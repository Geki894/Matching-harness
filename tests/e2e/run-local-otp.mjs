import { spawnSync } from "node:child_process";
import { resolve } from "node:path";

const status = spawnSync("supabase", ["status", "-o", "env"], {
  encoding: "utf8",
});
const values = Object.fromEntries(
  `${String(status.stdout ?? "")}\n${String(status.stderr ?? "")}`
    .split(/\r?\n/)
    .flatMap((line) => {
      const match = line.match(/^([A-Z_]+)="(.*)"$/);
      return match ? [[match[1], match[2]]] : [];
    }),
);

if (!values.API_URL || !values.SERVICE_ROLE_KEY) {
  throw new Error(
    "Supabase local chưa chạy hoặc không trả về server credentials.",
  );
}

const result = spawnSync(
  process.execPath,
  [resolve("node_modules", "playwright", "cli.js"), "test"],
  {
    stdio: "inherit",
    env: {
      ...process.env,
      SUPABASE_URL: values.API_URL,
      SUPABASE_SERVICE_ROLE_KEY: values.SERVICE_ROLE_KEY,
      COURSE_DEMO_OTP_ECHO: "true",
    },
  },
);

if (result.error) throw result.error;
process.exitCode = result.status ?? 1;
