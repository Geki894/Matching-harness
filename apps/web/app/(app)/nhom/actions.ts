"use server";
import { cookies } from "next/headers";
import { createLeaderTransfer } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";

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
    return {
      message: `Đã tạo yêu cầu 48 giờ. Gửi liên kết này cho người được chọn: /nhan-chuyen-nhom?transfer=${result.transferId}`,
    };
  } catch {
    return { message: "Không thể kết nối dữ liệu nhóm lúc này." };
  }
}
