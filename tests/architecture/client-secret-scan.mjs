import { readdir, readFile, stat } from "node:fs/promises";
import path from "node:path";

const root = path.resolve(import.meta.dirname, "../..");
const sourceOnly = process.argv.includes("--source-only");
const extensions = new Set([".ts", ".tsx", ".js", ".jsx", ".mjs", ".css"]);
const forbidden = [
  /SUPABASE_SERVICE_ROLE_KEY/i,
  /service_role/i,
  /@supabase\/supabase-js/i,
  /googleapis/i,
  /BREVO_API_KEY/i,
  /GOOGLE_ORGANIZER_REFRESH_TOKEN/i,
  /DELEGATED_TOKEN_ENCRYPTION_KEY/i,
];

async function walk(directory) {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const target = path.join(directory, entry.name);
    if (entry.isDirectory()) files.push(...(await walk(target)));
    if (entry.isFile() && extensions.has(path.extname(entry.name)))
      files.push(target);
  }
  return files;
}

function hasClientDirective(content) {
  return /^\s*["']use client["'];/.test(content);
}

async function inspect(files, matches, clientOnly = false) {
  for (const file of files) {
    const content = await readFile(file, "utf8");
    if (clientOnly && !hasClientDirective(content)) continue;
    for (const pattern of forbidden) {
      if (pattern.test(content))
        matches.push(`${path.relative(root, file)} matches ${pattern}`);
    }
  }
}

const matches = [];
const sourceFiles = (
  await Promise.all([
    walk(path.join(root, "apps", "web", "app")),
    walk(path.join(root, "apps", "web", "src")),
  ])
).flat();
await inspect(sourceFiles, matches, true);

const probe = process.env.MENTOR_BOOKING_CLIENT_SCAN_PROBE;
if (probe) {
  for (const pattern of forbidden) {
    if (pattern.test(probe))
      matches.push(`injected client probe matches ${pattern}`);
  }
}

if (!sourceOnly) {
  const buildDirectory = path.join(root, "apps", "web", ".next", "static");
  const built = await stat(buildDirectory)
    .then(() => true)
    .catch(() => false);
  if (!built)
    throw new Error(
      "Production client bundle is missing; run the production build before the secret scan.",
    );
  await inspect(await walk(buildDirectory), matches);
}

if (matches.length) {
  console.error("Client secret scan failed:\n" + matches.join("\n"));
  process.exit(1);
}

console.log(
  `Client secret scan passed for ${sourceFiles.length} source files${sourceOnly ? " (client source boundary)" : " and the production client bundle"}.`,
);
