"use server";
import { cookies } from "next/headers";
import { createLeaderTransfer } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";
import { sendBrevoDemoEmail } from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";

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
      return { message: "Đã tạo yêu cầu 48 giờ và gửi email xác nhận cho thành viên được chọn." };
    }
    return {
      message:
        "Đã tạo yêu cầu 48 giờ nhưng email chưa được gửi vì cấu hình demo không cho phép người nhận này. Thêm email vào BREVO_DEMO_RECIPIENT_ALLOWLIST rồi tạo lại yêu cầu.",
    };
  } catch {
    return { message: "Không thể kết nối dữ liệu nhóm lúc này." };
  }
}
