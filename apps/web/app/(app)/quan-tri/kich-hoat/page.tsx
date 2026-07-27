import { generateTotpSecret } from "../../../../src/modules/identity/application/s01_4/totp";
import { ActivationForm } from "../../../../src/ui/story-s01_4/activation-form";

export default function KichHoatQuanTriPage() {
  return (
    <main className="auth-shell">
      <ActivationForm totpSecret={generateTotpSecret()} />
    </main>
  );
}
