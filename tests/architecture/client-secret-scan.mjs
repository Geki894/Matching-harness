import { readdir, readFile, stat } from "node:fs/promises";
import path from "node:path";

const root = path.resolve(import.meta.dirname, "../..");
const scanRoots = [
  path.join(root, "apps", "web", "app"),
  path.join(root, "apps", "web", "src"),
];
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

const sourceFiles = (await Promise.all(scanRoots.map(walk))).flat();
const matches = [];
for (const file of sourceFiles) {
  const content = await readFile(file, "utf8");
  for (const pattern of forbidden) {
    if (pattern.test(content))
      matches.push(`${path.relative(root, file)} matches ${pattern}`);
  }
}

const buildDirectory = path.join(root, "apps", "web", ".next", "static");
if (
  await stat(buildDirectory)
    .then(() => true)
    .catch(() => false)
) {
  for (const file of await walk(buildDirectory)) {
    const content = await readFile(file, "utf8");
    for (const pattern of forbidden) {
      if (pattern.test(content))
        matches.push(`${path.relative(root, file)} matches ${pattern}`);
    }
  }
}

if (matches.length) {
  console.error("Client secret scan failed:\n" + matches.join("\n"));
  process.exit(1);
}

console.log(
  `Client secret scan passed for ${sourceFiles.length} source files.`,
);
