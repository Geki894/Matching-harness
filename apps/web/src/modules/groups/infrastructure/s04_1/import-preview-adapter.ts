import "server-only";

import { createHash } from "node:crypto";
import {
  rosterParserInfo,
  type RosterMode,
  type RosterPreview,
} from "../../application/s04_1/roster-parser";

const hash = (value: string) =>
  createHash("sha256").update(value).digest("hex");

function config() {
  const base = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!base || !key) throw new Error("ROSTER_IMPORT_ADAPTER_NOT_CONFIGURED");
  return { url: `${base.replace(/\/$/, "")}/rest/v1/rpc`, key };
}

export async function persistRosterPreview(input: {
  adminToken: string;
  sourceName: string;
  sourceKind: "CSV" | "XLSX";
  mode: RosterMode;
  preview: RosterPreview;
}) {
  const { url, key } = config();
  const response = await fetch(`${url}/create_roster_import_preview`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      p_admin_token_hash: hash(input.adminToken),
      p_source_name: input.sourceName,
      p_source_kind: input.sourceKind,
      p_import_mode: input.mode,
      p_source_hash: input.preview.sourceHash,
      p_parser_version: rosterParserInfo.parserVersion,
      p_schema_version: rosterParserInfo.schemaVersion,
      p_base_hash: hash("groups-base-v1"),
      p_graph_hash: hash(JSON.stringify(input.preview.groups)),
      p_preview: input.preview,
    }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`ROSTER_PREVIEW_RPC_${response.status}`);
  return (await response.json()) as {
    outcome: string;
    previewId?: string;
    expiresAt?: string;
  };
}

export async function applyRosterComponent(input: {
  adminToken: string;
  previewId: string;
  groupCode: string;
}) {
  const { url, key } = config();
  const response = await fetch(`${url}/apply_roster_import_component`, {
    method: "POST",
    headers: {
      apikey: key,
      Authorization: `Bearer ${key}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      p_admin_token_hash: hash(input.adminToken),
      p_preview_id: input.previewId,
      p_group_code: input.groupCode,
    }),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`ROSTER_APPLY_RPC_${response.status}`);
  return (await response.json()) as { outcome: string; groupCode?: string };
}
