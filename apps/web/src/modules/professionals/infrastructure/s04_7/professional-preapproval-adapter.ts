import "server-only";

import { createHash } from "node:crypto";
import type { ProfessionalImportRow } from "../../application/s04_7/professional-import-parser";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function config() {
  const base = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!base || !key) throw new Error("PROFESSIONAL_PREAPPROVAL_NOT_CONFIGURED");
  return { url: `${base.replace(/\/$/, "")}/rest/v1/rpc`, key };
}

async function rpc<T>(name: string, body: Record<string, unknown>) {
  const { url, key } = config();
  const response = await fetch(`${url}/${name}`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(body),
    cache: "no-store",
  });
  if (!response.ok)
    throw new Error(`PROFESSIONAL_PREAPPROVAL_RPC_${response.status}`);
  return (await response.json()) as T;
}

export async function createProfessionalPreapproval(input: {
  adminToken: string;
  row: ProfessionalImportRow;
  invitationToken: string;
}) {
  return rpc<{ outcome: string; invitationId?: string }>(
    "create_professional_preapproval_invitation",
    {
      p_admin_token_hash: hash(input.adminToken),
      p_email: input.row.email,
      p_profile_type: input.row.role,
      p_profile_data: {
        display_name: input.row.display_name,
        organization: input.row.organization,
        title: input.row.title,
        bio: input.row.bio,
        interests: input.row.interests,
        evidence_url: input.row.evidence_url,
      },
      p_invitation_token_hash: hash(input.invitationToken),
    },
  );
}

export async function persistProfessionalImportPreview(input: {
  adminToken: string;
  sourceName: string;
  sourceKind: "CSV" | "XLSX";
  preview: {
    sourceHash: string;
    rows: ProfessionalImportRow[];
    issues: unknown[];
  };
}) {
  return rpc<{ outcome: string; previewId?: string }>(
    "create_professional_import_preview",
    {
      p_admin_token_hash: hash(input.adminToken),
      p_source_name: input.sourceName,
      p_source_kind: input.sourceKind,
      p_source_hash: input.preview.sourceHash,
      p_parser_version: "professional-import-v1",
      p_schema_version: "professional-template-v1",
      p_base_hash: hash("professional-base-v1"),
      p_graph_hash: hash(
        JSON.stringify(input.preview.rows.map((row) => row.componentKey)),
      ),
      p_preview: input.preview,
    },
  );
}

export async function applyProfessionalImportComponent(input: {
  adminToken: string;
  previewId: string;
  componentKey: string;
  invitationToken: string;
}) {
  return rpc<{ outcome: string; invitationId?: string }>(
    "apply_professional_import_component",
    {
      p_admin_token_hash: hash(input.adminToken),
      p_preview_id: input.previewId,
      p_component_key: input.componentKey,
      p_invitation_token_hash: hash(input.invitationToken),
    },
  );
}
