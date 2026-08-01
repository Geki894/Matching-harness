"use server";

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import {
  createRosterPreview,
  type RosterMode,
} from "../../../../src/modules/groups/application/s04_1/roster-parser";
import {
  applyRosterComponent,
  persistRosterPreview,
} from "../../../../src/modules/groups/infrastructure/s04_1/import-preview-adapter";

export type RosterImportState = {
  status: "idle" | "error" | "preview";
  message: string;
  preview?: {
    id?: string;
    rows: number;
    groups: Array<{ code: string; members: number; leaderCount: number }>;
    issues: Array<{
      groupCode: string;
      row: number;
      field: string;
      message: string;
    }>;
    expiresAt?: string;
  };
};

export async function previewRosterImport(
  _: RosterImportState,
  formData: FormData,
): Promise<RosterImportState> {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  const file = formData.get("roster") as File | null;
  const mode = String(formData.get("mode") ?? "") as RosterMode;
  if (!token)
    return {
      status: "error",
      message: "Phiên quản trị đã hết hạn. Hãy đăng nhập lại.",
    };
  if (!file?.name || !["SNAPSHOT", "DELTA"].includes(mode))
    return {
      status: "error",
      message: "Chọn file CSV/XLSX và chế độ import rõ ràng.",
    };
  try {
    const preview = createRosterPreview({
      fileName: file.name,
      bytes: Buffer.from(await file.arrayBuffer()),
      mode,
    });
    const saved = await persistRosterPreview({
      adminToken: token,
      sourceName: file.name,
      sourceKind: /\.csv$/i.test(file.name) ? "CSV" : "XLSX",
      mode,
      preview,
    });
    if (saved.outcome !== "PREVIEW_CREATED")
      return {
        status: "error",
        message: "Bạn không có quyền tạo preview import.",
      };
    return {
      status: "preview",
      message: preview.issues.length
        ? "Preview có lỗi cần sửa trước khi áp dụng."
        : "Preview hợp lệ. Bạn có thể áp từng nhóm độc lập.",
      preview: {
        id: saved.previewId,
        rows: preview.rows.length,
        groups: preview.groups,
        issues: preview.issues,
        expiresAt: saved.expiresAt,
      },
    };
  } catch (error) {
    const message =
      error instanceof Error && error.message.startsWith("ROSTER_FILE_INVALID:")
        ? error.message.slice("ROSTER_FILE_INVALID: ".length)
        : "Không thể đọc file roster. Hãy dùng đúng template CSV/XLSX.";
    return { status: "error", message };
  }
}

export type RosterApplyState = {
  outcome: "idle" | "success" | "error";
  message: string;
};

export async function applyRosterComponentAction(
  _: RosterApplyState,
  formData: FormData,
): Promise<RosterApplyState> {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) {
    return {
      outcome: "error",
      message: "Phiên quản trị đã hết hạn. Hãy đăng nhập lại.",
    };
  }
  try {
    const result = await applyRosterComponent({
      adminToken: token,
      previewId: String(formData.get("previewId") ?? ""),
      groupCode: String(formData.get("groupCode") ?? ""),
    });
    if (result.outcome === "APPLIED") {
      revalidatePath("/quan-tri/nhap-du-lieu");
      return {
        outcome: "success",
        message: `Đã áp roster nhóm ${result.groupCode ?? "này"} và kích hoạt quyền cho Leader.`,
      };
    }
    if (result.outcome === "ALREADY_APPLIED") {
      return {
        outcome: "success",
        message: "Nhóm này đã được áp từ preview hiện tại.",
      };
    }
    if (result.outcome === "PREVIEW_EXPIRED") {
      return {
        outcome: "error",
        message: "Preview đã hết hạn. Hãy tạo lại preview trước khi áp dụng.",
      };
    }
    return {
      outcome: "error",
      message: "Không thể áp nhóm này vì dữ liệu hoặc phiên bản đã thay đổi.",
    };
  } catch {
    return {
      outcome: "error",
      message: "Không thể áp roster ở thời điểm này. Hãy thử lại.",
    };
  }
}
