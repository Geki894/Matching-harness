"use client";

import { useActionState, useEffect } from "react";
import { useRouter } from "next/navigation";
import { selectContext } from "../../../app/(app)/dang-nhap/actions";
import {
  LoginContext,
  resolveLoginContexts,
} from "../../modules/identity/application/s01_3/otp-service";

export function ContextSelector({ contexts }: { contexts: LoginContext[] }) {
  const router = useRouter();
  const [state, action, pending] = useActionState(selectContext, {
    status: "idle" as const,
    message: "",
  });
  const outcome = resolveLoginContexts(contexts);
  useEffect(() => {
    if (state.destination) router.push(state.destination);
  }, [router, state.destination]);
  if (outcome.kind === "khong-co-quyen")
    return (
      <section className="otp-card">
        <h2>Chưa có ngữ cảnh làm việc</h2>
        <p>Tài khoản đã xác minh nhưng chưa được gán vai trò.</p>
      </section>
    );
  if (outcome.kind === "vao-thang")
    return (
      <section className="otp-card">
        <h2>Đã chọn ngữ cảnh</h2>
        <p>
          Bạn đang vào {outcome.context.label} với vai trò{" "}
          {outcome.context.role}.
        </p>
      </section>
    );
  return (
    <section className="otp-card">
      <h2>Chọn ngữ cảnh làm việc</h2>
      <p>
        Tài khoản có nhiều vai trò; hãy chọn một vai trò trước khi vào ứng dụng.
      </p>
      <form action={action}>
        <ul>
          {outcome.contexts.map((context) => (
            <li key={context.id}>
              <button
                name="contextId"
                value={context.id}
                type="submit"
                disabled={pending}
              >
                {context.label} · {context.role}
              </button>
            </li>
          ))}
        </ul>
      </form>
      {state.message && <p role="status">{state.message}</p>}
    </section>
  );
}
