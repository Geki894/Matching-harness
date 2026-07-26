import {
  landingStates,
  type LandingStateKey,
} from "../../../src/ui/foundation/landing-model";

export function LandingStateNotice({
  state,
}: {
  state: LandingStateKey | null;
}) {
  if (!state) return null;

  const notice = landingStates[state];
  return (
    <aside
      className={`state-notice state-notice--${notice.tone}`}
      role={notice.tone === "loi" ? "alert" : "status"}
    >
      <strong>{notice.title}</strong>
      <span>{notice.description}</span>
    </aside>
  );
}
