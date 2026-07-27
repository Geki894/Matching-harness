export type CreateSessionInput = {
  authUserId: string;
  tokenHash: string;
  roleAssignmentId: string;
  contextKey: string;
};

export type ProtectedProjection =
  | {
      outcome: "AUTHORIZED";
      accountId: string;
      contextKey: string;
      role: string;
    }
  | { outcome: "FORBIDDEN" };

/** Server-only boundary; implementations call the approved Supabase RPCs, never tables from the browser. */
export interface SessionRepository {
  createAppSession(input: CreateSessionInput): Promise<void>;
  getProtectedProjection(
    tokenHash: string,
    accountId: string,
    contextKey: string,
  ): Promise<ProtectedProjection>;
}
