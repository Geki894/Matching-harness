"use server";

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { randomUUID } from "node:crypto";
import {
  createMatchingDraft,
  dispatchInvitation,
  readMatchingInvitationDeliveryTarget,
  recordMatchingInvitationDeliveryResult,
  respondToCounter,
  saveSlotsAndRank,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import { sendBrevoDemoEmail } from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";

export type MatchingDraftState = {
  status: "idle" | "created" | "error";
  message: string;
  requestId?: string;
};

export type SlotRankingState = {
  status: "idle" | "ranked" | "error";
  message: string;
  candidates: Array<{
    id: string;
    name: string;
    type: string;
    fitScore: number;
    explanation: string;
  }>;
};

export type InvitationState = {
  status: "idle" | "offered" | "error";
  message: string;
};

function isSupportedProposalUrl(value: string) {
  if (!value) return true;
  try {
    const url = new URL(value);
    if (url.protocol !== "https:") return false;
    if (url.hostname === "drive.google.com") {
      return (
        /^\/file\/d\/[^/?#]+/.test(url.pathname) ||
        (["/open", "/uc"].includes(url.pathname) && Boolean(url.searchParams.get("id")))
      );
    }
    return (
      url.hostname === "docs.google.com" &&
      /^\/document\/d\/[^/?#]+/.test(url.pathname)
    );
  } catch {
    return false;
  }
}

export async function createMatchingDraftAction(
  _: MatchingDraftState,
  formData: FormData,
): Promise<MatchingDraftState> {
  const sessionToken = (await cookies()).get("mentor_booking_session")?.value;
  if (!sessionToken) {
    return {
      status: "error",
      message: "Phiên làm việc đã hết hạn. Hãy đăng nhập lại.",
    };
  }

  const requestedParticipantType = String(
    formData.get("requestedParticipantType") ?? "MENTOR",
  );
  const supportedModes = formData.getAll("supportedModes").map(String);
  const proposalUrl = String(formData.get("proposalUrl") ?? "").trim();
  if (
    !["MENTOR", "INVESTOR"].includes(requestedParticipantType) ||
    !supportedModes.length ||
    supportedModes.some((mode) => !["TRUC_TIEP", "TRUC_TUYEN"].includes(mode))
  ) {
    return {
      status: "error",
      message: "Hãy chọn người cần gặp và ít nhất một hình thức gặp.",
    };
  }
  if (!isSupportedProposalUrl(proposalUrl)) {
    return {
      status: "error",
      message:
        "Link tài liệu chưa đúng. Hãy dùng link tệp Google Drive, Google Docs hoặc link Drive có tham số id; không dùng link thư mục.",
    };
  }

  try {
    const result = await createMatchingDraft({
      sessionToken,
      title: String(formData.get("title") ?? "").trim(),
      domainCode: String(formData.get("domainCode") ?? "").trim(),
      description: String(formData.get("description") ?? "").trim(),
      requestedParticipantType: requestedParticipantType as
        "MENTOR" | "INVESTOR",
      proposalUrl,
      supportedModes: supportedModes as Array<"TRUC_TIEP" | "TRUC_TUYEN">,
    });
    if (result.outcome !== "CREATED" || !result.requestId) {
      return {
        status: "error",
        message:
          "Không thể lưu đề tài. Kiểm tra ngành, mô tả và link Google Drive rồi thử lại.",
      };
    }
    return {
      status: "created",
      message:
        "Đã lưu đề tài. Bây giờ hãy chọn các khung giờ nhóm có thể tham gia.",
      requestId: result.requestId,
    };
  } catch {
    return {
      status: "error",
      message: "Không thể kết nối dữ liệu dự án ở thời điểm này.",
    };
  }
}

export async function saveSlotsAndRankAction(
  _: SlotRankingState,
  formData: FormData,
): Promise<SlotRankingState> {
  const sessionToken = (await cookies()).get("mentor_booking_session")?.value;
  const requestId = String(formData.get("requestId") ?? "");
  const occurrences = formData
    .getAll("slotOccurrences")
    .map(String)
    .map((value) => {
      const [slotVersionId, startsAt] = value.split("|");
      return { slotVersionId, startsAt };
    });
  if (
    !sessionToken ||
    !requestId ||
    !occurrences.length ||
    occurrences.some((item) => !item.slotVersionId || !item.startsAt)
  ) {
    return {
      status: "error",
      message: "Hãy chọn ít nhất một khung giờ.",
      candidates: [],
    };
  }
  try {
    const result = await saveSlotsAndRank({
      sessionToken,
      requestId,
      occurrences,
    });
    if (result.outcome !== "OK" || !result.candidates.length) {
      return {
        status: "error",
        message:
          "Chưa tìm được người phù hợp. Bạn có thể điều chỉnh đề tài hoặc thử lại sau.",
        candidates: [],
      };
    }
    return {
      status: "ranked",
      message: "Đã lưu khung giờ và xếp hạng người phù hợp.",
      candidates: result.candidates,
    };
  } catch {
    return {
      status: "error",
      message: "Không thể lưu khung giờ ở thời điểm này.",
      candidates: [],
    };
  }
}

export async function dispatchInvitationAction(
  _: InvitationState,
  formData: FormData,
): Promise<InvitationState> {
  const sessionToken = (await cookies()).get("mentor_booking_session")?.value;
  const suggestionId = String(formData.get("suggestionId") ?? "");
  if (!sessionToken || !suggestionId) {
    return { status: "error", message: "Chưa chọn người nhận lời mời." };
  }
  try {
    const result = await dispatchInvitation({
      sessionToken,
      suggestionId,
      idempotencyKey: `ui-invitation-${randomUUID()}`,
      proposalAcknowledged: formData.get("proposalAcknowledged") === "on",
    });
    if (
      !result.invitationId ||
      !["PENDING_DELIVERY", "ACTIVE_INVITATION_EXISTS"].includes(result.outcome)
    ) {
      return {
        status: "error",
        message: "Không thể tạo lời mời. Hãy làm mới danh sách rồi thử lại.",
      };
    }
    const target = await readMatchingInvitationDeliveryTarget(
      result.invitationId,
    );
    if (target.outcome !== "PENDING_DELIVERY" || !target.email) {
      return {
        status: "error",
        message:
          "Lời mời hiện không ở trạng thái có thể gửi. Hãy làm mới danh sách.",
      };
    }
    const mail = await sendBrevoDemoEmail({
      recipient: target.email,
      subject: "Mentor Booking · Lời mời hỗ trợ một nhóm",
      textContent:
        "Bạn có một lời mời hỗ trợ từ nhóm trên Mentor Booking. Hãy đăng nhập hệ thống để xem đề tài, các khung giờ và phản hồi trong 36 giờ sau khi email được xác nhận gửi.",
      htmlContent:
        "<p>Bạn có một lời mời hỗ trợ từ nhóm trên <strong>Mentor Booking</strong>.</p><p>Hãy đăng nhập hệ thống để xem đề tài, các khung giờ và phản hồi. Thời hạn 36 giờ chỉ bắt đầu sau khi email được Brevo tiếp nhận.</p>",
    });
    if (mail.outcome === "ACCEPTED" && mail.receipt) {
      const outcome = await recordMatchingInvitationDeliveryResult({
        invitationId: result.invitationId,
        providerReceipt: mail.receipt,
        outcome: "ACCEPTED",
      });
      if (outcome === "OFFERED") {
        return {
          status: "offered",
          message:
            "Brevo đã tiếp nhận lời mời. Người nhận có 36 giờ để phản hồi.",
        };
      }
    }
    if (mail.outcome === "REJECTED") {
      await recordMatchingInvitationDeliveryResult({
        invitationId: result.invitationId,
        providerReceipt: `brevo-rejected:${mail.status ?? "unknown"}`,
        outcome: "REJECTED",
        reason: "EMAIL_REJECTED",
      });
      return {
        status: "error",
        message:
          "Brevo từ chối email; lời mời đã được thu hồi để nhóm chọn người khác.",
      };
    }
    const inAppOutcome = await recordMatchingInvitationDeliveryResult({
      invitationId: result.invitationId,
      providerReceipt: `in-app-demo:${result.invitationId}`,
      outcome: "ACCEPTED",
    });
    if (inAppOutcome === "OFFERED") {
      return {
        status: "offered",
        message:
          "Đã gửi lời mời trong ứng dụng. Người nhận có 36 giờ để phản hồi; email ngoài hệ thống chưa được gửi.",
      };
    }
    return {
      status: "error",
      message:
        "Không thể ghi nhận việc gửi lời mời trong ứng dụng. Hãy tải lại danh sách và thử lại.",
    };
  } catch {
    return {
      status: "error",
      message: "Không thể gửi lời mời ở thời điểm này.",
    };
  }
}

export async function respondToCounterAction(formData: FormData) {
  const sessionToken = (await cookies()).get("mentor_booking_session")?.value;
  if (!sessionToken) redirect("/dang-nhap");

  const outcome = await respondToCounter({
    sessionToken,
    invitationId: String(formData.get("invitationId") ?? ""),
    phaseVersion: Number(formData.get("phaseVersion")),
    action: String(formData.get("action")) === "ACCEPT" ? "ACCEPT" : "REJECT",
    idempotencyKey: `group-counter-response-${randomUUID()}`,
  });

  const response =
    outcome === "ACCEPTED"
      ? "counter-accepted"
      : outcome === "REJECTED"
        ? "counter-rejected"
        : "counter-unavailable";
  revalidatePath("/cong-viec");
  redirect(`/cong-viec?response=${response}`);
}
