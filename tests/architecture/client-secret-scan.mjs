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

function hasServerDirective(content) {
  return /^\s*["']use server["'];/.test(content);
}

const importPattern = /(?:from\s*|import\s*\()["'](\.{1,2}\/[^"']+)["']/g;
const moduleExtensions = [".ts", ".tsx", ".js", ".jsx", ".mjs"];

async function resolveRelativeImport(fromFile, request) {
  const base = path.resolve(path.dirname(fromFile), request);
  const candidates = [
    base,
    ...moduleExtensions.map((extension) => `${base}${extension}`),
    ...moduleExtensions.map((extension) =>
      path.join(base, `index${extension}`),
    ),
  ];
  for (const candidate of candidates) {
    if (
      await stat(candidate)
        .then(() => true)
        .catch(() => false)
    )
      return candidate;
  }
  return null;
}

async function inspectClientGraph(entry, matches, visited = new Set()) {
  if (visited.has(entry)) return;
  visited.add(entry);
  const content = await readFile(entry, "utf8");
  // A Next.js Server Action is represented to the browser as an action reference;
  // its implementation and server credentials are not part of the client bundle.
  if (hasServerDirective(content)) return;
  for (const pattern of forbidden) {
    if (pattern.test(content))
      matches.push(`${path.relative(root, entry)} matches ${pattern}`);
  }
  for (const request of content.matchAll(importPattern)) {
    const target = await resolveRelativeImport(entry, request[1]);
    if (target) await inspectClientGraph(target, matches, visited);
  }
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
const clientEntries = [];
for (const file of sourceFiles) {
  if (hasClientDirective(await readFile(file, "utf8")))
    clientEntries.push(file);
}
for (const entry of clientEntries) await inspectClientGraph(entry, matches);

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
  `Client secret scan passed for ${clientEntries.length} client entry points${sourceOnly ? " (including transitive local imports)" : " and the production client bundle"}.`,
);
