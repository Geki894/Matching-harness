"use server";
import { cookies } from "next/headers";
import { createLeaderTransfer } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";
import { sendBrevoDemoEmail } from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";
import {
  createRosterPreview,
  type RosterMode,
} from "../../../src/modules/groups/application/s04_1/roster-parser";
import {
  createLeaderRosterProposalPreview,
  submitLeaderRosterProposal,
} from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";

export async function requestLeaderTransfer(
  _: { message: string },
  formData: FormData,
) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  const targetEmail = String(formData.get("targetEmail") ?? "")
    .trim()
    .toLowerCase();
  if (!token || !targetEmail)
    return { message: "Hãy chọn một thành viên đang hoạt động trong nhóm." };
  try {
    const result = await createLeaderTransfer(token, targetEmail);
    if (result.outcome !== "PENDING" || !result.transferId)
      return {
        message:
          "Không thể tạo yêu cầu chuyển nhóm trưởng. Chỉ thành viên nhóm hiện tại mới được chọn.",
      };
    const link = `http://localhost:3000/nhan-chuyen-nhom?transfer=${result.transferId}`;
    const delivery = await sendBrevoDemoEmail({
      recipient: targetEmail,
      subject: "Mentor Booking · Xác nhận chuyển nhóm trưởng",
      textContent: `Bạn được đề cử làm nhóm trưởng. Xác nhận trong 48 giờ tại: ${link}. Bạn phải xác minh chính email này bằng OTP trước khi quyền được chuyển.`,
      htmlContent: `<p>Bạn được đề cử làm <strong>nhóm trưởng</strong> trong Mentor Booking.</p><p><a href="${link}">Xác nhận chuyển nhóm trưởng</a> trong 48 giờ.</p><p>Bạn phải xác minh chính email này bằng OTP trước khi quyền được chuyển.</p>`,
    });
    if (delivery.outcome === "ACCEPTED") {
      return {
        message:
          "Đã tạo yêu cầu 48 giờ và gửi email xác nhận cho thành viên được chọn.",
      };
    }
    return {
      message:
        "Đã tạo yêu cầu 48 giờ nhưng email chưa được gửi vì cấu hình demo không cho phép người nhận này. Thêm email vào BREVO_DEMO_RECIPIENT_ALLOWLIST rồi tạo lại yêu cầu.",
    };
  } catch {
    return { message: "Không thể kết nối dữ liệu nhóm lúc này." };
  }
}

export type LeaderRosterProposalState = {
  status: "idle" | "error" | "preview" | "submitted";
  message: string;
  proposalId?: string;
  groups?: Array<{ code: string; members: number; leaderCount: number }>;
  issues?: Array<{
    groupCode: string;
    row: number;
    field: string;
    message: string;
  }>;
};

export async function previewLeaderRosterProposal(
  _: LeaderRosterProposalState,
  formData: FormData,
): Promise<LeaderRosterProposalState> {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  const file = formData.get("roster") as File | null;
  const mode = String(formData.get("mode") ?? "") as RosterMode;
  if (!token || !file?.name || !["SNAPSHOT", "DELTA"].includes(mode)) {
    return {
      status: "error",
      message: "Chọn file CSV/XLSX và chế độ Snapshot hoặc Delta.",
    };
  }
  try {
    const preview = createRosterPreview({
      fileName: file.name,
      bytes: Buffer.from(await file.arrayBuffer()),
      mode,
    });
    const result = await createLeaderRosterProposalPreview({
      sessionToken: token,
      mode,
      preview,
    });
    if (result.outcome !== "PREVIEW_CREATED" || !result.proposalId) {
      return {
        status: "error",
        message:
          result.outcome === "LEADER_CHANGE_REQUIRES_TRANSFER"
            ? "Không thể đổi Leader bằng roster. Hãy dùng luồng chuyển nhóm trưởng riêng."
            : "Preview chỉ được tạo bởi Leader hiện tại và phải thuộc đúng một nhóm của bạn.",
      };
    }
    return {
      status: "preview",
      message:
        "Preview hợp lệ. Roster hiện tại chưa thay đổi; gửi Admin duyệt khi bạn đã kiểm tra.",
      proposalId: result.proposalId,
      groups: preview.groups,
      issues: preview.issues,
    };
  } catch (error) {
    const message =
      error instanceof Error && error.message.startsWith("ROSTER_FILE_INVALID:")
        ? error.message.slice("ROSTER_FILE_INVALID: ".length)
        : "Không thể đọc file roster. Hãy dùng đúng template CSV/XLSX.";
    return { status: "error", message };
  }
}

export async function submitLeaderRosterProposalAction(
  _: LeaderRosterProposalState,
  formData: FormData,
): Promise<LeaderRosterProposalState> {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token)
    return { status: "error", message: "Phiên đăng nhập đã hết hạn." };
  try {
    const outcome = await submitLeaderRosterProposal({
      sessionToken: token,
      proposalId: String(formData.get("proposalId") ?? ""),
    });
    if (outcome === "PENDING") {
      return {
        status: "submitted",
        message:
          "Đã gửi đề xuất roster. Admin sẽ duyệt trước khi thay đổi có hiệu lực.",
      };
    }
    return {
      status: "error",
      message:
        "Không thể gửi đề xuất. Có thể phiên hoặc roster hiện tại đã thay đổi.",
    };
  } catch {
    return {
      status: "error",
      message: "Không thể gửi đề xuất roster ở thời điểm này.",
    };
  }
}
