import { spawnSync } from "node:child_process";

const result = spawnSync(
  process.execPath,
  ["tests/architecture/client-secret-scan.mjs", "--source-only"],
  {
    cwd: new URL("../..", import.meta.url),
    env: {
      ...process.env,
      MENTOR_BOOKING_CLIENT_SCAN_PROBE: 'import "@supabase/supabase-js";',
    },
    encoding: "utf8",
  },
);

if (result.status === 0)
  throw new Error(
    "Forbidden client import probe unexpectedly passed the client-bundle gate.",
  );
if (!result.stderr.includes("injected client probe"))
  throw new Error(
    "Forbidden client import probe did not fail for the expected reason.",
  );
console.log("Forbidden client import negative probe failed as required.");
