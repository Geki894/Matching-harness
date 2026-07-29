import { spawn } from "node:child_process";
import { resolve } from "node:path";

const child = spawn(
  process.execPath,
  [resolve("node_modules/next/dist/bin/next"), "dev", "--port", "3001"],
  {
    cwd: resolve("apps/web"),
    env: {
      ...process.env,
      NEXT_DIST_DIR: ".next-e2e",
    },
    stdio: "inherit",
  },
);

child.on("exit", (code) => process.exit(code ?? 1));
for (const signal of ["SIGINT", "SIGTERM"]) {
  process.on(signal, () => child.kill(signal));
}
