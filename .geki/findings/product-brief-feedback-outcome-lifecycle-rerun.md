## FOLR-01 — A closed meeting is described as terminal even though later feedback can reopen it

- **Severity:** High
- **Requirement:** Make workflow closure, terminality, and reopening semantics consistent across the meeting state model.
- **Evidence:** Lines 363–366 define workflow closure as reaching a terminal outcome. Lines 381–385 allow one record to close a meeting as `completed` or `no-show`, then allow a later contradictory record to reopen it as `outcome-disputed`. The state list does not distinguish provisional closure from an irreversible terminal outcome.
- **Risk:** Downstream processes may treat `completed` or `no-show` as immutable and trigger final notifications, retention, analytics, or integrations that cannot be safely reversed when the second record arrives.
- **Confidence:** High
- **Recommendation:** Define whether `completed` and `no-show` are reversible closed states or introduce explicit provisional states. Specify which side effects are provisional, which are compensatable on reopening, and which state is genuinely terminal.
- **Needs user decision:** Yes — choose reversible terminal states versus separate provisional/final states.

## FOLR-02 — The attendance conflict rule omits mutual accusations and internally inconsistent submissions

- **Severity:** High
- **Requirement:** Define validation and conflict classification for every permitted combination of occurrence, absence, and significant-lateness answers.
- **Evidence:** Lines 370–376 collect occurrence and absence/significant lateness as separate fields. Lines 383–385 cover an occurrence report, a one-sided no-show accusation, and a later occurrence/no-show contradiction, but do not cover both sides accusing the other of no-show, both sides reporting non-occurrence without assigning absence, or a single record containing logically inconsistent answers.
- **Risk:** Mutual accusations may remain classified as an ordinary `no-show` even though culpability is disputed, while malformed combinations can produce different states depending on submission order.
- **Confidence:** High
- **Recommendation:** Add a complete truth table with field-level validation invariants. Route mutual no-show accusations and other incompatible combinations to `outcome-disputed`; define whether significant lateness affects attendance state or remains only a side-labeled observation.
- **Needs user decision:** Yes — define the disposition of mutual no-show claims and the product meaning of “significantly late.”

## FOLR-03 — A one-sided no-show claim is indistinguishable from an established no-show outcome

- **Severity:** High
- **Requirement:** Preserve claim provenance in lifecycle state, user-facing status, and the official outcome.
- **Evidence:** Line 384 says to record one side's claim, close as `no-show`, and not treat silence as agreement. The single `no-show` state in lines 350–359 does not distinguish an uncorroborated claimant assertion from an agreed or resolved no-show.
- **Risk:** Users and downstream consumers can interpret an allegation as an established fact despite the explicit rule that silence is not agreement. This can create reputational harm and contaminate no-show reporting before the other side responds.
- **Confidence:** High
- **Recommendation:** Represent the source and verification status of the no-show outcome explicitly—for example, a provisional claim-backed state or mandatory outcome metadata—and require every UI, export, notification, and metric to distinguish claimed, agreed, disputed, and resolved no-shows.
- **Needs user decision:** Yes — choose a separate provisional state or a mandatory provenance/status dimension on `no-show`.

## FOLR-04 — The singular outcome summary has no deterministic projection from two independent records

- **Severity:** Medium
- **Requirement:** Define how the meeting-level outcome summary is derived and updated without collapsing independent participant testimony.
- **Evidence:** Line 386 requires compatible ratings, categories, and notes to remain independent per side and forbids a false shared statement. Line 388 nevertheless requires a singular authorized “outcome summary,” but gives no derivation rule when the second record arrives or when occurrence agrees while categories, ratings, lateness observations, or notes differ.
- **Risk:** An implementation may choose first-wins, last-wins, averaging, or an unlabeled merge, causing the meeting summary to misrepresent one or both submissions even when no attendance dispute exists.
- **Confidence:** High
- **Recommendation:** Define the meeting summary as a provenance-preserving projection: shared attendance status only when justified, plus separately labeled demand- and supply-side evaluations. Specify deterministic update/version behavior when the second record is added.
- **Needs user decision:** No — this follows directly from the stated requirement not to manufacture a shared statement.

## FOLR-05 — Success metrics do not account for reversible one-sided closure

- **Severity:** Medium
- **Requirement:** Define metric event time and restatement behavior when a later record changes a previously closed outcome.
- **Evidence:** Lines 453–457 measure feedback coverage, two-sided feedback, dispute-free completion, and no-show rates. Lines 381–385 allow the same meeting to move from one-sided `completed` or `no-show` to `outcome-disputed`, but the metrics do not say whether counts are event-based, current-state snapshots, or restated historical cohorts.
- **Risk:** The same lifecycle events can produce incompatible dashboard results, and a meeting may simultaneously remain counted as completed/no-show and disputed after reopening.
- **Confidence:** High
- **Recommendation:** Define one counting contract for each signal: cohort timestamp, as-of timestamp, current-state versus event semantics, and how reopening/restatement invalidates prior completion or no-show counts. Count claim-backed no-shows separately from agreed or resolved no-shows.
- **Needs user decision:** No — metric targets remain open, but lifecycle-consistent counting semantics are required regardless of target values.
