"use server";

import { cookies } from "next/headers";
import { randomBytes } from "node:crypto";
import {
  createProfessionalImportPreview,
  type ProfessionalImportRow,
} from "../../../../src/modules/professionals/application/s04_7/professional-import-parser";
import {
  applyProfessionalImportComponent,
  persistProfessionalImportPreview,
} from "../../../../src/modules/professionals/infrastructure/s04_7/professional-preapproval-adapter";
import { sendBrevoDemoEmail } from "../../../../src/modules/communications/infrastructure/s03_2/brevo-mail";
import { recordPersonInvitationDelivery } from "../../../../src/modules/groups/infrastructure/s04_6/person-invitation-adapter";

export type ProfessionalImportState = {
  status: "idle" | "error" | "preview" | "done";
  message: string;
  rows?: ProfessionalImportRow[];
  previewId?: string;
  issues?: Array<{
    row: number;
    email: string;
    field: string;
    message: string;
  }>;
  result?: Array<{ email: string; role: string; outcome: string }>;
};

export async function previewProfessionalImport(
  _: ProfessionalImportState,
  formData: FormData,
): Promise<ProfessionalImportState> {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  const file = formData.get("professional") as File | null;
  if (!token || !file?.name)
    return {
      status: "error",
      message: "Chọn file CSV/XLSX và đăng nhập Admin còn hiệu lực.",
    };
  try {
    const preview = createProfessionalImportPreview({
      fileName: file.name,
      bytes: Buffer.from(await file.arrayBuffer()),
    });
    const persisted = await persistProfessionalImportPreview({
      adminToken: token,
      sourceName: file.name,
      sourceKind: file.name.toLowerCase().endsWith(".xlsx") ? "XLSX" : "CSV",
      preview,
    });
    if (persisted.outcome !== "PREVIEW_CREATED" || !persisted.previewId) {
      return {
        status: "error",
        message: "Không thể khóa preview import. Hãy thử lại.",
      };
    }
    return {
      status: "preview",
      message: preview.issues.length
        ? "Preview có dòng lỗi. Chỉ các dòng hợp lệ mới có thể preapprove."
        : "Preview hợp lệ. Xác nhận để tạo lời mời preapproval 30 ngày.",
      rows: preview.rows,
      issues: preview.issues,
      previewId: persisted.previewId,
    };
  } catch (error) {
    return {
      status: "error",
      message:
        error instanceof Error &&
        error.message.startsWith("PROFESSIONAL_FILE_INVALID:")
          ? error.message.slice("PROFESSIONAL_FILE_INVALID: ".length)
          : "Không thể đọc file chuyên gia. Hãy dùng template CSV/XLSX.",
    };
  }
}

export async function commitProfessionalPreapprovals(
  _: ProfessionalImportState,
  formData: FormData,
): Promise<ProfessionalImportState> {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return { status: "error", message: "Phiên Admin đã hết hạn." };
  let rows: ProfessionalImportRow[];
  const previewId = String(formData.get("previewId") ?? "");
  try {
    rows = JSON.parse(String(formData.get("rows") ?? "[]"));
  } catch {
    return {
      status: "error",
      message: "Preview không còn hợp lệ. Hãy tải lại file.",
    };
  }
  if (!previewId || !Array.isArray(rows) || !rows.length) {
    return { status: "error", message: "Không có dòng hợp lệ để xác nhận." };
  }
  const result: Array<{ email: string; role: string; outcome: string }> = [];
  for (const row of rows) {
    if (
      !row ||
      !/^\S+@\S+\.\S+$/.test(row.email) ||
      !["MENTOR", "NHA_DAU_TU"].includes(row.role) ||
      row.display_name.length < 2 ||
      row.bio.length < 20 ||
      row.interests.length < 2 ||
      !/^https?:\/\//.test(row.evidence_url)
    ) {
      result.push({
        email: row?.email ?? "Dòng không rõ",
        role: row?.role ?? "",
        outcome: "Dữ liệu không hợp lệ",
      });
      continue;
    }
    const invitationToken = randomBytes(32).toString("base64url");
    try {
      const created = await applyProfessionalImportComponent({
        adminToken: token,
        previewId,
        componentKey: row.componentKey,
        invitationToken,
      });
      if (created.outcome !== "PENDING_DELIVERY" || !created.invitationId) {
        result.push({
          email: row.email,
          role: row.role,
          outcome: created.outcome,
        });
        continue;
      }
      const url = `http://localhost:3000/tham-gia?token=${invitationToken}`;
      const delivery = await sendBrevoDemoEmail({
        recipient: row.email,
        subject: "Mentor Booking · Lời mời hoàn thiện hồ sơ",
        textContent: `Bạn được preapprove vai trò ${row.role}. Xác nhận mailbox và hoàn thiện hồ sơ tại ${url}. Lời mời hợp lệ trong 7 ngày; preapproval giữ tối đa 30 ngày.`,
        htmlContent: `<p>Bạn được preapprove vai trò <strong>${row.role}</strong>.</p><p><a href="${url}">Xác nhận mailbox và hoàn thiện hồ sơ</a></p><p>Lời mời hợp lệ trong 7 ngày; preapproval giữ tối đa 30 ngày.</p>`,
      });
      if (delivery.outcome === "ACCEPTED" && delivery.receipt) {
        await recordPersonInvitationDelivery({
          adminToken: token,
          invitationId: created.invitationId,
          providerReceipt: delivery.receipt,
          outcome: "ACCEPTED",
        });
        result.push({
          email: row.email,
          role: row.role,
          outcome: "Đã gửi email",
        });
      } else {
        result.push({
          email: row.email,
          role: row.role,
          outcome: "Đã tạo preapproval; email chưa gửi được",
        });
      }
    } catch {
      result.push({
        email: row.email,
        role: row.role,
        outcome: "Không thể tạo preapproval",
      });
    }
  }
  return {
    status: "done",
    message: "Đã xử lý từng dòng độc lập; xem kết quả bên dưới.",
    result,
  };
}
