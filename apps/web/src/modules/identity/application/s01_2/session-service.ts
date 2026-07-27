import { createHash, randomBytes } from "node:crypto";

export const ORDINARY_SESSION_LIMIT = 3;

export type SessionIssue = {
  token: string;
  tokenHash: string;
  idleExpiresAt: Date;
  absoluteExpiresAt: Date;
};

export function issueOpaqueSession(now = new Date()): SessionIssue {
  const token = randomBytes(32).toString("base64url");
  return {
    token,
    tokenHash: createHash("sha256").update(token).digest("hex"),
    idleExpiresAt: new Date(now.getTime() + 60 * 60 * 1000),
    absoluteExpiresAt: new Date(now.getTime() + 8 * 60 * 60 * 1000),
  };
}

export function hashOpaqueSession(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}
