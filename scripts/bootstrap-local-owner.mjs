import { createHash, randomBytes } from "node:crypto";
import { readFile } from "node:fs/promises";
import { resolve } from "node:path";

const email = process.argv[2]?.trim().toLowerCase();
if (!email || !/^\S+@\S+\.\S+$/.test(email)) {
  throw new Error("Dùng: npm run bootstrap:local-owner -- email-cua-ban");
}

const envText = await readFile(resolve("apps/web/.env.local"), "utf8");
const env = Object.fromEntries(
  envText
    .split(/\r?\n/)
    .filter((line) => line && !line.startsWith("#") && line.includes("="))
    .map((line) => {
      const index = line.indexOf("=");
      return [line.slice(0, index), line.slice(index + 1)];
    }),
);
if (
  !/^https?:\/\/(127\.0\.0\.1|localhost)(:\d+)?/i.test(env.SUPABASE_URL ?? "")
) {
  throw new Error("Bootstrap này chỉ được phép chạy với Supabase local.");
}
if (!env.SUPABASE_SERVICE_ROLE_KEY) {
  throw new Error("Thiếu SUPABASE_SERVICE_ROLE_KEY trong apps/web/.env.local.");
}

const token = randomBytes(32).toString("base64url");
const tokenHash = createHash("sha256").update(token).digest("hex");
const response = await fetch(
  `${env.SUPABASE_URL.replace(/\/$/, "")}/rest/v1/rpc/bootstrap_initial_owner_invitation`,
  {
    method: "POST",
    headers: {
      apikey: env.SUPABASE_SERVICE_ROLE_KEY,
      Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ p_email: email, p_token_hash: tokenHash }),
  },
);
const outcome = await response.json();
if (!response.ok || outcome !== "BOOTSTRAPPED_INVITATION") {
  throw new Error(`Không thể bootstrap Owner: ${String(outcome)}`);
}
console.log(`Owner local đã được tạo cho ${email}.`);
console.log("Token kích hoạt một lần (hết hạn sau 24 giờ):");
console.log(token);
