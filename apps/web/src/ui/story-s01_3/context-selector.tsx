import {
  LoginContext,
  resolveLoginContexts,
} from "../../modules/identity/application/s01_3/otp-service";

export function ContextSelector({ contexts }: { contexts: LoginContext[] }) {
  const outcome = resolveLoginContexts(contexts);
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
      <ul>
        {outcome.contexts.map((context) => (
          <li key={context.id}>
            <button type="button">
              {context.label} · {context.role}
            </button>
          </li>
        ))}
      </ul>
    </section>
  );
}
