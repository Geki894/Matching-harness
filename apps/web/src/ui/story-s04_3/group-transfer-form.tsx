"use client";
import { useActionState } from "react";
import { requestLeaderTransfer } from "../../../app/(app)/nhom/actions";
export function GroupTransferForm({
  members,
}: {
  members: Array<{ email: string; name: string }>;
}) {
  const [state, action, pending] = useActionState(requestLeaderTransfer, {
    message: "",
  });
  if (!members.length)
    return (
      <p role="status">
        Nhóm chưa có thành viên đủ điều kiện nhận chuyển giao.
      </p>
    );
  return (
    <form action={action} className="otp-verify">
      <label>
        Thành viên nhận quyền
        <select name="targetEmail" required defaultValue="">
          <option value="" disabled>
            Chọn thành viên
          </option>
          {members.map((member) => (
            <option key={member.email} value={member.email}>
              {member.name} — {member.email}
            </option>
          ))}
        </select>
      </label>
      <button className="button button--primary" disabled={pending}>
        {pending ? "Đang tạo…" : "Tạo yêu cầu chuyển nhóm trưởng"}
      </button>
      {state.message ? <p role="status">{state.message}</p> : null}
    </form>
  );
}
