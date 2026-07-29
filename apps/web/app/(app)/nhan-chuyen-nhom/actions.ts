"use server";
import { claimLeaderTransfer } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";
import { verifyReservedOtp } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";
export async function claimGroupLeadership(
  _: { message: string },
  formData: FormData,
) {
  const transferId = String(formData.get("transferId") ?? ""),
    email = String(formData.get("email") ?? "")
      .trim()
      .toLowerCase(),
    code = String(formData.get("otp") ?? "");
  if (!transferId || !email || !/^\d{6}$/.test(code))
    return { message: "Hãy nhập email và mã OTP gồm 6 chữ số." };
  try {
    const proof = await verifyReservedOtp(email, code);
    if (proof.outcome !== "VERIFIED" || !proof.proofId || !proof.proof)
      return { message: "Mã OTP không hợp lệ hoặc đã hết hạn." };
    const outcome = await claimLeaderTransfer({
      transferId,
      proofId: proof.proofId,
      proof: proof.proof,
    });
    return {
      message:
        outcome === "CLAIMED"
          ? "Đã chuyển quyền nhóm trưởng. Hãy đăng nhập lại để nhận ngữ cảnh mới."
          : "Yêu cầu chuyển quyền không hợp lệ, đã hết hạn hoặc email không khớp.",
    };
  } catch {
    return { message: "Không thể xác nhận chuyển quyền lúc này." };
  }
}
