import { spawnSync } from "node:child_process";
import { mkdir, rm, writeFile } from "node:fs/promises";
import path from "node:path";

const root = path.resolve(import.meta.dirname, "../..");
const fixtureDirectory = path.join(
  root,
  "apps",
  "web",
  "app",
  "(public)",
  "__security-fixture",
);

await mkdir(fixtureDirectory, { recursive: true });
await writeFile(
  path.join(fixtureDirectory, "forbidden-helper.ts"),
  'export const fixtureSecret = "SUPABASE_SERVICE_ROLE_KEY";\n',
);
await writeFile(
  path.join(fixtureDirectory, "client-fixture.tsx"),
  '"use client";\nimport { fixtureSecret } from "./forbidden-helper";\nexport function ClientFixture() { return <span>{fixtureSecret}</span>; }\n',
);
await writeFile(
  path.join(fixtureDirectory, "page.tsx"),
  'import { ClientFixture } from "./client-fixture";\nexport default function SecurityFixturePage() { return <ClientFixture />; }\n',
);

try {
  const result = spawnSync(
    process.execPath,
    [
      process.env.npm_execpath,
      "run",
      "build",
    ],
    { cwd: root, encoding: "utf8" },
  );
  const output = `${result.stdout}\n${result.stderr}`;
  if (result.status === 0)
    throw new Error(
      "Forbidden transitive client fixture unexpectedly passed the production build.",
    );
  if (!output.includes("Client secret scan failed"))
    throw new Error(
      `Production build failed before the required client-boundary gate: ${result.error?.message ?? output}`,
    );
  console.log(
    "Forbidden transitive client fixture made the production build fail as required.",
  );
} finally {
  await rm(fixtureDirectory, { recursive: true, force: true });
}
