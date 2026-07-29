import { spawnSync } from "node:child_process";
import { resolve } from "node:path";

if (process.argv[2] !== "--reset-local") {
  throw new Error(
    "Script nÃ y xÃ³a toÃ n bá»™ dá»¯ liá»‡u Supabase local. Chá»‰ cháº¡y khi cÃ³ Ã½ thá»©c báº±ng `node tests/e2e/run-local-otp.mjs --reset-local [test-file]`.",
  );
}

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

const reset = spawnSync("supabase", ["db", "reset", "--local"], {
  stdio: "inherit",
});
if (reset.error || reset.status !== 0) {
  throw new Error(
    "Không thể reset Supabase local disposable trước khi chạy E2E.",
  );
}

const seedResponse = await fetch(
  `${values.API_URL.replace(/\/$/, "")}/rest/v1/rpc/seed_matching_demo_actors`,
  {
    method: "POST",
    headers: {
      apikey: values.SERVICE_ROLE_KEY,
      Authorization: `Bearer ${values.SERVICE_ROLE_KEY}`,
      "Content-Type": "application/json",
    },
    body: "{}",
  },
);
if (!seedResponse.ok) throw new Error("Không thể seed fixture Epic 2 local.");

const result = spawnSync(
  process.execPath,
  [
    resolve("node_modules", "playwright", "cli.js"),
    "test",
    ...process.argv.slice(3),
  ],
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
const cleanup = spawnSync("supabase", ["db", "reset", "--local"], {
  stdio: "inherit",
});
if (cleanup.error || cleanup.status !== 0) {
  throw new Error("Không thể dọn Supabase local disposable sau khi chạy E2E.");
}
process.exitCode = result.status ?? 1;
