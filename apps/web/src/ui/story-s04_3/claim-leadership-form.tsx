"use client";
import { useActionState } from "react";
import { claimGroupLeadership } from "../../../app/(app)/nhan-chuyen-nhom/actions";
export function ClaimLeadershipForm({ transferId }: { transferId: string }) {
  const [state, action, pending] = useActionState(claimGroupLeadership, {
    message: "",
  });
  if (!transferId)
    return (
      <section className="otp-card">
        <h1>Liên kết chuyển nhóm trưởng không hợp lệ</h1>
        <p>Hãy dùng liên kết được nhóm trưởng hiện tại gửi cho bạn.</p>
      </section>
    );
  return (
    <section className="otp-card">
      <p className="section-kicker">CHUYỂN NHÓM TRƯỞNG</p>
      <h1>Xác nhận nhận quyền đại diện</h1>
      <p>Dùng đúng email được ghi trong roster. Yêu cầu hết hạn sau 48 giờ.</p>
      <form action={action} className="otp-verify">
        <input type="hidden" name="transferId" value={transferId} />
        <label>
          Email
          <input name="email" type="email" required />
        </label>
        <label>
          Mã OTP
          <input name="otp" inputMode="numeric" pattern="[0-9]{6}" required />
        </label>
        <button className="button button--primary" disabled={pending}>
          {pending ? "Đang xác nhận…" : "Xác nhận nhận quyền"}
        </button>
      </form>
      {state.message ? <p role="status">{state.message}</p> : null}
    </section>
  );
}
