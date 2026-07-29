"use server";

import { cookies } from "next/headers";
import { createMatchingDraft } from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

export type MatchingDraftState = {
  status: "idle" | "created" | "error";
  message: string;
  requestId?: string;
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
