"use server";

import { cookies } from "next/headers";
import { randomUUID } from "node:crypto";
import {
  createMatchingDraft,
  dispatchInvitation,
  saveSlotsAndRank,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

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
  if (
    !["MENTOR", "NHA_DAU_TU"].includes(requestedParticipantType) ||
    !supportedModes.length ||
    supportedModes.some((mode) => !["TRUC_TIEP", "TRUC_TUYEN"].includes(mode))
  ) {
    return {
      status: "error",
      message: "Hãy chọn người cần gặp và ít nhất một hình thức gặp.",
    };
  }

  try {
    const result = await createMatchingDraft({
      sessionToken,
      title: String(formData.get("title") ?? "").trim(),
      domainCode: String(formData.get("domainCode") ?? "").trim(),
      description: String(formData.get("description") ?? "").trim(),
      requestedParticipantType: requestedParticipantType as
        "MENTOR" | "NHA_DAU_TU",
      proposalUrl: String(formData.get("proposalUrl") ?? "").trim(),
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
    return result.outcome === "OFFERED"
      ? {
          status: "offered",
          message:
            "Lời mời đã được gửi qua kênh in-app demo. Người nhận có 36 giờ để phản hồi.",
        }
      : {
          status: "error",
          message: "Không thể gửi lời mời. Hãy làm mới danh sách rồi thử lại.",
        };
  } catch {
    return {
      status: "error",
      message: "Không thể gửi lời mời ở thời điểm này.",
    };
  }
}
