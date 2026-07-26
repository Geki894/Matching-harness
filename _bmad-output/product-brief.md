# Mentor Booking — Product Brief

## Metadata

- Status: reviewed and stable for downstream PRD/UX derivation; Architecture and institutional handoff gates remain open
- Product: Mentor Booking
- Portfolio position: Project 3 in the university startup-support ecosystem
- Conversation language: Vietnamese
- Source decisions:
  - User-provided portfolio table containing nine connected projects
  - Interactive Geki specification session on 2026-07-24
- Upstream artifacts: none
- Downstream artifacts: `prd.md`, `DESIGN.md`, `EXPERIENCE.md`, `architecture.md`

## Context

The university plans to provide a startup-support environment where student teams and early startup groups can meet mentors and investors. Mentor Booking is one module in a larger ecosystem and must eventually integrate with the other portfolio projects.

The course is a certificate-oriented Harness class whose completion criterion is demonstrating that the student can use AI coding through a self-built or integrated harness to produce a working product. This project deliberately uses the Geki Loop as the planning and delivery harness. There is no separate formal rubric or mandated document set currently known; the primary assessment surface is a functional, visually polished web-product demonstration.

## Course Delivery Constraints

- The surrounding student group has four members, but this Harness submission is executed as an individual AI-assisted build.
- The formal available period is one week; the internal target is a working demonstration within two days.
- The product is web-only and desktop/laptop-only for the course build. Native mobile applications, responsive phone layouts, phone-browser workflow support, and phone-size QA are outside this phase.
- Supabase free tier is the required database/backend-service target. The remaining framework and hosting choices are deferred to Architecture.
- Total project-service budget is zero. Every runtime, hosting, email, storage, and integration choice must operate on a free tier or an already available university account; no paid fallback may be required for the demonstration.
- One university-provided personal account is available as the preferred prototype Google organizer identity. A live Calendar UI check on 2026-07-26 confirmed that `tamnmse184234@fpt.edu.vn` can manually create and persist a Google Calendar event with a Google Meet conference. Application-level OAuth/API authorization, quota, host behavior, and unattended/concurrent operation remain Architecture validation gates.
- A free hosting subdomain is acceptable; a custom paid domain is not required.
- Transactional email must target a free-tier provider and explicitly tolerate demo-scale quotas. More than ten developer-controlled real inboxes are available to exercise distinct login and notification roles. Mentor, investor, group, room, project, and activity/business data may be synthetic for the demonstration and must be clearly labelled as demo data.
- The course deployment uses one business timezone, `Asia/Ho_Chi_Minh`. Authoritative instants are stored and compared in UTC; all application-authored dates and times are rendered with Vietnamese formatting in `Asia/Ho_Chi_Minh`, and Calendar events carry that timezone explicitly.
- Architecture must produce a zero-cost provider bill of materials before implementation readiness: provider/account owner, free allowance and hard/rate limits, required setup, bounded demo volume, retry headroom, cleanup/reset procedure, and a pre-demo quota check for database, hosting, functions, storage/egress, OTP/transactional email, and Google operations. A live-demo dependency with insufficient reserved free capacity fails the gate rather than relying on a paid fallback.
- Visual quality is a first-class demonstration requirement. The frontend should visibly showcase workflow states, dashboards, and role-specific experiences rather than expose only raw forms.
- The primary design and acceptance target is a typical 1366 x 768 laptop viewport, with usable support for larger desktop screens. There is no runtime viewport/device gate and browser zoom remains unrestricted. The application uses a desktop canvas/minimum layout width and may overflow or degrade outside tested laptop/desktop sizes; the team does not spend course time designing or testing phone breakpoints.
- Harness/skill evidence should remain observable through the durable Geki planning, review, readiness, and implementation artifacts even though only the working interface may be presented during the live demo.

The course environment is not production and cannot be promoted unchanged or accept institutional production traffic/data. Institutional use remains fail-closed until a university Owner approves data classification, account custody, retention/deletion/legal hold, investigator/support access, official roster source, secure document/evidence handling, backup/recovery, incident response, and inter-project contracts. Handoff uses a clean environment or a controlled migration.

## Experience Direction

- The displayed product name is `Mentor Booking`; no alternative marketing name or sub-brand is introduced.
- Every application-authored user-facing label, status, message, instruction, notification, empty state, validation error, dashboard heading, help text, email template, and application-authored Calendar field is written in Vietnamese with `vi-VN` formatting. Allowed visible exceptions are the exact product name `Mentor Booking`, approved proper names such as FPT and Google Meet/Calendar, email/URL/technical values, user-authored or imported content, and unavoidable third-party/provider-owned surfaces. Raw internal enum keys or provider error text must never leak; the application maps them to stable Vietnamese messages.
- The visual identity must be immediately recognizable as belonging to the FPT environment through a confident orange, blue, green, and white palette, energetic geometric composition, contemporary campus/startup imagery, and polished data visualization. No official FPT logo, official mark, or fabricated logo-like lockup is used in the course build; recognition comes from original visual language and the educational/startup context.
- The public landing page introduces the university mentoring/startup connection purpose, explains the workflow, and provides clear role-aware entry points before login.
- The landing hero includes a high-impact original SVG/CSS motion scene in which student/startup project nodes connect to mentor and investor nodes, candidate cards converge, and a confirmed meeting emerges. It must require no paid asset or runtime service, remain performant on the target laptop, provide a static fallback, and respect `prefers-reduced-motion`.
- All demonstrations use real application authentication, authorization, data submission, matching, invitation, scheduling, and administration actions through controlled test accounts. There is no hidden role switcher, bypass login, or fake navigation shortcut presented as product behavior.

The public landing page provides three clearly separated Vietnamese entry points:

1. `Đại diện nhóm sinh viên/khởi nghiệp`: routes to the ordinary email-OTP portal and then approved-roster claim, active group context, or a non-enumerating eligibility/support result.
2. `Mentor hoặc nhà đầu tư`: routes to the same ordinary OTP identity portal and then active role context, profile completion, pending review, rejection guidance, or explicit multi-role context selection.
3. `Cổng quản trị`: visually separated from ordinary participation and routes only to the password-plus-TOTP administrator entry point.

Pre-authentication copy never reveals whether an email, roster row, invitation, or privileged account exists. Every route preserves a safe return destination and provides a Vietnamese delivery/support state.

The landing page is a concise scroll narrative with no statistics section:

1. Animated hero and product promise
2. The university mentoring/startup problem
3. How Mentor Booking works
4. Benefits for groups, mentors/investors, and university operations
5. Final sign-in call to action

A primary `Đăng nhập` call to action appears at the top-right of the landing navigation and again in the final section. Both scroll to and keyboard-focus the three-entry role chooser rather than guessing between the ordinary and administrator portals. The navigation remains simple and does not expose an application dashboard before authentication.

The animated hero has equivalent Vietnamese explanatory copy outside the graphic; the SVG is decorative and non-focusable. Role entry actions are interactive immediately and never wait for animation. The sequence uses transform/opacity-oriented motion, avoids flashing, pauses when offscreen or the document is hidden, and provides a visible Vietnamese pause/replay control. `prefers-reduced-motion: reduce`, explicit pause, or animation/runtime failure renders the deliberate static end state. On the representative target laptop/browser, landing-page LCP targets at most 2.5 seconds, animation causes no attributable long task above 50 ms, and interaction remains responsive; exact automated and device checks belong in `DESIGN.md`.

FPT-inspired visuals must meet readable contrast, visible keyboard focus, non-color status cues, chart labels/patterns/icons in addition to color, and appropriate alt/decorative treatment. Original geometry must not fabricate an official mark or claim endorsement. Any non-logo image asset still requires recorded source/license provenance or must be original/generated for the project.

The real-workflow rule applies to the enumerated live main-flow demonstration. Time-dependent and exceptional screens may begin from approved seeded states only when the authenticated user still performs the implemented action, the UI shows a persistent Vietnamese demo-fixture badge, suppressed integrations are disclosed, and no skipped predecessor action is claimed as live.

Real demo egress is fail closed. Deployment defaults deny external email/Calendar effects, then permits them only for an exact allowlist of controlled test inboxes and the configured organizer within an approved live-demo cohort. Non-allowlisted recipients are rejected before provider submission. Rehearsals require idempotent outbound behavior, an operator disarm control, recorded outbound attempts, and deterministic post-demo Calendar/data cleanup.

The authenticated application uses a fixed left sidebar for role navigation and a top bar for notifications, active role/context, and account actions. The course build is light-theme only; dark mode is outside scope. Large promotional motion is confined to the landing page. Inside the application, motion is subtle and functional: state transitions, modal entry/exit, selection feedback, and chart updates, all with reduced-motion support.

Role dashboards prioritize:

- Group leader: active project/request, matching progress, upcoming meeting, proposal/link issues, and a prominent create-request action.
- Mentor/investor: invitations requiring response, upcoming meetings, response deadlines, and professional-profile status.
- Administrator: action queues, pending approvals, proposal-link problems, upcoming meetings and room utilization, response reliability, and policy reports/enforcement work.

Dashboards use metric/status cards and charts; detailed administrator operations use data tables; scheduling uses the configured weekly slot matrix/calendar view. Every visualization has a text/table equivalent or labels sufficient for interpretation without color alone.

## Product Goal

Help a student/startup team find a relevant mentor or investor, obtain mutual agreement for a suitable time, conduct an online or in-person meeting, and record a final meeting outcome.

Matching must account for:

- Requested participant type: mentor or investor
- Startup/project domain
- Mentor expertise
- Investor interest areas
- A mutually accepted slot negotiated during the invitation
- Meeting mode and room capacity

## Primary Users

### Demand side

- One authorized representative of each student project or startup team

### Supply side

- Mentor
- Investor

### Operational user

- `Admin`: ordinary university operations, approvals, rooms, matching support, cases and appeals
- `Owner`: administrator identity/security authority and organizer-credential control
- `Deployment Operator`: course-environment bootstrap, sole-Owner break-glass, fixture seeding, egress arming/disarming and cleanup through deployment-only commands
- `Course evaluator/acceptor`: verifies the live main flow, visibly labelled seeded exception flows, zero-cost BOM and Geki evidence without receiving product authority

During the course, the individual developer acts as Deployment Operator and activates the first Owner through the defined bootstrap ceremony; this does not create a reusable bypass. Institutional handoff requires the university to designate its own Owner and Operator/account custodians before migration. Only the currently authorized representative initiates and manages requests for the team. Other team members do not require application accounts in the course MVP. Mentors and investors control whether they accept and whether an accepted meeting is online or in person. Administrators configure the scheduling matrix, rooms and taxonomies; only Owner authority controls security-critical organizer credentials.

## Authentication and Role Activation

Every leader, mentor, investor, or administrator who exercises application authority has an individual account with one verified primary email. Non-account group members remain the explicit roster-notification exception described elsewhere in this brief. In the course MVP, the registered primary email is immutable: changing or linking another email or login identity is outside scope.

Authentication is intentionally split across two entry points:

- The ordinary-user entry point accepts an email address and then a fresh email OTP. Leaders, mentors, and investors do not create or use an application password.
- The administrator entry point accepts an administrator email and password, then requires a current TOTP code from a standards-compatible authenticator application.
- The ordinary-user and administrator entry points return generic responses for unknown, inactive, wrong-role, or incorrectly authenticated accounts so that public behavior does not reveal whether an email is registered or privileged.
- An account that also owns an administrator role does not acquire administrator authority through an ordinary OTP-only session. It must authenticate through the administrator entry point and satisfy the administrator factors.

Non-enumeration applies to the complete externally observable exchange, including HTTP status and response shape, step transitions, resend and throttle behavior, and materially distinguishable timing. Email delivery is asynchronous, public endpoints never expose bounce/delivery status, and differential tests compare known, unknown, inactive, sanctioned, and wrong-role addresses.

Google Sign-In as an authentication method, multiple linked login methods, password login for ordinary users, and self-service primary-email change are outside the course MVP. Authentication and Calendar authorization remain separate. The central `system organizer` is preferred; if its exact-account Architecture spike fails, per-mentor/per-investor delegated Calendar OAuth is an in-scope conditional fallback only after its least-scope consent, token protection/revocation, account-departure and cleanup gates pass. If neither contract passes, Online is `unavailable` and room-only scheduling remains valid.

Email OTP security invariants:

- OTPs are cryptographically random, purpose-bound, server-side protected, short-lived, atomically single-use, attempt-limited, resend-throttled, and invalidated by successful use or replacement.
- OTP values and administrator authentication secrets are never logged or returned through support and administrative interfaces.
- OTP request and verification responses do not disclose account existence, role, sanction state, or activation state.
- Authentication recovery, account suspension, and privileged-role revocation invalidate affected active sessions according to the authorization boundary.

Ordinary OTP sessions have a 24-hour inactivity timeout, a seven-day absolute lifetime, and at most three concurrent active sessions per account. Authenticated user activity may advance idle expiry but never the immutable absolute expiry. A fourth successful login atomically revokes the oldest still-active ordinary session by server issuance time before committing the new session. Login admission, logout, logout-all and security revocation serialize under the account session epoch; a logout-all, sanction, disablement or authority/access-epoch change that commits first prevents an earlier-started login from creating a surviving session. Session identifiers rotate after OTP login and security/authority changes; request admission and every mutation revalidate the current session plus role/group/profile authority epoch. Logout revokes the current session, and `Đăng xuất tất cả thiết bị` revokes every ordinary session. Leader transfer, sanction, role revocation, account disablement, and affected authority/access-epoch changes win against concurrent mutations and revoke the corresponding session authority immediately.

Administrator provisioning and first activation use a controlled invitation ceremony:

1. An active `owner` creates an invitation for the intended administrator email. Public self-registration can never create administrator authority.
2. The account remains `pending-activation` and has no administrator capability. A short-lived, single-use activation link is delivered to the intended mailbox.
3. The invitee proves mailbox control with a separate email OTP, chooses an administrator password, and receives a unique TOTP enrollment QR/secret.
4. The invitee scans the QR with their authenticator and submits a valid current TOTP code. Only successful proof activates the administrator account.
5. The system issues one-time recovery codes once, requires the administrator to acknowledge saving them, and never displays their plaintext again.
6. The activation link and enrollment transaction are invalidated after success, expiry, replacement, or administrative revocation.

The first root/owner administrator is created through a deployment-controlled bootstrap operation that names the intended email and issues the same one-time activation ceremony. There is no hard-coded administrator, shared root account, permanent bootstrap password, or preconfigured TOTP. The first owner sets their own password and TOTP; an existing administrator likewise never chooses or sees another administrator's password, TOTP seed, or recovery codes.

Bootstrap has one versioned epoch and at most one live first-owner invitation. First-owner activation atomically verifies that the bootstrap epoch is still open and that no owner exists, creates exactly one owner, closes the epoch, and invalidates every competing or superseded bootstrap artifact. A concurrent loser, retry, or replay grants no authority. Issuance source, replacement, activation winner, and rejected races are audited.

Administrative authority has two levels:

- The platform permits multiple active owners. An `owner` may invite or revoke administrators, grant or transfer owner authority, manage in-application privileged recovery requests, and control security-critical organizer credentials. Owner capability is checked both when a privileged invitation or change is issued and when it commits.
- An `admin` may perform all ordinary operational administration but cannot create or revoke administrators, grant or transfer owner authority, or change security-critical organizer credentials.
- The system always preserves at least one active owner. A transition that would revoke, disable, or demote the last active owner fails.
- Neither an owner nor an admin may approve their own mentor or investor role application. Another authorized administrator must perform that decision.

An owner grant targets an already active administrator with enrolled MFA and remains `grant-pending` until that administrator accepts with fresh password-plus-TOTP proof; acceptance adds the new owner without removing existing owners. An owner transfer remains `transfer-pending` until the eligible recipient accepts with fresh MFA; the same atomic commit activates the recipient as owner and demotes the initiating owner to admin.

Each pending owner operation has an immutable ID, issuance authority epoch, and a 24-hour server-authoritative acceptance deadline. The recipient may decline; the initiating owner or any other active owner may cancel. A newer grant or transfer for the same recipient supersedes every older pending operation for that recipient. Expiry, decline, cancellation, supersession, source/target authority change, MFA or recovery-epoch change, or account disablement invalidates all related acceptance artifacts.

Owner membership is protected by a versioned authority epoch and serialized mutation so concurrent grants, transfers, revocations, demotions, or disablements cannot leave zero usable owners. Acceptance compare-and-sets the exact live pending operation and deadline under the same serialized owner-set mutation. Every operation is idempotent and revalidates source authority, target eligibility, active MFA, and the last-owner invariant at commit.

The exhaustive privilege registry starts with this course-MVP matrix. Any privileged capability not registered is denied by default:

| Capability family | Owner | Admin |
| --- | --- | --- |
| Administrator invitation, revocation, owner grant/transfer, in-application privileged recovery request, organizer credentials, authentication-security audit | Allow | Deny |
| Mentor/investor review and bulk preapproval; roster import, member maintenance, and representative transfer | Allow | Allow |
| Slot, room, taxonomy, matching, booking, Calendar/Meet recovery, and operational support | Allow | Allow |
| Meeting notes, reports, evidence, business audit, enforcement, sanctions, and appeals | Allow | Allow |

Administrator sessions use a 60-minute inactivity timeout and an eight-hour absolute lifetime. The server stores immutable `absolute_expires_at` separately from the rotating session identifier. At request admission, it rejects the session when server `now >= idle_expires_at` or `now >= absolute_expires_at`; only authenticated, user-initiated activity on the same still-active session version may advance the idle timestamp. Open tabs, mouse movement, polling, heartbeats, and background refresh do not. Rotation and step-up preserve the original absolute expiry. Authority-changing actions revalidate the session and assurance epoch at commit so a concurrent expiry or revocation wins. There is no pre-expiry warning. The first attempted action after expiry is rejected server-side, sends the interface to the administrator login page, and displays a session-expired message without preserving authority from the old session.

Ordinary operational actions such as dashboard use, individual role review, booking support, and enforcement decisions do not repeatedly request TOTP. Creating or revoking an administrator, granting or transferring owner authority, changing administrator authentication factors or recovery codes, changing the organizer credential, or confirming a bulk professional/representative authority change requires a password-plus-TOTP step-up when the session's last full MFA proof is older than 60 minutes. Bulk step-up is bound to the exact immutable preview/change-set hash and cannot approve changed rows. A successful step-up remains bound to the same account and session; it is not a new login and it cannot outlive either session timeout.

Administrator password verification, TOTP seed custody, recovery-code verification, retry limits, session rotation, and secret rotation must use current security practice. A successfully accepted TOTP timestep cannot be replayed for another login, enrollment, recovery, or step-up within its accepted clock-skew window; verification and replay state commit atomically.

Administrator recovery uses these explicit factor rules:

- Loss of the TOTP device requires the current password plus one unused recovery code before binding a new authenticator.
- Forgotten password requires mailbox OTP plus either the current TOTP or one unused recovery code.
- Interrupted, expired, or revoked activation requires the owner to issue a new invitation; issuing it invalidates the prior activation artifacts.
- Loss of every applicable factor, especially for the only active owner, requires an audited deployment-level break-glass operation; there is no web control that bypasses MFA.
- Every successful credential recovery is a new full authentication with a new eight-hour absolute session lifetime. It revokes the administrator's other sessions, invalidates the replaced authenticator and old recovery-code set, sends a security notification through a surviving channel, and issues a new recovery-code set once.

The complete administrator credential state uses a versioned recovery epoch. One atomic recovery transaction verifies and consumes the required factor, replaces credentials, invalidates the full old recovery-code set, advances the epoch, revokes sessions, creates exactly one new code set and session, and writes audit/outbox intents. Concurrent or replayed recovery attempts against the prior epoch grant nothing.

Deployment break-glass is not an Owner/Admin application capability. A separately authorized `deployment operator` executes it through a deployment tool or CLI with no reusable web bypass. For the course MVP, this is a trusted project operator with server-deployment access; after institutional handoff it is a university-designated IT operator. One authorized operator is sufficient. Each execution records the incident reason and approval evidence, exact target account and recovery epoch, and a one-time execution identifier; it revokes prior sessions and factors, permits only bounded re-enrollment, and correlates every result in the security audit. An authenticated owner may request support, but a locked-out sole owner is not required to authenticate before the deployment operator can execute the documented recovery.

Sole-owner mailbox replacement uses a distinct one-time deployment ceremony rather than ordinary factor re-enrollment. The deployment command first creates a durable `sole-owner-replacement-pending` record and a new-email administrator in `pending-activation`, with no application authority. The intended replacement then completes mailbox proof, password setup, TOTP enrollment, first-code verification, and recovery-code acknowledgement across the ordinary multi-request activation flow. The ceremony expires after 24 hours and any replacement, cancellation, account/epoch change, or failed eligibility recheck invalidates it.

Only the final commit is one atomic owner-authority-epoch transition. It compare-and-sets the exact live ceremony, one-time execution ID, unexpired deadline, unchanged predecessor/owner/recovery epochs, completed target MFA state, and all account-level role-union prerequisites; it then activates the replacement as owner and disables the predecessor account and every attached role in the same commit. A stale or losing ceremony grants no authority. The last-usable-owner invariant is preserved throughout, and the audit binds both immutable account IDs, the unchanged predecessor email, incident reason, approval evidence, recovery/owner epochs, operator identity, and one-time execution ID.

The course MVP does not require users to authorize their personal Calendar; the central `system organizer` creates the event. Leaders, mentors, and investors use account-verified addresses; non-account members use approved active-roster addresses whose trust state remains distinct from mailbox verification.

Initial role activation policy:

- A prospective leader claims an approved active `leader` roster row by proving control of that row's exact email through OTP. The approved roster is the trusted assignment source; `member_student_id` is an identity-binding attribute rather than a reusable authentication secret. A verified account receives team-representative authority only when all authorization predicates hold: active account, approved current roster revision, active member row, `leader` role, immutable account binding, and representative grant state `active`. `unclaimed` and `blocked` rows never authorize representative actions. The approved email may be an FPT or external address because official school rosters can contain both.
- A lecturer participates through the mentor product role; lecturer is a mentor profile subtype rather than a separate scheduling actor.
- A prospective mentor or investor may self-register by proving mailbox control through OTP. The resulting active account has no professional authority and receives a resumable `profile-completion-pending` draft. Valid draft fields can be saved and resumed; administrators cannot review it until the applicant explicitly submits a complete application into `requested`. The applicant may abandon the draft without deleting the underlying verified account.
- Mentor and investor roles require administrator approval before the user can appear in matching results, receive proposal access, or accept invitations. A role application records the person's identity and contact details, organization/title, professional biography, expertise or industry taxonomy selections, mentoring or investment interests, and supporting evidence or links needed for administrator review.
- One verified account may hold separately approved mentor and investor profiles and may also hold an administrator or one active-group leader relationship. Every ordinary login with more than one valid context leads to an explicit context selector; the chosen role and group remain visibly labelled and can be switched deliberately. Work dashboards stay separate, while a combined notification inbox may show multiple contexts only when every item identifies both role and group where applicable. Administrator authority is available only through the separate administrator entry point. No action implicitly crosses contexts, an administrator cannot self-approve a professional role, and a professional profile cannot match with a group represented by the same human account.
- Mentor and investor approvals do not expire automatically in the course MVP. They remain active until an administrator revokes them, the account is disabled, or an applicable sanction denies the capability.
- Rejected or revoked applicants see the role-specific state and administrator reason. They may submit a new application only after an authorized administrator reopens that role application.
- Email verification proves mailbox control, not professional identity, expertise, investment authority, or university affiliation beyond the verified domain.
- Role changes, approval, rejection, revocation, and enforcement-derived access changes are auditable administrative actions.

When an FPT address is used, the domain comparison must use the exact canonical domain, not a suffix or display string. In the OTP-only MVP, mailbox verification for that exact address is the available email-domain signal; it does not provide a Google Workspace hosted-domain identity assertion. Domain ownership remains a limited identity signal rather than the source of group authority; the approved roster and verified address binding control representative activation.

Mentor and investor role assignments use explicit lifecycle states: `invited`, `profile-completion-pending`, `requested`, `active`, `rejected`, and `revoked`; active approvals do not automatically expire. Self-registered applicants use `profile-completion-pending` until explicit submission into `requested`, while bulk-pre-approved invitees progress through `invited` and `profile-completion-pending` before activation without a second approval. Account state, role-assignment state, and sanctions remain separate so rejection, administrative revocation, account disablement, and temporary or indefinite sanctions cannot be conflated. Sanction records are the authoritative cause of temporary or indefinite access denial. Effective authorization is derived from the actor account, requested capability, immutable product-entity subject, the actor's active relationship to that entity, the authenticated entry point and assurance level, and all active sanctions. A group sanction disables only capabilities exercised for that `group_id`; it does not disable unrelated account capabilities. Current effective access is checked on every privileged action rather than trusted only from cached session claims.

Authorization is deny-by-default and relationship-aware. Server-side checks combine active account state, active role, team membership or ownership, invitation/meeting relationship, lifecycle state, and scoped administrator capability. Object identifiers and UI visibility never substitute for authorization.

The system must prevent self-asserted representative, mentor, investor, or administrator roles from becoming active without their required roster, review, invitation, and authentication evidence.

Email verification does not guarantee future message delivery. Transactional email requires authenticated sending configuration, bounce/failure tracking, and bounded retries. In-application notification is a durable fallback only for an already authenticated account; it cannot recover a user who needs the failed email OTP in order to sign in.

The pre-authentication OTP interface uses uniform messaging, a safe resend countdown, bounded attempts, delivery troubleshooting, and a non-enumerating support route. If the immutable primary mailbox becomes permanently inaccessible, the ordinary account is not recoverable in the course MVP. A group uses the representative-transfer workflow.

Permanent mailbox loss is resolved once at the account level after inventorying every attached role and relationship. The disabling transaction may proceed only after the union of their authorization workflows has approved the consequence: an owner authorizes any admin/owner predecessor change, a leader relationship completes an approved representative transfer or explicit no-representative roster revision, and an ordinary admin may deactivate professional grants only within the admin capability matrix. The final account-level transition atomically disables authentication, revokes sessions and pending OTP artifacts, and deactivates every remaining current role grant reachable through that account.

For mentor/investor replacement, an admin verifies the person's new application and supporting professional evidence after those account-level prerequisites are satisfied, then opens a fresh role application for the new verified email. A non-authorizing audit predecessor link prevents duplicate active profiles without moving sessions, role authority, historical actor ownership, or prior records; every surviving role must be reapplied for from the replacement account.

For an admin/owner mailbox loss, another active owner authorizes the account-level transition and invites a replacement account at the new email, subject to any representative-transfer requirement for an attached leader relationship. If the inaccessible account is the only owner, replacement uses the dedicated sole-owner deployment command. A still-valid session never authorizes self-service email migration.

### Bulk Mentor and Investor Provisioning

To avoid individually approving a large initial university cohort, an administrator may download a versioned CSV or Excel template and import lecturers/mentors and investors in bulk. Each row carries one role operation for the intended email plus identity and contact fields, mentor subtype where applicable, organization/title, biography, expertise or industry taxonomy selections, mentoring or investment interests, and approved supporting-reference fields. A dual mentor/investor approval uses two linked rows with the same normalized email and distinct role values; this is a permitted role combination, not a duplicate conflict.

A successfully confirmed administrator import is the professional-role approval decision for its valid rows, so no second per-person approval is required. It creates a pre-approved `invited` role assignment rather than an active login:

1. The system sends a single-use invitation token valid for seven days to the exact imported email.
2. The recipient proves mailbox control through OTP.
3. The recipient reviews and completes any mandatory profile fields not supplied by the institution.
4. Only then do the account and pre-approved role assignment become `active`.

The administrator-confirmed import is the course-MVP eligibility source; no automated university personnel/departure feed is required. Its pre-approval remains claimable for 30 days unless revoked or superseded. An authorized admin may resend or replace an expired seven-day invitation token within that window without re-importing; replacement invalidates prior tokens. After 30 days, the admin must reconfirm eligibility through a new preview. A newer import, manual revocation, departure decision, sanction, or identity/email collision invalidates affected outstanding invitations. Activation atomically rechecks the exact versioned row grant, claim window, current account/role state, sanctions, and supersession state.

If the email already belongs to a verified account, successful claim attaches only the newly invited role assignment and never creates a duplicate account. Invalid rows do not activate. The import provides row-scoped diagnostics and supports partial success for independent valid rows, while truly contradictory roles, identity/email collisions, and updates affecting an existing active profile form atomic conflict components that require administrator resolution. The immutable source file hash, normalized preview, approver, committed rows, blocked rows, preapproval expiry, and invitation outcomes are audited. One authorized admin confirmation is sufficient in the course MVP.

## Group Representative Provisioning

The course MVP authorizes exactly one representative account per group while retaining a non-login roster of all group members.

- For matching, meetings, feedback, reports, and enforcement, a student/startup group is one aggregate participant identified by immutable `group_id`; its roster members are internal constituents, not separately managed product participants.
- The account belongs to the individual representative; groups never share a generic username, password, OTP mailbox, or Google identity.
- The representative acts on behalf of the group and may act only for the assigned group.
- One human account may represent at most one active group in the course MVP. The same person may appear as a non-login member in other rosters without receiving authority for those groups. This invariant is enforced by an account-global unique active-representative assignment or equivalent account-scoped lock in the same transaction as the group authority-epoch swap; concurrent claims for different groups cannot both succeed.
- Other group members do not need application accounts in the MVP. Every active roster member automatically receives the meeting notification and Calendar invitation without receiving application authorization. Whether their attendance is mandatory remains an explicit policy decision; the leader remains the only application-authorized representative.
- Administrator replacement of a representative is an explicit, audited transfer with a 48-hour claim window. During a pending claim, no two representatives have simultaneous authority. Successful claim by the new leader atomically revokes the former representative grant and activates the new one.
- Requests, proposals, invitations, meetings, feedback, and group-visible history belong to immutable `group_id`. The new leader can therefore see and manage all permitted existing group work after activation; historical actions continue to identify the actual former actor.
- A former leader who remains on the active roster becomes a non-login member and retains no group application access. Their account record remains for audit and may still authenticate only for an independently active role or another group assignment. Removing the person from the active roster excludes them from notifications for meetings created after that approved roster revision.
- A sanction against a group applies to the `group_id` as a whole rather than separately sanctioning individual roster members. Representative transfer does not evade or clear a group sanction.
- Ban, withdrawal, duplicate assignment, representative transfer, and group dissolution must have deterministic effects on draft requests, pending invitations, confirmed meetings, proposal access, and notifications.

Representative eligibility and the non-login member roster are provisioned from an approved CSV roster. An administrator may import an official school roster directly. A prospective group leader may upload a roster submission, but it remains non-authoritative and grants no access until an administrator approves it.

The group owns its requests, proposals, invitations, and meetings through an immutable internal `group_id`; the representative is an authorized actor, not the owner of group data. An active group contains at least two active roster members, exactly one of whom is the active leader. `group_code` is a governed external key: an administrator may correct it through an audited workflow without changing `group_id`; the prior code remains reserved as history and cannot be reused. Historical records retain immutable actor IDs and the relevant group metadata snapshot.

A group is long-lived across requests and course periods until an administrator explicitly soft-dissolves it. Dissolution revokes group authority, closes drafts and pending invitations, cancels future meetings through the ordinary cleanup/notification workflow, revokes future proposal grants, and preserves historical requests, meetings, feedback, sanctions, appeals, actor provenance, and the immutable `group_id`. Hard deletion is not a course capability.

### Roster Templates

The interface provides two downloadable, versioned roster templates:

- Canonical UTF-8 CSV with exact headers and one member per row.
- User-friendly `.xlsx` shaped like common university group sheets.

CSV is the canonical import contract and normalized internal representation. `.xlsx` is an input adapter; it must be mapped, previewed, and normalized into the same canonical roster change set before validation or approval.

Initial logical fields:

- `schema_version`
- `group_code`
- `group_name`
- `project_name`
- `member_student_id`
- `member_full_name`
- `member_role`
- `member_email`
- `subject_code`
- `supervisor`
- `cohort_or_class`
- `member_status`

The exact schema will be finalized in the PRD. Each active group must contain exactly one normalized `leader` role and at least one active `member` row. `group_code` must be repeated on every CSV row; spreadsheet merged-cell blanks are not valid CSV grouping semantics. Member count is derived from active rows rather than trusted from a separate `team_size` field.

`member_student_id` and `member_email` require explicit uniqueness/conflict rules. A roster email may be `@fpt.edu.vn` or an external address if present in the approved source.

### Excel Adapter

The `.xlsx` adapter:

- Accepts `.xlsx` only; it does not accept `.xls`, `.xlsm`, macros, embedded executable content, or external data connections.
- Validates ZIP/OOXML signatures, content types, and relationships against an allowlist before cell parsing; rejects VBA, OLE/embedded packages, external links/connections, DDE-style references, and unexpected executable content.
- Rejects DTD/entity declarations, disables XML entity resolution, canonicalizes package-part names, and rejects absolute/traversal paths, duplicate normalized entries, case-conflicting parts, and ambiguous relationship targets.
- Enforces compressed/uncompressed size, compression ratio, entry count, XML, shared-string, style, worksheet-dimension, cell, merge, and parse-time limits before and during normalization.
- Always requires explicit selection of one visible worksheet and one bounded source table/range.
- Displays explicit source-column to canonical-field mapping.
- Requires every mandatory canonical target exactly once; prohibits ambiguous target duplication and unrelated source-column reuse. Adapter-generated constants such as `schema_version` must come from versioned, visible rules in the transformation manifest and may never infer a missing authority-bearing field.
- Rejects formula cells in every mapped or fill-down source field, regardless of cached value.
- Requires identity, role, status, code, name, and email fields to originate as permitted literal text; rejects lossy numeric/date/boolean coercion.
- Detects merged group-level cells and proposes bounded fill-down only under a supported layout grammar with aligned merge ranges, explicit member-row bounds, source anchors, and no overlapping, leading-blank, or cross-group inference.
- Flags ambiguous leading blanks, inconsistent group boundaries, hidden rows/columns, duplicate headers, conflicting repeated metadata, and unsupported cell types.
- Shows the normalized row output before the ordinary roster validation preview.
- Never silently converts an ambiguous school sheet into authoritative data.

Hidden, very-hidden, filtered-out, or outline-collapsed worksheets, rows, and columns are not eligible import sources in the MVP. If any selected or mapped source range contains such content, normalization fails closed and instructs the uploader to produce a fully visible, explicit sheet.

The immutable Excel transformation manifest binds raw workbook SHA-256, worksheet relationship ID and displayed name, visibility metadata, selected range, exact column mapping, every fill-down decision and source cell, ignored sheets/columns/rows, warnings, adapter/parser version, canonical schema version, and canonical row-output hash. The approving administrator sees this provenance and approves the transformation plus resulting roster operations as one change set.

### Import Workflow

1. Administrator or prospective leader downloads the current CSV or Excel template.
2. Administrator imports an official roster, or the prospective leader submits a completed roster for approval.
3. For Excel, the uploader selects a worksheet, confirms column mapping, and reviews the normalized canonical rows.
4. The server parses and validates without applying changes.
5. The interface shows a preview with valid rows, invalid rows, duplicates, conflicts, and proposed creates/updates/deactivations.
6. An authorized administrator explicitly approves and confirms the validated change set; a leader submission cannot self-activate.
7. The uploader explicitly selects `snapshot` or `delta`; the mode is part of the immutable preview and is never inferred from file contents.
8. The system stores an audit record and a downloadable row-level error report.

`snapshot` represents the complete intended active roster for an explicitly named group scope. Omitted current rows become proposed deactivations only after the entire scope normalizes, validates, previews, and receives administrator confirmation. An official administrator import may confirm directly; a leader-submitted snapshot remains a proposal requiring administrator approval.

`delta` contains explicit `add`, `update`, or `deactivate` operations and never derives a removal from omission. It may be submitted by an administrator or by a leader for the leader's group; leader submissions remain pending until administrator approval. Both modes use the same authorization, preview, conflict-component, atomic commit, staleness, error-report, and audit rules.

Validation includes schema version, exact headers, encoding, required values, normalized email, exact domain rules, size/row limits, duplicate detection, existing-assignment conflicts, and protection against spreadsheet-formula injection in previews and exported error files.

Validation errors are grouped by immutable source-block diagnostic ID, annotated with recoverable but untrusted group/team labels, and correlated to an existing `group_id` only after unambiguous validation. Reports include source format, worksheet, row/cell address, canonical field, error code, human-readable explanation, and corrective action. File-level or unattributable errors identify the uploader rather than falsely assigning a team. Error reports never expose another team's confidential proposal or unnecessary personal data.

No invalid group may be partially activated. A multi-group import uses partial success by independent conflict component. An isolated group is a one-group component; no operation may split a group or a connected conflict component.

Before canonical validation, each source group block receives an immutable diagnostic ID and source row/range provenance. Submitted group codes and labels are treated as untrusted display values; missing, duplicate, or malformed group codes never merge distinct source blocks. File/schema errors have a separate file-level section.

Any error in a group's member rows, repeated metadata, identity binding, leadership invariant, or intended operation blocks every create, update, transfer, and deactivation for that resulting group state.

Each diagnostic report is bound to the immutable import/change-set ID, raw source hash, transformation manifest, canonical output hash when available, adapter/schema version, base roster revision, generation time, and expiry. It cannot be reused as approval input.

Roster administrators receive a scoped batch diagnostic view. Team-facing reports are separate, group-scoped, masked, time-limited artifacts with no raw cell values by default; access and downloads are authorized and audited.

In `snapshot` mode, omission-based deactivation is allowed only when the entire declared group scope normalizes and validates successfully. Invalid or unattributable source blocks suppress destructive omission processing.

Cross-group uniqueness and authority conflicts form conflict components. Connected groups are either rejected together or committed atomically according to the selected policy; commit order must never decide which group receives authority.

The preview binds a deterministic conflict graph built from a versioned constraint set and locked base revision. Its manifest includes sorted component membership, submitted operation nodes, read-only current-state anchors, edge reasons, component operation hashes, and a graph hash. An out-of-batch authoritative group can block a submitted component but is never modified without an explicit approved operation.

If any relevant concurrent change can alter graph membership or a bound read-only dependency, the whole change set becomes stale and requires a new preview. Confirmation never recomputes and applies a different graph.

Each valid independent component commits atomically. A blocked or failed component retains its prior authoritative roster revision. Notifications are emitted only for committed components through a durable post-commit mechanism.

Each component has a stable execution identity derived from the change-set ID, graph hash, and component operation hash. The component transaction atomically writes the authoritative roster revision, authority grant changes, terminal execution ledger, append-only commit audit, and deduplicated notification-outbox intent. Retrying skips already committed component ledger entries and cannot apply them twice.

The final batch result separates immutable attempt outcome (`validation-blocked`, `conflict-blocked`, `committed`, `rolled-back`, `stale`, or `failed`) from retry disposition (`same-change-set`, `new-preview-required`, or `not-retryable`). It also reports authoritative roster revision IDs, unchanged prior revisions, idempotent retry semantics, and notification status.

Every validation, confirmation, blocked, stale, failed, rolled-back, and committed attempt produces an append-only audit event bound to the change-set and component execution identity; only a committed attempt creates a new authoritative roster revision.

The preview is an immutable server-side change set bound to the normalized file hash, schema version, base roster revision, proposed operations, expiry, and an idempotency key. Confirmation revalidates under concurrency control and rejects a stale preview rather than applying a different result.

An imported assignment is initially unclaimed and binds to one immutable internal account ID only after the configured identity evidence succeeds. Contradictory student-ID, email, or provider-identity mappings enter an administrator resolution queue and are never silently merged.

Every roster revision records its source type, authenticated submitter, academic context, source hash, base authoritative revision, approval evidence, and approver. A leader submission is a proposed diff and cannot silently replace a higher-trust official roster.

The exactly-one-active-leader rule is validated against the resulting group state, combining current data and the proposed change set under a locked revision. Leader demotion and promotion are one indivisible per-group operation.

`roster_leader` and application authority are separate. A leader row may be `unclaimed`, `active`, or `blocked` depending on whether the corresponding verified account has claimed the assignment.

Group-level fields such as `group_name`, `project_name`, `subject_code`, `supervisor`, and `cohort_or_class` must normalize to identical values across all rows for a group. Conflicts block the whole group rather than selecting a value by row order.

Changing which person has `member_role = leader` is classified as a representative transfer, displayed separately in preview, and uses the same verified, conflict-checked, audited transfer operation as a manual change. Each group has a monotonic representative-authority epoch and at most one live transfer ID bound to the exact roster revision, target assignment, email, and OTP purpose.

The claim window is 48 hours. While it is pending, representative mutations fail closed and time-sensitive cancellation or support requires admin handling. An admin may resend a fresh claim token within the unchanged window, cancel the transfer, or approve a different replacement. Expiry, cancellation, replacement, or a newer roster revision invalidates every earlier claim artifact. Expiry or cancellation is non-restoring and leaves the group visibly without representative authority; restoring the former leader or selecting another requires a new explicitly approved roster revision.

Successful OTP claim by the new leader atomically revalidates the live transfer and advances the authority epoch while activating the new grant and revoking the old grant. Every representative mutation captures and revalidates the same epoch at commit, so work admitted for the former leader cannot commit after transfer. A differing email never mutates the immutable primary email of an existing account; it creates or binds a distinct assignment through the applicable claim or collision-resolution workflow.

Bulk representative provisioning requires a dedicated administrator capability, the server-side preview and explicit confirmation, self-assignment prevention, and complete audit. A second administrator is not required in the course MVP.

Each candidate invitation binds the approved roster revision and participant count shown to the mentor or investor. Acceptance atomically compares that revision/count under concurrency control and creates the immutable provisioning attendee snapshot from the same revision. Any participant-affecting mismatch makes the invitation stale and requires a revised proposal and new acceptance; no resource allocation begins from the old acceptance. The leader cannot exclude an active member from meeting notification.

An administrator-approved active roster is sufficient authority to send meeting notifications to its listed member emails, including approved external addresses. Roster emails retain a trust state such as `account_verified`, `official_roster`, `leader_submitted`, or `mailbox_verified`. Before explicit support escalation, routine member delivery failures and bounces are visible only to the group leader; administrators may see non-identifying aggregate delivery metrics but receive the scoped recipient record only after the leader or mentor/investor opens support.

The first message to a non-account roster address includes a minimal privacy/source notice and a signed, non-enumerating correction/report-abuse path. It identifies the group source without exposing the rest of the roster or granting application authority; corrections enter the approved roster-change workflow and are audited.

The leader can view the group's imported active and inactive member roster and submit additions, removals, or corrections through the same validated roster-change interface. A leader-submitted change remains non-authoritative until administrator approval. Every newly accepted meeting snapshots the latest approved active roster: added members receive later meeting logistics, while removed or inactive members do not. An already-confirmed meeting preserves its immutable attendee and delivery-address snapshot rather than silently reconciling a later roster revision. Address corrections apply only to newly accepted meetings; the platform does not replace Calendar guests or resend confirmed-meeting access to a corrected address.

Calendar RSVP, attendance count, and external event actions are non-authoritative signals in the course MVP. Member declines or incomplete attendance do not cancel, invalidate, reschedule, or change the meeting lifecycle or room allocation.

## Proposed Value

- Reduce manual coordination between teams and mentors/investors.
- Avoid irrelevant introductions by matching domain, expertise, and investment interests.
- Convert a recommendation into a mutually accepted and scheduled meeting.
- Preserve cancellation reasons, attendance outcomes, and meeting notes for follow-up.
- Support both online and university-room meetings through one workflow.

## Scheduling Model

The default availability matrix is six days per week, Monday through Saturday, with four slots per day.

This `4 x 6` shape is a default configuration, not a permanent business constant. Administrators may change:

- Active days
- Number of slots per day
- Slot start time
- Slot end time
- Effective date range
- Whether a slot is available for online meetings, in-person meetings, or both

Every slot must have an explicit start and end time. Existing bookings must remain historically stable when administrators change future slot definitions.

The course MVP does not require mentors or investors to maintain a recurring availability calendar. Matching first identifies the right person; scheduling is negotiated when that person receives an invitation.

For each invitation, the group may select any number of slots it can genuinely attend from the administrator-defined matrix. There is no numerical slot limit, but every offered slot must:

- Start at least 48 hours after the invitation is dispatched
- Fall within the next 30 calendar days
- Reference an immutable active slot-version
- Be supported by the group's current request and meeting-mode constraints

The business workflow imposes no arbitrary count cap, but the payload is bounded by the finite set of deduplicated active slot-version IDs inside the 30-day horizon and by a safe technical request-size limit. The UI groups slots by date and schedule time zone, provides calendar/list filtering and a concise selection summary, and remains usable by keyboard and screen reader.

Offered slots express genuine group availability but are not exclusive reservations. The mentor or investor may accept one offered slot, counter-propose other allowed slots, or reject the invitation.

## Request Information

A student/startup team provides:

- Project/topic name
- Domain
- Short description
- Google Drive link to the detailed proposal
- Requested participant type: mentor or investor
- At least one group-supported meeting mode from the currently deployment-enabled set
- Acceptable meeting slots within the 30-day booking horizon

The request snapshots the supported-mode set and source capability version. If a selected mode is disabled before dispatch or final acceptance, it is removed during revalidation; an empty intersection blocks dispatch/finalization and requires the leader to revise the request rather than silently choosing another mode.

Accepted proposal target formats:

- `.doc`
- `.docx`
- `.pdf`

The application does not receive or store proposal bytes and does not call the Google Drive API. It performs only strict syntactic validation that the submitted URL is a supported Google Drive file link; it never server-fetches the submitted URL. Immediately before dispatch, the UI shows concise sharing instructions and requires the leader to affirm: the Drive target is a `.doc`, `.docx`, or `.pdf`, `Anyone with the link - Viewer` is enabled, and the exact proposal will not be changed after dispatch. Native Google Docs links are rejected with an instruction to export/upload a `.docx` or `.pdf` to Drive first. This acknowledgement is a responsibility declaration, not technical proof of permission, type, content safety, or future availability.

At first candidate dispatch, the system creates an immutable `proposal_declaration_id` containing the canonical link, leader acknowledgements, actor, and dispatch timestamp. The stored declaration and link are immutable for that matching request; external content continuity is leader-attested and unobserved, not a platform-verifiable proposal version. An invited mentor or investor may open the external link while the invitation relationship authorizes access so they can study the proposal or use their own analysis tools.

A candidate may submit `proposal-link-problem` with `inaccessible`, `wrong-format`, `content-changed`, or `unsafe-or-unexpected`, plus an optional note. The report pauses the current invitation in `proposal-problem-review`, snapshots its remaining deadline, notifies the leader, and routes the issue to authorized admin support. Candidate reliability and non-response metrics are unaffected. Responsibility for the declared link/content remains with the leader/group. The course build does not prescribe a complex adjudication engine: the admin may dismiss the report and resume the remaining invitation time, close it as a group-caused proposal failure, or take an ordinary support/enforcement action with a reason. The leader may restore sharing permission on the same Drive item but may not replace the link or change the proposal content. Before final slot acceptance, if the same item cannot be restored, the group must withdraw the request and create a new one.

Each invitation permits at most one active problem report and at most one deadline-pausing review for the same `proposal_declaration_id + candidate_id`. The review has a server-authoritative 24-hour administrator deadline. Dismissal/resolution may resume the saved phase with its snapshotted remaining response time only after removing any offered/counter-proposed slots that no longer satisfy lead-time, horizon, sanction, or schedule rules; if no valid slot remains, the invitation closes as group-caused `proposal-unavailable`. If no admin decision commits before the review deadline, the same group-caused closure occurs automatically. Later duplicate reports are preserved and shown to admin but cannot repeatedly pause the invitation.

If proposal access fails after final slot acceptance, the request cannot be withdrawn and the immutable proposal reference cannot be replaced. The meeting remains scheduled, both sides see `accepted-proposal-unavailable`, and support/admin escalation is available. The 30-day post-terminal visibility rule is therefore a best-effort application entitlement to the declared link, not a guarantee that the external item remains usable.

Rejected, expired, or withdrawn invitation access is hidden immediately. An accepted mentor/investor retains in-application access until 30 calendar days after the final authoritative meeting end or terminal cancellation in the accepted pairing's linked recovery/replacement chain, after which the platform hides the link. Cancelling an original meeting solely to create a recovery replacement does not start the clock; if recovery closes with no replacement, the recovery-chain terminal closure does. The Drive file remains owned and controlled by the group; hiding or revoking access in the application cannot invalidate a copied Drive URL, delete a downloaded copy, or delete/change permissions on the source file. The UI discloses this limitation and the trust-based immutability rule to the group and shows a cumulative recipient disclosure ledger before each sequential invitation. Recipients see the permitted purpose, confidentiality expectation, 30-day application-access window, external-link behavior, and audit notice before opening. Administrators may see the link only through a separately authorized operational or enforcement purpose.

## Matching and Selection

The system generates ranked candidate options based on:

- Mentor expertise or investor interest
- Project domain
- Active/accepting role status
- Historical response reliability as a supporting operational signal
- Additional ranking factors to be defined in the PRD

The system shows at most five ranked candidates per result page/batch, with a user-visible explanation of domain/expertise/interest fit. It does not exclude an otherwise strong candidate merely because the candidate has not predeclared availability.

The group may select one option or leave without selecting. Each `MatchingRequest` may have only one active `CandidateInvitation` at a time. The sequential invitation rule avoids multiple mentors or investors accepting the same request; after rejection, withdrawal, expiry, or conflict, the group may select another candidate.

Each request maintains an attempted-candidate set with terminal invitation provenance. The same `MatchingRequest` does not return a previously attempted candidate; after one batch is exhausted, the next eligible candidates may be surfaced. Creating a genuinely new `MatchingRequest` starts matching from the beginning, so a previously seen candidate may appear again and can decide whether to accept, reject, or counter-propose under the new request. A new invitation always drops invalid/too-near/inactive slot versions, requires the group to reconfirm or add a current offered set, and snapshots only slots that still satisfy the invitation-relative 48-hour and 30-day rules.

Fresh matching does not erase cross-request abuse controls. A group–candidate interaction ledger records prior invitation outcomes across request IDs:

- After candidate rejection, true candidate non-response expiry, group withdrawal after successful dispatch, or group counter-response timeout, that group cannot dispatch another invitation to the same mentor/investor for seven calendar days.
- From any received invitation, the mentor/investor may opt out of invitations from that group for 30 calendar days.
- During a cooldown or opt-out, matching may explain that the candidate is temporarily unavailable to the group, but proposal access and invitation dispatch remain disabled.
- An authorized administrator may override the system-authored seven-day cooldown with a required audited reason. A candidate-authored 30-day opt-out may be lifted early only with authenticated consent from that mentor/investor; admin cannot silently override it.

Cooldown/opt-out checks use canonical group and mentor/investor entity IDs, server-authoritative deadlines, outcome provenance that excludes pre-delivery/system-caused closure, and atomic dispatch guards so creating duplicate requests cannot bypass them.

The selected mentor or investor can review:

- Project/topic name
- Short description
- Declared external proposal link, subject to the invitation-scoped, best-effort 30-day post-meeting visibility policy
- Every group-offered slot
- Relevant team information

Within 36 hours of dispatch, the mentor or investor may:

- Accept one offered slot
- Counter-propose any number of valid slots from the same administrator matrix and 30-day horizon; every counter-proposed slot starts at least 24 hours after the counter-proposal is submitted
- Reject with a structured reason and optional note

Structured rejection reasons include expertise mismatch, lack of investment/mentoring interest, no workable time, current workload, and other. An invitation persists a server-authoritative `phase`, `phase_version`, and `phase_deadline`. In `pending`, the candidate deadline is 36 hours after dispatch. A valid counter-proposal atomically changes the invitation to `counter-proposed`, increments the phase version, snapshots and hashes the counter-proposed slot set, invalidates the old expiry intent, and replaces the deadline with a group-response deadline 12 hours after counter-proposal submission. No meeting exists until one exact slot is mutually accepted.

Rejecting a counter-proposal transitions the invitation to terminal `rejected` with group-actor provenance and a `counterproposal-declined` reason. The original offered slots do not reopen, negotiation does not continue inside that invitation, and the group may immediately choose another candidate.

Every response, rejection, counter-proposal, acceptance, and expiry transition uses compare-and-set on the current phase, phase version, phase deadline, and invitation version under server time, with an idempotency key. Expiry wins when `now >= phase_deadline` unless a valid response committed first. A pending-phase timeout records candidate non-response; a counter-proposed-phase timeout records `group-counter-response-timeout` and never harms candidate reliability.

Problem-review entry, admin resolution, resume, and deadline closure use the same compare-and-set/idempotency model over invitation state/version, source phase/version, saved remaining duration, review deadline, proposal declaration, active problem-report ID, and current valid-slot set. While in `proposal-problem-review`, ordinary invitation acceptance, rejection, counter-proposal, and expiry workers cannot commit.

Response reliability counts only an invitation that was successfully delivered, remained actionable for its complete candidate-response window, and ended through candidate response or true candidate no-response expiry. Group counter-response timeout, group withdrawal, stale/conflict, enforcement, delivery failure, and system invalidation are excluded or reported separately. The system records response status, response time, consecutive true non-responses, expiry history, and denominators in the administrator dashboard. These signals support university oversight but do not automatically create a violation or sanction.

Any invitation with a recorded `proposal-link-problem` interval is excluded from the candidate's complete-actionable-window reliability denominator unless the product can establish a full uninterrupted candidate-response window after restoration. If the link is not restored before expiry, the invitation closes with group-caused `proposal-unavailable`, not true candidate non-response; it does not harm candidate reliability or trigger the candidate non-response cooldown. The group-side incident remains visible for support and repeated-pattern review.

Hard eligibility and ranking are separate:

- Eligibility gates: requested participant type, active/accepting status, and a permitted relationship between the project domain and the candidate's expertise or interests.
- Ranking: relevance score among eligible candidates, with deterministic tie-breaking, a user-visible reason for each suggestion, and response reliability used only as a supporting signal rather than proof of professional quality.

Every initial suggestion card exposes its fit explanation. Choosing a candidate records that suggestion as `relevant`; skipping a candidate requires a quick `not-relevant` reason selected by the leader, with an optional note. Unevaluated cards remain distinct from negative feedback. The administrator dashboard reports top-result relevance as relevant selections/marks over evaluated suggestions in the initial result set and reports evaluation coverage separately so a low denominator cannot masquerade as quality. This is the course proxy for BO-01, not a production claim that the ranking is objectively correct.

The exact taxonomy relationship and scoring weights remain PRD decisions.

If all displayed candidates are rejected, expire, or prove unsuitable, the group may revise its criteria and run matching again or request administrator assistance.

If no suitable untried candidate exists, the request enters `waitlisted` for 14 calendar days. It stores authoritative `waitlist_started_at`, `waitlist_deadline`, and request version. It is re-evaluated when a relevant mentor/investor profile is approved or materially changes and may also be checked by a bounded scheduled job.

Rematch, reminder, withdrawal, and expiry use idempotent execution keys plus compare-and-set guards on the current `waitlisted` state, version, deadline, and sanction epochs. A successful re-evaluation atomically transitions the request to `pending-selection`, snapshots/ranks the eligible candidates, and notifies the group; it never auto-invites. At the exact deadline, expiry wins unless a successful transition committed first. Retry/catch-up after downtime cannot revive an expired or withdrawn request or duplicate notifications.

The group receives a midpoint reminder and a final reminder 24 hours before expiry. If no match is found, the request transitions to `expired` without automatic extension; the group may copy, revise, and resubmit it.

Before final slot acceptance, the group may withdraw a request at any time, including while waitlisted, because its scope changed, it found suitable support outside the platform, it no longer needs support, or for another reason. Withdrawal also withdraws every non-accepted invitation. An external match is recorded as an out-of-platform resolution and is not counted as a platform-confirmed meeting.

After final slot acceptance, the group must use meeting cancellation rather than request withdrawal. Group-, mentor-, or investor-initiated cancellation requires a structured reason plus optional note and is permitted only when submitted at least 12 hours before the authoritative meeting start instant. It cancels any in-progress provisioning through compensating cleanup, releases all reserved resources, and notifies affected participants. The cancellation and reason are visible in the administrator dashboard for the cancelling product entity so repeated creation/cancellation or unreliable participation can be investigated. Historical request, invitation, meeting, cancellation, and transition records remain available for authorized reporting.

Inside the final 12-hour cutoff, neither side can directly cancel. The group or accepted mentor/investor may submit one active versioned `LateCancellationRequest` for its side with a mandatory reason and optional evidence. The meeting remains scheduled unless an authorized administrator approves the request.

Approval compare-and-sets the request as `pending`, the meeting as still cancellable, the authoritative start as unchanged, and server time as strictly before that start. It records `late-cancellation`, atomically cancels/provisioning-fences the meeting, releases resources, transitions every other pending late-cancellation request for the meeting to `superseded-by-cancellation` linked to the winning request, sends one deduplicated urgent notification set to the immutable attendee snapshot, and updates both product-entity dashboard histories. Every submitted reason/evidence remains preserved for audit, while superseded requests never affect reliability or no-show metrics. Denial preserves the meeting and records the administrator reason.

At `now >= authoritative_start`, an automatic expiry transition wins, changes any still-pending request to `expired-at-start`, and permanently prevents later approval from retroactively cancelling the meeting. Approval, denial, and expiry are idempotent and serialize on request version, meeting version, and provisioning generation. Attendance and responsibility then use normal feedback/no-show.

## Meeting Mode

The appointment-finalizing acceptance or counter-proposal action is atomic: the mentor or investor accepts one exact slot and selects its meeting mode in the same committed action. The selectable set is the intersection of the modes declared by the group on the matching request, the modes enabled by the immutable administrator slot version, and the deployment's currently enabled provisioning capabilities:

- Online
- In person

The group does not confirm the mode again and must follow the mentor/investor selection. The candidate expresses mode consent by selecting from this intersection during finalization; no separate recurring or per-slot candidate mode-capability calendar is required. If the intersection is empty, the appointment cannot be finalized and the candidate must counter-propose or reject. The accepted slot, chosen mode, request/slot/deployment capability snapshots, and source versions are persisted together.

After the meeting is `confirmed`, the accepted mentor/investor may change the mode unilaterally only when server `now < authoritative_start - 12 hours`, with a mandatory structured reason. The group receives an immediate notification but no new approval step. From 12 hours until strictly before 6 hours before the start, only an authorized admin may change mode for a documented room, provider, or other operational incident. At `now >= authoritative_start - 6 hours`, the mode is immutable for every role; incident handling may cancel or use the existing recovery rules but may not change mode. A mode change never alters the accepted meeting time or expands beyond the persisted supported-mode intersection, and the existing cancellation rules remain available.

An elective `ModeChangeAttempt` is separate from `ProvisioningRecoveryIncident`. It is resource-safe, idempotent, and serialized on meeting version plus provisioning generation; cancellation wins any race. Online-to-in-person commits only after an eligible room is atomically reserved. It then updates the existing Calendar event to remove/suppress the Meet conference and publish the room while preserving event identity when the provider supports that safely; otherwise it creates and verifies a replacement in-person event, switches the authoritative external ID/generation, and only then cancels the old event. In-person-to-online commits only after a usable Calendar/Meet projection is provisioned, then releases the superseded room. Replacement commit, old-resource cleanup intent, authoritative logistics update, external revision/ETag evidence, stale-link suppression, and one deduplicated notification set use the same durable transaction/outbox boundary. If an elective replacement fails while the old resource remains usable, the confirmed meeting preserves its old mode/resource and no recovery incident is opened. Recovery opens only when the authoritative resource is actually unusable.

### Online

The platform creates a Google Calendar event and Google Meet link through a configurable `system organizer` Google Workspace account.

Every deployment exposes a versioned `online_provisioning` capability state: `unvalidated`, `central-enabled`, `delegated-enabled`, or `unavailable`. Online is included in future selectable-mode intersections only in an enabled state. A known deployment-wide capability failure removes online from future finalization rather than creating repeated per-meeting incidents; a transient failure after an enabled contract passed remains a per-meeting recovery incident. Central validation failure moves to the approved delegated mentor/investor authorization fallback; if neither contract is enabled, the product continues room-only and clearly reports online as unavailable.

For the course prototype, the preferred organizer is the student's university-provided account. The successful manual Calendar/Meet test establishes tenant UI capability but not application API capability. Architecture must test OAuth/API event creation and cleanup with disposable data. If the university tenant prevents the central organizer model, the documented fallback candidate is per-mentor/per-investor Google Calendar authorization; it is not silently added to ordinary login and is adopted only after Architecture records the failed central-account capability and integration trade-off. The organizer address must never be hard-coded, and deployment configuration must allow the university to replace it with an institution-owned account without changing domain behavior.

The course prototype may use the student's university account only with disposable demonstration data. A production handoff requires a dedicated, institution-controlled, least-privileged Workspace identity. Changing the configured organizer applies to future provisioning; it does not automatically transfer ownership of existing Calendar events, Meet spaces, or artifacts.

The mentor/investor and immutable student/startup attendee snapshot are added as explicit event attendees. Attendees may view the meeting logistics and guest list but may not modify the event, invite additional attendees, or forward invitations through product-granted permissions. Only the platform or an authorized administrator changes the attendee set.

Recording, transcription, and product management of Meet-generated artifacts are outside the course MVP. The platform creates the meeting link but neither requests, prevents, stores, nor manages those capabilities or external screen capture. Meeting emails contain a concise notice that recording/transcription is outside platform control and participants are responsible for obtaining any consent required by university policy. Meeting ownership, admission rules, host/co-host permissions, account departure, API quota, guest-permission enforceability, and concurrent meeting behavior still require validation in the target university tenant before architecture approval.

If automatic online provisioning or a required tenant capability fails for a meeting, the system opens the existing administrator recovery flow rather than globally disabling online mode. An administrator may provide a validated manual link or offer an available in-person room. The mentor/investor chooses the recovery mode from the valid supported options and the group is notified without a new mode-consent step. If neither recovery path succeeds, the meeting follows the bounded `ProvisioningRecoveryIncident` workflow. The system must not assume that creating concurrent links proves that organizer-absent concurrent meetings are operable.

Architecture approval requires a tested Workspace capability contract covering the authorization model, OAuth scopes or approved delegation, tenant-admin actions, organizer license, credential/token custody and rotation, quota, revocation recovery, event and conference creation, attendee delivery, admission behavior, host assignment, artifact ownership, and organizer migration for future meetings.

Before Calendar workflow Stories may be approved, a time-boxed Architecture spike must use the exact prototype account and intended application authorization path to create, read, update, cancel, and delete a disposable event with Meet and attendees; exercise refresh-token and cleanup behavior; and test the required organizer-absent/concurrent scenario. It records scopes, tenant actions, quotas, external identifiers/revisions, and failure evidence. Manual UI success does not satisfy this gate.

### In person

The platform allocates a room from an administrator-managed room pool. Allocation must prevent double booking.

If no room is available for the accepted slot, the platform proposes online. The mentor/investor must explicitly confirm that fallback; the group is notified and does not approve it again. The platform never changes mode silently.

## Core Domain Entities

The workflow distinguishes:

1. `MatchingRequest`: the team's need, project information, requested participant type, supported meeting modes, group-offered slots, and matching status.
2. `CandidateInvitation`: one sequential attempt to obtain approval from one mentor or investor, including the group's offered-slot set, any counter-proposed set, the current phase-specific response deadline, and response provenance.
3. `Meeting`: the mutually accepted appointment and its provisioned online or in-person resource.
4. `LateCancellationRequest`: a post-cutoff request for administrator approval without silently changing the meeting state.
5. `ProvisioningRecoveryIncident`: bounded administrator recovery and same-pair rescheduling after managed provisioning fails.

States from different entities must not be combined into one generic booking state.

## Lifecycle

Proposed `MatchingRequest` states:

1. `draft`
2. `matching`
3. `pending-selection`
4. `active`
5. `waitlisted`
6. `fulfilled`
7. `withdrawn`
8. `expired`

Proposed `CandidateInvitation` states:

1. `pending`
2. `counter-proposed`
3. `proposal-problem-review`
4. `accepted`
5. `rejected`
6. `withdrawn`
7. `expired`
8. `conflict`

Proposed `Meeting` states:

1. `provisioning`
2. `confirmed`
3. `provisioning-failed`
4. `awaiting-feedback`
5. `reported-completed`
6. `reported-no-show`
7. `completed`
8. `cancelled`
9. `no-show`
10. `outcome-disputed`
11. `insufficient-evidence`

Proposed `LateCancellationRequest` states are `pending`, `approved`, `denied`, `superseded-by-cancellation`, and `expired-at-start`.

Proposed `ProvisioningRecoveryIncident` states are `open`, `recovering`, `resolved`, `awaiting-reschedule`, and `closed-failed`.

`confirmed` means mutual acceptance and successful provisioning of the required Calendar/Meet event or room reservation. Google provisioning must be idempotent and persist external identifiers. Failures must be visible and reconcilable rather than producing a confirmed meeting with no usable resource.

Transient provisioning operations retry idempotently up to three times. Exhaustion transitions the meeting to `provisioning-failed` and immediately creates a versioned administrator-visible `ProvisioningRecoveryIncident` storing current state, incident version, recovery deadline, optional reschedule deadline, and a nullable unique replacement-meeting identifier. It does not split the accepted group–mentor/investor pairing or automatically return the request to candidate selection.

An authorized administrator may recover the same meeting by:

- Retrying the managed Calendar/Meet or room operation
- Attaching an approved meeting link created manually
- Assigning a verified available campus room outside the project's normal managed room pool
- Coordinating a new valid slot with both sides when the original time cannot be preserved
- Offering valid recovery modes for the mentor/investor to choose when the original resource cannot be supplied

Manual recovery records the administrator, resource type and identifier, source, reason, verification/attestation, timestamps, notifications, and audit correlation. A recovered slot requires authenticated acceptance from both the group and mentor/investor. A same-slot mode recovery requires authenticated mentor/investor selection and group notification, not group approval. Both are versioned operations and rerun their applicable final-acceptance, roster, sanction-epoch, time-lock, capacity, and attendee-snapshot guards.

An out-of-pool room uses a canonical manual-resource identifier plus an interval conflict lock and either an authoritative external reservation reference or a recorded verification source. Each recovery incident persists a typed failure cause and required capability set. A manual link must be unique to the meeting, use HTTPS and an approved provider, pass ownership/access validation without server-side fetching of an untrusted arbitrary URL, and demonstrate the specific failed capabilities for that meeting and attendee mix before confirmation. If those capabilities cannot be demonstrated, only an eligible in-person fallback selected by the mentor/investor or terminal recovery failure may proceed. Old and replacement resources are swapped through an idempotent compensation workflow.

The recovery deadline is six hours before the authoritative meeting start. Recovery success and the deadline worker compare-and-set the incident state/version under server time; the deadline wins at `now >= recovery_deadline` unless success committed first. The meeting becomes `confirmed` only after the accepted recovered resource is recorded successfully before that deadline and participants receive the updated logistics. Unresolved recovery remains visible to administrators and participants and cannot masquerade as a confirmed meeting.

If recovery has not succeeded at the six-hour deadline, the original meeting is cancelled with `reason = system-provisioning-failure`; all original holds and partial resources are released, both sides receive a no-fault notification, and the incident atomically enters `awaiting-reschedule` with a 24-hour reschedule deadline while preserving the accepted pairing. During that window, both sides may explicitly accept one new valid slot whose start is at least 12 hours after final mutual replacement-slot acceptance and which passes the same consent, roster, sanction, conflict, capacity, and reservation guards. A new meeting record is created rather than resurrecting the cancelled meeting.

Replacement acceptance and the closure worker compare-and-set the incident state/version under server time. Closure wins at `now >= reschedule_deadline` unless acceptance committed first. Winning acceptance atomically sets the unique replacement-meeting identifier, acquires ordinary acceptance locks, and transitions the incident to `resolved`; losing or late attempts allocate no resources. If no replacement slot is mutually accepted within 24 hours, the recovery incident transitions to `closed-failed`, the workflow closes without counting a delivered meeting or participant fault, and the group may create a new matching request.

Operational closure and product success are different:

- Workflow closed: the meeting reaches any terminal outcome.
- Meeting delivered successfully: the meeting is `completed` with the required outcome record.

After the scheduled end time, a confirmed meeting enters `awaiting-feedback`. The leader submits one feedback record on behalf of the group; the accepted mentor or investor submits a separate supply-side feedback record. Other roster members do not require accounts or submit application feedback in the course MVP.

Each feedback records at minimum:

- Whether the meeting occurred
- Whether the other side was absent or significantly late
- Overall rating or structured evaluation
- Outcome category
- Optional notes
- Submission actor and timestamp

Attendance is not measured from member count, Calendar RSVP, device connections, or organizer presence. `no-show` and meeting occurrence are declared through authorized feedback.

One authorized feedback record is sufficient to close the ordinary workflow with explicit one-sided provenance:

- One side reports that the meeting occurred: `reported-completed`.
- One side reports that the other side was a no-show: `reported-no-show`; silence is not treated as agreement or proof.
- Compatible feedback from both sides may promote the outcome to `completed` or `no-show` under the final PRD decision table.
- A later contradictory occurrence/no-show record reopens the outcome as `outcome-disputed`.
- Compatible ratings, categories, and notes remain independent per side and are never averaged into a false shared statement.

The meeting-level outcome/status projection and its one-sided or resolved provenance are visible to both meeting-side product entities. Ratings, private feedback comments, and feedback evidence are visible only to the authoring product entity and authorized administrators; they are not disclosed to the counterparty. Meeting-note sharing remains the separate explicit `private-admin`/`shared-counterparty` mechanism below. The outcome view never overwrites, averages, or merges independent testimony into one unlabeled statement.

Contradictory occurrence/no-show feedback, including mutual no-show accusations, remains `outcome-disputed` until one authorized administrator reviews both submissions and any declared evidence links. The administrator records one provenance-preserving resolution: `completed`, `no-show` against the identified side, or `insufficient-evidence`. A “significantly late” flag is contextual feedback/reporting information and does not automatically become a no-show. The decision, evidence references considered, reason, actor, timestamp, and prior claims remain immutable and auditable; the system never automatically assigns fault.

Each meeting side may submit feedback until seven calendar days after the authoritative meeting end. A submitted record may be amended for 24 hours after its first submission, but never after that seven-day cutoff; every version remains immutable and auditable. The currently active leader owns group-side historical submission authority. When an approved leader transfer enters its fail-closed pending state, the server snapshots and pauses the group's remaining feedback/amend duration for at most the same 48-hour claim window. Successful claim resumes the remaining duration for the new leader; expiry/cancellation resumes it without inventing Admin-authored group testimony. Feedback submit/amend compare-and-set the feedback version, server cutoff and current group authority epoch, so transfer/cutoff wins a late action. The accepted mentor/investor retains only this object-scoped historical capability through revocation or `sanctioned-session` until the same cutoff; account disablement still prevents authentication and routes exceptional correction to Admin support. Feedback accepted before the cutoff may open/reopen the normal outcome projection and restate affected KPI with provenance; after the cutoff, no participant submission or amendment may change it, although an already-open dispute may still receive an authorized administrator resolution.

For `completed`, the system stores the authorized feedback and projected outcome view. For `cancelled`, it stores the cancelling party and reason. Every submission and state change preserves immutable actor/time history.

## Meeting Notes

The group representative and the accepted mentor/investor may each create and edit their own meeting-note record. Notes are never merged into one jointly editable statement and one side cannot alter the other side's record.

Each note has an explicit visibility selected by its author:

- `private-admin`: visible only to the authoring product entity and authorized administrators
- `shared-counterparty`: also visible to the other meeting-side product entity

Visibility defaults to `private-admin`. Every saved edit creates an immutable version and a shared version cannot be unshared or technically recalled. The counterparty retains access to every version previously shared only through the 180-day content-retention boundary and receives a notification when a shared note is created, edited, or corrected. The author may edit for seven calendar days after the authoritative meeting end; afterward the record is locked except for append-only corrections that remain linked to the original and may be submitted only before the 180-day boundary.

Authorized administrators have full read access to all meeting-note versions for operation, support, moderation, investigation, and enforcement. Every administrator view, search, and export is audited, but no separate case linkage or author notification is required in the course MVP. Platform-generated exports are encrypted, administrator-scoped, purpose/recipient-bound, and automatically expire/delete no later than the source note's remaining retention deadline.

Notes are never exposed to non-account roster members. At 180 days after the meeting, note content, shared access, correction capability, and every platform-managed export terminate atomically against the note retention state/version; content is deleted or irreversibly anonymized and only non-content audit tombstones remain under the general audit-retention policy.

For an in-person meeting, minimum room capacity is calculated only from the immutable provisioning attendee snapshot: every snapshotted active roster member, the accepted mentor or investor, and any separately approved required participant.

Delivery is tracked per snapshotted recipient as `queued`, `sent`, `provider-rejected`, `bounced`, or `unresolved`. Failure for a non-account member never blocks or changes meeting confirmation because the group is the participant aggregate and member attendance is not a completion gate. The system sends one notification to the group leader identifying the affected roster entry, address, safe delivery error category, retry action for the snapshotted address, and roster-correction action for future meetings. It does not notify an administrator automatically.

The leader may retry delivery only to the immutable snapshotted address. Correcting the roster address affects only newly accepted meetings; neither the leader nor support sends the existing confirmed meeting's access-bearing logistics to the corrected address through the product. A leader or mentor/investor may still explicitly report a delivery or logistics problem to open administrator support, but routine member delivery failure alone does not create an admin incident.

If an address is confirmed to belong to an unintended real recipient, support records a distinct `wrong-recipient` security incident rather than an ordinary delivery failure. The incident atomically fences queued retries and future delivery to that address while preserving the original snapshot and delivery evidence for audit. Recipient-specific guest/access revocation is a required tracked containment step, not best effort.

If the provider cannot perform or verify recipient-specific revocation, the meeting resource is treated as compromised. The system keeps the incident open, fences the old link/resource, and requires an idempotent link/event rotation that proves the old access unusable or the existing audited cancellation/replacement workflow before the meeting can remain confirmed. The authorized group representative and counterparty receive a non-sensitive security notice and visible containment status. The system never substitutes the corrected address into the existing meeting; a replacement official invitation uses a newly approved roster snapshot.

Lifecycle emails to non-account members contain only minimal logistical/status information. Proposal files or links, meeting notes, detailed outcomes, unrestricted cancellation reasons, and sensitive investor feedback are excluded unless a later visibility policy explicitly permits secure access.

Every transition must later specify source state, initiating actor or event, guard, target state, and side effects. Rejection, cancellation, expiry, rescheduling, provisioning failure, retry, and attendance recording require explicit transition rules in the PRD.

## Reservation Integrity

Confirmation must reserve all exclusive resources without races:

- Mentor or investor time
- Room for an in-person meeting
- Any verified organizer capacity constraint for online meetings

Offered and counter-proposed slots are not hard reservations. The exact chosen slot is locked only when the final required side accepts it: mentor/investor acceptance for a group-offered slot, or group acceptance for a mentor/investor counter-proposal.

Final acceptance atomically revalidates the active request, roster revision, both entity sanction/access epochs, current invitation phase/version/deadline, accepting actor relationship and capability, immutable hash of the current phase's slot set, chosen-slot membership in that set, one-time acceptance nonce, immutable slot version, applicable lead-time/horizon rule, group availability commitment, group time conflict across all non-terminal meetings, mentor/investor time conflict, and applicable capacity constraints. It uniquely reserves both `group_id + interval` and mentor/investor entity plus interval before beginning meeting provisioning. A conflict leaves no partial reservation and returns a deterministic response requiring another slot.

The implementation must use unique conflict keys or equivalent transactional locking, idempotent acceptance, deterministic conflict responses, and release rules for rejection, withdrawal, expiry, cancellation, and provisioning failure. One active invitation per matching request is enforced transactionally.

Cancellation compare-and-sets the current meeting state and authoritative start under server time, increments a provisioning generation, and enqueues cleanup atomically. Every managed or manual provisioning worker revalidates meeting state and generation before external creation where possible and before persisting success. A late success after cancellation enters orphan-resource reconciliation and can never reconfirm the cancelled meeting.

Slot definitions require immutable versioned identities. Pending and confirmed work references a slot-version snapshot rather than a mutable label. Schedule-template changes must explicitly migrate, invalidate, or preserve affected offered/counter-proposed slots and pending invitations.

Each schedule definition stores the IANA identifier `Asia/Ho_Chi_Minh`, and every invitation or meeting snapshot materializes unambiguous UTC start and end instants. The course UI and Calendar projection use `Asia/Ho_Chi_Minh`; participant-local display is outside scope unless reopened through change control.

## External Calendar Consistency

The product database remains authoritative for matching, room allocation, lifecycle, scheduling, cancellation, and outcomes. Calendar/Meet is a provisioned projection.

Deleting, rescheduling, editing attendees, or otherwise changing the event directly in Google Calendar never mutates the authoritative meeting lifecycle. The platform persists external event identifiers and revision data and exposes projection health alongside the meeting lifecycle as `healthy`, `drift-detected`, or `reconciliation-pending`. When projection health is degraded, the UI shows the authoritative in-product logistics, suppresses an unsafe stale link, notifies affected recipients, and exposes recovery progress without falsely changing `confirmed`.

Every reconciliation attempt binds the meeting state/version, provisioning generation, expected external event identifier and revision/ETag, and a stable repair idempotency key. It compare-and-sets before persisting success, never recreates a terminal/cancelled generation, and routes late external success to orphan cleanup. Adopting an external change is not a direct data copy: it must enter the ordinary in-product reschedule/cancellation flow with scoped authority, mutual consent where applicable, current roster/sanction checks, and atomic reservation revalidation. Otherwise reconciliation restores the authoritative projection.

Drift detection uses durable watch/channel metadata and renewal, idempotent webhook ingestion, revision-aware incremental synchronization where supported, and a bounded periodic reconciliation sweep for missed events, expired watches, provider outages, and worker downtime. Operators are alerted on watch expiry, cursor failure, repeated repair failure, and excessive drift age.

## Notifications

The course MVP uses:

- Durable in-application notifications for account users
- Transactional email for account users and approved non-account roster recipients
- Google Calendar invitations and updates only for confirmed or recovered meetings

SMS, native mobile push notifications, and social-messaging integrations are outside scope. Notification intents use an idempotent outbox, record per-recipient delivery state, and provide in-application fallback for account users.

An administrator-approved active roster is sufficient to send access-bearing logistics directly to every listed non-account member email; separate mailbox verification is not required in the course MVP. The group/leader is responsible for roster accuracy, delivery failures remain visible to the leader, and the existing correction/report-abuse path remains available.

Non-account roster members receive only the authoritative meeting time, online/in-person mode, Meet link or room, permitted attendee-list/logistics information, schedule changes, and cancellation/completion status with a minimal non-sensitive public reason where applicable. They never receive proposal files or links, detailed feedback, private/shared-counterparty meeting notes, policy reports, enforcement-case details, or sanction reasons through lifecycle messages.

## External Document Links

The course build has no proposal or enforcement-evidence file-upload endpoint and does not proxy, preview, download, scan, or store external file bytes. It stores only a protected Google Drive link reference, the submitter's acknowledgement/time, relationship-scoped visibility, status/report records, and audit/disclosure records.

Google Drive link intake uses:

- A standards-based URL parser accepting HTTPS only, exact canonical supported Google Drive origins, no user-info, no non-default port, and only enumerated Drive file path templates
- Bounded file identifiers; rejection of encoded path ambiguity, redirect endpoints, Unicode/punycode or suffix-host tricks, and unknown access-bearing query/fragment parameters
- Canonicalization that keeps only required access-bearing components and never follows or fetches the URL
- Rejection of native Google Docs links with export-to-`.docx`/`.pdf` guidance
- A mandatory pre-dispatch `Anyone with the link - Viewer`, allowed-format, and proposal-immutability acknowledgement
- Clear UI wording that the platform has not technically verified permission, type, bytes, safety, or availability
- A candidate-facing typed proposal-link-problem action and one leader notification
- External opening in a new browsing context with `noopener`, `noreferrer`, and a no-referrer policy

Proposal links follow the invitation and best-effort 30-day post-meeting visibility rules above. A policy report contains required text and may optionally include one or more Google Drive evidence links; evidence links are never required to submit a report or keep it valid. Evidence references are append-only. When a link changes, becomes private, or is deleted, an authorized investigator records its observed status; the original report remains valid because the text is authoritative. The reporter may append replacement evidence while the report is submitted, under triage, or in a pre-finding open case; the old reference, submitter, time, and status remain in history and are never silently overwritten.

Evidence appended after a finding or sanction is labelled post-decision, not silently treated as support for the appealed finding. The appellant is notified. Evidence that could strengthen or expand the sanction enters a new/amended allegation and explicit reassessment rather than altering the current appeal record. Every evidence-reliant finding references the internal `document_link_id`, observer, `observed_at`, safe availability status, and `external_content_not_preserved_or_verified = true`; an unopened or unavailable link cannot be represented as reviewed evidence.

Canonical/access-bearing Drive URLs are redacted from logs, traces, analytics, errors, and general audit data. Domain records and audits refer to a stable internal `document_link_id`; the URL remains in separately protected storage. In the course environment, reporters may paste an arbitrary Google Drive evidence link after acknowledging that the platform does not verify permission, content, safety, confidentiality, or continued availability and that `Anyone with the link` is transferable. This is an accepted course-demo limitation. Production/university mode keeps external evidence links disabled until a restricted institution-controlled evidence channel is configured.

## Audit Boundary

The PRD must define append-only, correlated audit events for:

- Successful and failed login, authorization, logout, session issuance/rotation/revocation, and assurance step-up
- Administrator invitation, activation, password change/reset, TOTP enrollment/rebinding, recovery-code issuance/use/replacement, bootstrap issuance/activation/race rejection, and every credential-recovery result
- Proposal-link submission, sharing/format/immutability acknowledgement, authorized external-open issuance, typed proposal-link-problem report, inaccessible interval/restoration, relationship hiding/expiry, reference deletion, and administrative reference access
- Availability, slot-template, taxonomy, room, and organizer configuration changes
- Matching, invitation, meeting, cancellation, and outcome transitions
- Reservation conflicts and releases
- Meeting-note access and edits
- Google provisioning, retry, cancellation, and reconciliation
- Enforcement-case creation, allegation intake, evidence-link append/status-observation/open/reference deletion, report-text redaction/deletion, assignment, recusal, finding, sanction, notice, appeal, expiry, and reactivation
- Operator recovery and break-glass actions

Authentication audit events record stable actor/account IDs, entry point, assurance level, credential-event type, session correlation, safe source metadata, result, and revocation reason without recording OTP values, passwords, TOTP seeds, recovery-code plaintext, or activation tokens. Enforcement audit events record identifiers, provenance, content hashes, scoped actor capability, reason, policy version, timestamp, and result rather than copying sensitive allegation or evidence content into the general audit stream. Corrections append superseding records instead of mutating history.

Audit data must redact OAuth credentials, canonical/access-bearing Drive URLs and URL components, signed file URLs, proposal contents, Meet links where unnecessary, meeting notes, allegations, evidence contents, reporter identity where protection is required, and excess attendee data. It stores stable internal link IDs, acknowledgements, and safe status/outcome codes. University production retention, investigator access, alerting, and recovery runbooks remain handoff policy decisions.

Course cleanup/retention is deterministic:

- Managed test Calendar/Meet events and external demo resources are deleted or cancelled within 24 hours after the live demonstration, without deleting the authoritative domain/audit record.
- Fixture domain content is deleted within seven days after the final course evaluation; minimal non-content fixture/audit tombstones remain until the 180-day course audit boundary.
- The protected canonical proposal URL is erased when its existing 30-day post-terminal access window ends.
- A protected evidence URL is erased only after the last applicable appeal-eligibility window has ended and every appeal is terminal, plus 30 days; the internal evidence-reference tombstone and safe availability/provenance status remain. A newly committed eligible appeal wins any cleanup race through a retention-state compare-and-set.
- Meeting-note content/versions and general/security audit are retained for 180 days, then deleted or irreversibly anonymized while preserving only the minimum referential tombstone required for integrity.
- Feedback/rating/private-comment content, report/allegation text, sanction/appeal explanation and ordinary non-fixture domain records are retained while active and until 180 days after their terminal boundary, then deleted, redacted or pseudonymized with minimum non-content tombstones.
- Real test-account identifiers in retained domain/audit records are deleted or pseudonymized at the 180-day boundary. Cleanup is idempotent, audited, respects open-case/link deadlines, and is included in the zero-cost storage calculation.

## Initial Success Signals

### Course demonstration acceptance

The first implementation checkpoint is an end-to-end main-flow slice:

1. Admin imports or activates one demo group and one or more synthetic mentor/investor profiles.
2. The leader and selected supply-side account complete the applicable activation/login flow.
3. The leader creates a project request, declares supported modes and candidate slots, supplies a syntactically valid Google Drive proposal link, and confirms the required sharing/format/immutability notice before dispatch.
4. Matching produces relevant ranked candidates and the group selects one.
5. The candidate accepts or counter-proposes a slot and atomically finalizes the exact slot plus an allowed online/in-person mode.
6. The platform provisions either a demo-valid Calendar/Meet resource or a room allocation and shows authoritative logistics to the group.
7. A separately seeded `awaiting-feedback` meeting checkpoint allows at least one authorized side to record the outcome/feedback without weakening the real 48-hour scheduling rule or manipulating the system clock.
8. Admin can inspect the resulting lifecycle/history on a visually coherent dashboard.

The live course demo succeeds when this path can be completed through the web UI using zero-cost services, controlled real test inboxes for authentication/delivery, and clearly labelled synthetic business data. The two-day checkpoint determines implementation order, not a permanent product-scope cut: all Initial Scope capabilities remain planned for Epics/Stories and are implementation targets within the one-week allowance, with work continuing immediately when the main flow finishes early. Complex time-dependent, enforcement, appeal, concurrent-race, break-glass, and provider-failure branches may be demonstrated through implemented screens, explicitly seeded lifecycle states, and automated tests rather than waiting in real time or exercising every branch live.

Seeded records are created only by an idempotent deployment/operator fixture command, never by an application role or public endpoint. They belong to an isolated synthetic demo cohort, carry immutable `demo_fixture`, fixture-version, and provenance metadata, satisfy normal referential invariants, suppress real email/Calendar/room/storage outbox effects by default, are visibly labelled, and are excluded from non-demo KPIs and enforcement history. Fixture creation has a separate audit category and deterministic cleanup.

- Percentage of submitted requests that become confirmed meetings
- Percentage of confirmed meetings that receive at least one authorized feedback record
- Percentage of meetings with feedback from both sides
- Percentage of meetings completed without an outcome dispute
- Time from request submission to confirmation
- Rejection, cancellation, expiry, and no-show rates
- Candidate selection rate and candidate approval rate
- Invitation response rate, median response time, and consecutive non-response patterns by eligible mentor/investor
- Waitlist entry, rematch, withdrawal, external-resolution, and 14-day expiry rates
- Explicit relevance feedback or another PRD-defined relevance proxy
- Room-allocation success rate for in-person meetings
- Enforcement-case time to triage, finding, and closure
- Open-case aging, disposition, sanction, appeal, and appeal-overturn rates
- Repeat substantiated behavior and enforcement-notification delivery failures

Production metric targets are not yet defined; they are not required to judge the two-day course demonstration.

Feedback/outcome metrics use an explicit cohort timestamp and as-of timestamp. Current-state dashboards restate a meeting when later feedback reopens it; claim-backed, agreed, disputed, and resolved no-show outcomes are counted separately.

Enforcement reporting separates raw reports, administrator findings, and sanctions. Raw report or sanction counts are never treated as a success metric and are shown with provenance and an appropriate denominator.

The administrator dashboard provides a subject-centered visual history for each group, mentor, or investor: reports and feedback by category, recurring issue patterns, related meeting outcomes, warnings, temporary and indefinite bans, active sanction period, prior appeals, appeal decisions, and a chronological action timeline. It supports administrator judgment but never computes guilt or automatically chooses a sanction. Restricted access and appropriate aggregation prevent unnecessary disclosure of sensitive reports.

## Feedback Moderation and Enforcement

Feedback is an input to administrator review, not an automatic guilt or suspension decision.

Administrators may open an `EnforcementCase` when meeting feedback or a direct policy report suggests abuse, fraud, harassment, repeated no-shows, misleading investment activity, or another policy violation. Examples include a suspected multi-level-marketing investor or a group that repeatedly leaves mentors or investors waiting. Opening a case is an intake action, not a finding.

A `PolicyReport` may be submitted by a group through its authorized representative, by a mentor, or by an investor against another product participant in the context of a matching request, invitation, meeting, or other supported interaction. The group is the reporting or reported entity; individual roster members do not become separate enforcement subjects in the course MVP. Reports are authenticated and attributable to the reporting entity; anonymous reporting is outside the MVP.

Meeting-outcome adjudication and policy enforcement are linked but independent workflows. A `reported-no-show`, agreed outcome, disputed outcome, or later resolved outcome may be referenced by a case with its source status captured at intake, but neither workflow silently overwrites the other. Any administrator decision that changes both records requires two explicit, correlated, audited transitions.

When a referenced meeting outcome later changes, the system emits a correlated case event, preserves the intake snapshot, and displays the current outcome and provenance beside it. Before an adverse finding or sanction becomes final, the assigned investigator must explicitly acknowledge the change and either reassess the allegation or record why it does not affect the decision.

For each authorized side and meeting, the system permits one active feedback record with append-only amendments. Direct policy reports are separate records. Case intake deduplicates by reporting entity, subject, meeting/event, and allegation; related reports may be consolidated while preserving each source. An unsubstantiated report is not itself evidence of malicious reporting, and report volume alone is not presented as proof.

An enforcement case preserves:

- Canonical `subject_entity_type` (`group`, `mentor`, or `investor`) and immutable `subject_entity_id`
- Human account, representative, and role-assignment references as actors or relationships rather than interchangeable enforcement subjects
- Immutable allegations and the policy version/rule alleged to be violated
- Triggering feedback and relevant meeting-history references with captured provenance
- Reporter and report provenance
- Allowed, necessary, case-scoped evidence references
- Finding and rationale for each allegation
- Administrator actions and reasons
- Disposition, status, timestamps, and immutable audit history

The course application stores report text and optional declared Google Drive evidence links separately from general audit records; it stores no evidence bytes. Evidence-link access is a separate least-privilege capability and every view is audited. Proposal contents, Meet artifacts, unrelated meeting history, and unrelated third-party data are excluded by default unless an authorized investigator records why they are necessary. The course UI warns that the platform has not verified the permission, content, safety, or future availability of any `Anyone with the link` evidence and places responsibility on the submitter. Production handoff requires a restricted institution-controlled evidence channel with its own scanning, disclosure, reporter-protection, retention, deletion, and legal-hold policy.

The course workflow uses a compact case lifecycle such as `open`, `under-review`, `dismissed`, `sanctioned`, `appealed`, and `closed`. Dismissal/no-action is a first-class disposition. A single authorized administrator may review the available history and evidence and decide the outcome; automatic thresholds do not create findings or sanctions.

Potential actions include:

- `warn`
- `temporary-ban`, with explicit start and end times
- `indefinite-ban`, presented in the UI as an indefinite ban with no scheduled end
- `lift-ban`, including an appeal-based reversal

Each allegation, case, finding, sanction, appeal, dashboard history entry, audit event, and authorization check references the same canonical product-entity subject. Each sanction is an independently identified, versioned record with immutable subject type and identifier, issuer, reason, policy version, effective time, optional expiry, status, and any supersession relationship. Effective access is computed from all active sanctions; expiring or lifting one sanction cannot clear another.

When one human account owns both mentor and investor profiles, a finding or sanction defaults to the reported professional profile only. Extending the consequence to the other profile is never automatic: the administrator must create a separate sanction for that second canonical subject, link it to the same case or evidence context, and record an explicit profile-specific reason. Each sanction remains independently appealable and liftable.

All bans are soft locks. An indefinite ban never physically deletes the canonical subject identifier, sanction metadata, or minimum audit tombstone required for referential integrity and appeal. Raw evidence, proposal content, meeting content, feedback notes, and personal data remain governed by independent retention and deletion schedules; expiry may delete or irreversibly redact or pseudonymize content without breaking historical references. Lifting a ban restores only currently eligible capabilities for the affected product entity and never silently recreates expired invitations, cancelled meetings, or prior proposal grants.

Case and sanction transitions use optimistic version checks or equivalent locking, idempotency keys, and atomic authorization updates or a durable reconciliation process. Every sanctionable entity has a versioned enforcement/access epoch. Invitation acceptance, meeting confirmation, room allocation, Calendar provisioning, and proposal-grant creation capture and revalidate that epoch under their commit lock; activating a ban increments it atomically so no concurrent workflow can commit new access after the ban takes effect. External cleanup runs through an idempotent durable outbox or saga with per-resource status, retries, reconciliation, and an operator-visible terminal result. Stale or duplicate actions are rejected safely.

One authorized administrator is sufficient to review a case and issue a warning, temporary ban, indefinite ban, or lift-ban decision. The course MVP does not require a second approver or require the appeal reviewer to differ from the original administrator.

After a ban is imposed, the affected group, mentor, or investor sees the administrator's decision, the reason, whether the ban is temporary or indefinite, and the exact end time when one exists. A narrowly scoped `sanctioned-session` remains available for authentication/recovery, sanction notice, appeal submission/status, permitted appeal evidence, support, logout, and object-scoped closure of an already-started meeting in which the entity is the snapshotted participant. Historical closure permits only still-valid occurrence, feedback, amendment, dispute-response, and outcome-visibility actions within their normal cutoff. Scheduling, proposal access, roster-authority changes, new invitations, future meetings, and unrelated product operations are denied server-side.

The sanction view provides an appeal button and a structured appeal template containing the sanction reference, appellant explanation, requested resolution, and optional supporting evidence. Each sanction version has one idempotent appeal record and at most one active appeal. The appellant may version-edit or withdraw it only while `submitted`; entering `under-review` locks appellant edits. A `decided` or withdrawn appeal cannot be resubmitted for the same sanction version, while a materially changed sanction version receives its own appeal eligibility. An appeal may be submitted at any time while the sanction is active and until 30 calendar days after its effective end/lift; an indefinite sanction therefore remains appealable while active. Seven days is an operational decision SLO, not an automatic state deadline: crossing it marks the appeal overdue, alerts/reassigns it to an authorized Admin/Owner queue, and continues aging until a reasoned decision or permitted withdrawal. It never auto-denies or suspends the sanction. An authorized administrator records one of: uphold, shorten, narrow, or lift the ban. An appeal cannot increase the sanction; new evidence that may justify a stronger sanction requires a new or amended allegation and a separate administrator decision. The appellant receives the appeal decision and reason. There is no separate emergency-restriction feature in the course scope.

Feedback or report volume alone never automatically disables an entity. Repeated-behavior thresholds are intentionally not fixed in the course MVP: the dashboard presents the history and patterns, while the administrator decides whether to warn or ban. A knowingly false report may itself be reviewed as a violation, but a good-faith unsubstantiated report is not automatically punishable. The UI distinguishes reports, administrator findings, warnings, bans, and appeal outcomes.

A warning does not interrupt existing work. At the ban effective timestamp:

- If the banned entity is a group, its draft, matching, pending-selection, and active matching requests transition to `withdrawn` with `reason = enforcement-ban`; all dependent invitations follow the same correlated cascade.
- If the banned entity is a mentor or investor, only invitations and meetings referencing that entity are affected. The group's matching request and unrelated candidates remain active when another eligible option exists; otherwise the request returns to its defined candidate-selection/no-candidate handling rather than being withdrawn solely because one supply-side entity was banned.
- Pending candidate invitations transition to `withdrawn` with `reason = enforcement-ban`, initiator provenance, and the sanction identifier.
- Accepted invitations transition to `withdrawn` with `reason = enforcement-ban`. Meetings in `provisioning` or `provisioning-failed` before their scheduled start transition to `cancelled`; partially allocated Calendar, room, time-hold, organizer-capacity, and proposal resources enter compensating cleanup.
- Confirmed meetings whose authoritative start instant is still in the future transition to `cancelled`.
- A meeting whose authoritative start instant has arrived is not retroactively cancelled by the ban. Its existing occurrence, feedback, reported outcome, dispute, and resolution workflow remains available through only the minimum capabilities needed to close the historical record.
- Active proposal grants related to withdrawn or cancelled pre-meeting workflows are revoked.

Sanction-driven meeting cancellation records `initiator_type = enforcement-system`, the authorized administrator, correlated sanction/case identifiers, a restricted internal reason, and a non-sensitive public reason code. Its durable cleanup releases every applicable exclusive resource: Calendar event, in-person room, mentor/investor time hold, organizer-capacity hold, and related proposal grant. Idempotent Calendar cancellation and minimal notices go to the immutable attendee snapshot, including non-account roster invitees, and to other affected product entities without disclosing unnecessary allegation details. Past meetings, feedback, reports, decisions, and audit history remain visible to authorized administrators subject to retention policy.

Lifting a ban after expiry or appeal does not resurrect cancelled invitations, meetings, rooms, Calendar events, or proposal grants. The parties must begin a new matching request. For a banned group, changing the representative does not change these effects.

## Initial Scope

- Public Vietnamese landing page with original animated hero, top-right sign-in CTA, and final sign-in CTA; no statistics section
- Desktop/laptop-only application shell with no phone-layout or phone-QA commitment
- Fixed-sidebar authenticated shell, top context/notification bar, and light theme
- Role-specific dashboards, weekly scheduling matrix, administrator tables, and accessible charts
- Role-aware project, mentor, investor, and administrator profiles
- Configurable slot matrix
- Group slot offering and invitation-time schedule negotiation
- Project request and declared Google Drive proposal link
- Domain/expertise/interest matching
- Candidate ranking and team selection
- Mentor/investor accept or reject decision
- Online or in-person mode selection
- Google Calendar and Meet creation through a configurable organizer account
- Room-pool allocation
- Notifications
- Booking lifecycle, cancellation, attendance outcome, and meeting notes
- Group-level feedback, direct policy reporting, enforcement dashboard, soft bans, and appeals
- Administrative configuration and auditability
- Verified-account authentication and administrator-controlled privileged-role activation

For the two-day checkpoint, the live must-pass slice is: ordinary/Admin authentication, one approved group and professional profile, request creation, ranked explanation, invitation negotiation, atomic slot/mode finalization, and at least one usable resource path. Email/OTP, database and hosting free-tier gates must pass; they have no hidden bypass. Online is live only when central or delegated Calendar gates pass; otherwise the UI marks Online unavailable and an in-person room flow satisfies the resource portion.

The complete Initial Scope remains the desired one-week implementation target, as explicitly requested. Time-dependent and exceptional branches may begin from Deployment-Operator-seeded states, but the authenticated user action, validation, transition, authorization and audit run through real product logic. Fixture creation is deployment-only, targets an immutable demo cohort, cannot touch non-fixture subjects/resources and is unavailable outside course mode. No arbitrary lifecycle-state control exists in the Admin product UI.

A Story enters committed autonomous implementation only after its product rules are resolved and its external Architecture gates pass; blocked capabilities remain planned with named gates rather than receiving invented behavior. Scope is sequenced, not silently deleted: live core first, implemented/seeded exception coverage second, and polish/stretch only after both.

## Out of Scope Candidates

These boundaries require explicit confirmation:

- Native video-conferencing infrastructure
- Investment transactions or payment processing
- Contract signing, equity management, and legal due diligence
- Full CRM or long-term portfolio management
- AI-generated investment decisions
- Automatic acceptance on behalf of mentors or investors

## Known Risks

- A single organizer account creates a security, ownership, and operational dependency.
- Google Workspace policies can change or block API access.
- Meetings created by one organizer may give that account ownership of meeting controls and artifacts.
- Concurrent online meetings and admission behavior require an institution-account test.
- `Anyone with the link` is transferable outside the application. The course accepts leader/reporter-submitted links only after an explicit warning and acknowledgement that permission, safety, content, confidentiality, and revocation are outside platform control; university handoff requires a restricted document/evidence channel and must not treat application link hiding as Drive permission revocation.
- Slot-template edits can corrupt existing bookings unless definitions are versioned.
- Matching and room allocation can race when multiple teams select the same candidate or room.
- Interest and expertise taxonomies can become inconsistent without administrator governance.

## Open Questions

1. Resolved: each matching request has at most one active candidate invitation; candidates are invited sequentially.
2. Resolved: the application stores no proposal bytes and does not technically verify Drive permission/content. An invited mentor/investor may open the declared Drive link before deciding; rejected/expired/withdrawn access is hidden immediately, while an accepted candidate retains in-application link access until 30 days after the terminal meeting/recovery outcome. Application hiding cannot revoke a copied Drive link.
3. Resolved: an invitation expires 36 hours after dispatch, while every offered meeting slot begins at least 48 hours after dispatch.
4. Resolved: the mentor/investor may counter-propose valid slots within the same 30-day booking horizon; the group must explicitly accept one before a meeting is created.
5. Resolved: offered slots are not reserved; only the exact mutually accepted slot is locked transactionally.
6. Resolved: the mentor/investor atomically finalizes the exact slot and one mode from the intersection of group-supported and accepted-slot-version-supported modes. If an in-person room is unavailable, the system proposes online and never changes mode silently.
7. Resolved: room capacity uses the immutable acceptance-time attendee snapshot containing all active group roster members, the accepted mentor/investor, and any separately approved required participant.
8. Resolved: the group representative and accepted mentor/investor each own a separate note and choose `private-admin` or `shared-counterparty`; neither side edits the other's note and non-account members never receive notes. Editing lasts seven days, append-only corrections remain possible until the 180-day content-retention boundary, and shared access/content then expire.
9. Resolved: an active group has at least two active roster members, exactly one active leader, and only that leader has group application authority.
10. Resolved: the product is authoritative; direct Google Calendar changes are detected as drift and never mutate the meeting lifecycle automatically.
11. Resolved: the MVP uses in-application notifications, transactional email, and Calendar invitations/updates for confirmed meetings; SMS, native push, and social messaging are outside scope.
12. Resolved: proposal targets must be declared `.doc`, `.docx`, or `.pdf` files on Google Drive. The platform validates only the link shape and leader acknowledgement; it never calls Drive API, receives bytes, or verifies/scans content. University handoff requires a restricted document channel for non-synthetic data.
13. Resolved in part: recording, transcription, external capture, and product management of Meet artifacts are outside the MVP; meeting email discloses that the platform does not prevent or manage them and participants remain responsible for consent. Admission, host/co-host behavior, organizer ownership, guest-permission enforceability, and organizer departure still require target-tenant validation and per-meeting admin recovery when needed.
14. What information must be shared with the other eight ecosystem projects?
15. Resolved: the course demonstration succeeds when the main web flow runs end-to-end on zero-cost services with controlled real test inboxes, synthetic business data, a seeded feedback checkpoint, and a visually polished role-aware UI; production KPI targets are not required.
16. Resolved in part: the university account manually created and persisted a Calendar event with Google Meet on 2026-07-26. Architecture must still validate application OAuth/API creation, cleanup, quota, hosting, and concurrent operation. Per-mentor/per-investor Calendar authorization is the fallback candidate only if central-organizer API validation fails.
17. What audit retention and university investigator role are required?
18. Resolved: the course version is fixed to `Asia/Ho_Chi_Minh` for display and Calendar projection; authoritative instants are stored/compared in UTC.
19. Resolved: the two-day main-flow checkpoint covers import/activation, request/proposal, matching, slot negotiation, atomic mentor-selected mode, provisioning, seeded one-sided feedback, and admin lifecycle visibility. It controls delivery order only; all Initial Scope capabilities remain planned and targeted within the one-week window. Complex recovery/enforcement branches may use implemented screens, seeded states, and automated tests.
20. Resolved: the MVP has no linked login methods. Ordinary users sign in with fresh email OTPs, while administrators use the separate password-plus-TOTP entry point.
21. Resolved for the course MVP: exact-email OTP plus an approved roster, individual role decision, or admin-confirmed professional import supplies eligibility. There is no automated personnel feed; a newer import, manual departure/revocation decision, sanction, or collision invalidates affected outstanding grants.
22. Resolved for the course MVP: the registered primary email cannot be changed; address migration and attendee reconciliation are outside scope.
23. Resolved: an authorized administrator reviews the structured professional profile and supporting evidence for mentor or investor activation; approvals do not expire automatically. Owners manage administrator identity and security authority, admins manage ordinary operations, and neither may self-approve a professional role.
24. Resolved: leaders, mentors, and investors sign in passwordlessly with a fresh email OTP. Administrators use a separate password-plus-TOTP entry point and invitation-only activation ceremony.
25. Resolved: CSV and Excel imports expose explicit `snapshot` and `delta` workflows; mode is never inferred. Snapshot omission may deactivate only within a fully validated declared scope, while delta requires explicit operations. Leader submissions require admin approval; admin imports may be confirmed directly after preview.
26. Resolved: roster imports permit partial success by independent conflict component; each component is atomic and idempotent.
27. Resolved: an approved active roster row plus OTP control of its exact email binds the leader assignment; student ID is a binding attribute, not an authentication secret. Contradictions enter administrator resolution.
28. Resolved: representative transfer preserves group-owned pending and confirmed work for the successfully activated new leader, uses a 48-hour fail-closed claim window, and routes time-sensitive work to admin while pending. Soft dissolution revokes group authority, closes pending/future work through ordinary cleanup, and preserves history under immutable `group_id`.
29. Resolved: every active roster member is automatically notified and invited; only the leader has application authority. Member attendance count is not a meeting-completion gate.
30. Resolved: an authorized admin's explicit preview confirmation is sufficient for bulk representative or professional-role imports; the MVP does not require a second administrator.
31. Resolved: immutable `group_id` owns history; an administrator may correct governed `group_code` through an audited workflow, and prior codes remain reserved against reuse.
32. Resolved: roster import may change membership and representative assignment through explicit snapshot/delta operations; group dissolution remains a separate administrator action and is never inferred from file omission.
33. Resolved: an official administrator import has higher trust. A leader-submitted correction remains a proposed change with source/provenance and cannot override authoritative roster fields until an administrator approves the preview.
34. Resolved: only the active leader may submit roster changes for an existing group; initial prospective-leader submission must match the proposed leader row and prove that mailbox before authority can be claimed.
35. Resolved: representative actions fail closed during the 48-hour replacement claim. Admin handles time-sensitive work and may resend, cancel, or replace; expiry never restores the old leader automatically. Successful claim atomically activates the new leader and revokes the former leader with no overlapping authority.
36. Resolved: support canonical CSV plus a separately governed `.xlsx` adapter for common merged-cell school sheets.
37. Resolved: a group is a longer-lived startup/project entity across requests and course periods until an administrator soft-dissolves it.
38. Resolved: an administrator-approved active roster is sufficient to invite external member emails; delivery failures are reported.
39. Resolved: later roster changes apply to newly accepted meetings. An already-confirmed meeting preserves its attendee and capacity snapshot and is not silently reconciled.
40. Resolved for the course MVP: one human account may lead at most one active group but may appear as a non-login member in other rosters. Professional and administrator contexts may coexist but remain explicitly separated.
41. Resolved: hidden/filtered/collapsed Excel records are rejected; users must submit a fully visible sheet.
42. Resolved for the course: only the published versioned school template layouts and the adapter's explicit bounded merge/fill-down grammar are guaranteed; any other or ambiguous layout is rejected with conversion guidance.
43. Resolved for the course: roster administrators may download the full-batch diagnostic; the authenticated uploader and active leader may download only the masked report for their submitted/authorized group scope. Diagnostic downloads expire after seven days and every access is audited.
44. Resolved: all active members are informed invitees; attendance count is outside MVP completion gates.
45. Resolved: confirmed future meetings preserve their original immutable attendee snapshot; new meetings use the latest approved active roster.
46. Resolved: unresolved delivery to a non-account member does not block or change meeting confirmation. Only the leader receives one actionable error notification; admin is involved only after explicit leader or mentor/investor escalation.
47. Resolved: attendees may see logistics and the guest list but may not modify the event, add attendees, or forward invitations through product-granted permissions; only platform/admin changes the attendee set.
48. Resolved: non-account group members receive logistics, schedule changes, and minimal cancellation/completion status/public reason only; they do not receive proposals, detailed feedback, notes, reports, cases, or sanction reasons.
49. Resolved: one authorized feedback is enough to close the ordinary workflow; later contradictory feedback reopens `outcome-disputed`.
50. Resolved: the meeting outcome/status and provenance are visible to both sides; rating, private feedback comments, and feedback evidence are visible only to their authoring side and authorized administrators. Shared meeting notes remain a separate explicit visibility choice.
51. Resolved: one authorized administrator resolves conflicting `occurred`/`no-show` claims after inspecting both submissions and declared evidence links, recording `completed`, identified-side `no-show`, or `insufficient-evidence` with reason and provenance.
52. Resolved: one-sided feedback creates `reported-completed` or `reported-no-show`; it closes the ordinary workflow while preserving claim provenance.
53. Resolved: mutual no-show accusations remain `outcome-disputed` until administrator resolution; “significantly late” is contextual feedback/report data and never automatically becomes a no-show.
54. Resolved: one authorized administrator may investigate, warn, impose a temporary or indefinite soft ban, review an appeal, and lift or modify a ban; no second approver or separate appeal reviewer is required in the course MVP.
55. Resolved: warnings preserve existing work. A ban terminates pre-meeting requests, withdraws pending invitations with an enforcement reason, cancels future meetings, releases Calendar/room resources, revokes related proposal grants, and notifies counterparties. Meetings already started and their outcome/feedback workflows remain historical work. Lifting a ban never resurrects cancelled work.
56. Resolved in part: a banned entity retains a sanctioned-session to see the decision, reason, duration/end time, structured appeal form, and appeal result. An appeal may uphold, shorten, narrow, or lift but cannot increase the sanction. Exact evidence allowlist, retention, and redaction rules remain open.
57. Resolved: there is no automatic recurrence threshold; the administrator dashboard visualizes report, violation, warning, sanction, meeting-outcome, and appeal history for human judgment.
58. Resolved: an enforcement finding may inform but never implicitly resolve a meeting dispute. Even when the same administrator has both capabilities, a separate authorized outcome-resolution action with its own reason and provenance is required.
59. Resolved: sanctions apply to the product participant entity—group, mentor, or investor. A group sanction follows `group_id` and is unaffected by representative transfer; roster members are not separate enforcement subjects in the MVP.
60. Resolved: emergency restriction is outside the course scope.
61. Resolved in part: knowingly false reporting may be reviewed as a violation at administrator discretion; a good-faith unsubstantiated report is not automatically punishable. Exact evidence standards remain open.
62. Resolved: a sanction defaults to the reported mentor or investor profile only. Extending it to the other profile requires a separate linked sanction with an explicit profile-specific administrator reason.
63. Resolved: a counter-proposal gives the group 12 hours to respond and replaces the remaining original invitation deadline.
64. Resolved: group-offered slots start at least 48 hours after invitation dispatch, leaving up to 36 hours for the mentor/investor response and at least 12 hours before the meeting. Counter-proposed slots start at least 24 hours after counter-proposal submission, leaving 12 hours for the group response and at least 12 hours before the meeting.
65. Resolved: group rejection of a counter-proposal closes that candidate invitation; the original offered slots do not reopen.
66. Resolved: after final slot acceptance, the group must cancel rather than withdraw. Either meeting side may self-cancel only at least 12 hours before the meeting with a required reason; later cancellation requires admin-approved `LateCancellationRequest`. Cancellation releases resources, notifies participants, and is recorded for administrator oversight.
67. Resolved: attempted candidates are excluded within the same matching request. A genuinely new matching request starts from the beginning and may show the same candidates again; no material-change retry model is included in the course MVP.
68. Resolved: after up to three idempotent provisioning retries fail, the pairing is preserved and admin recovery is opened. An administrator may supply a verified manual link, an attested campus room outside the normal pool, retry managed provisioning, or coordinate a new slot/mode; the request does not automatically return to candidate selection.
69. Resolved: after rejection or true candidate non-response, the same group cannot re-invite that mentor/investor for seven days. On rejection, the candidate may opt out from that group for 30 days. Admin override requires an audited reason.
70. Resolved: inside the final 12 hours, the group may submit a mandatory-reason late-cancellation request; only admin approval cancels the meeting and triggers urgent notification. Otherwise normal feedback/no-show applies.
71. Resolved: provisioning recovery must succeed at least six hours before the meeting. Otherwise the meeting is cancelled as a no-fault system failure and the accepted pair receives a 24-hour window to mutually select a replacement slot; failure to do so closes the workflow.
72. Resolved: admin may override the system's seven-day cooldown with an audited reason but cannot lift a mentor/investor-authored 30-day opt-out without that person's authenticated consent.
73. Resolved: group withdrawal after successful dispatch and group counter-response timeout trigger the same seven-day re-invitation cooldown; pre-delivery and system-caused closures do not.
74. Resolved: a provisioning-recovery replacement slot must begin at least 12 hours after final mutual acceptance of that replacement slot.
75. Resolved: shared note versions cannot be unshared or recalled; edits create visible versions and notifications. Authors may edit for seven days, then add append-only corrections. Content retention is 180 days.
76. Resolved: authorized admins have full note access for operation, support, moderation, investigation, and enforcement; every view/search/export is audited, with no case-link or author-notification requirement in the MVP.
77. Resolved: recording/transcription is unsupported and unmanaged, not technically prohibited by the product; meeting email carries a concise responsibility/consent notice.
78. Resolved: tenant/automatic online failures use per-meeting admin recovery with a validated manual link or mutually accepted in-person room; the product does not globally disable online mode solely because one provisioning attempt fails.
79. Resolved: administrator-approved roster membership is sufficient to send Meet links and permitted logistics directly; non-account members do not require separate mailbox verification.
80. Resolved: member delivery failures do not block or downgrade confirmation; the leader alone receives an actionable error, and admin support opens only after explicit escalation.
81. Resolved: owner grants/transfers expire after 24 hours, require recipient MFA acceptance, and may be declined, cancelled by any active owner, or superseded by a newer request for the same recipient.
82. Resolved: deployment break-glass is an external CLI/deployment-operator authority, not an Owner/Admin web capability; one authorized project operator is sufficient for the course MVP and university IT assumes the role after handoff.
83. Resolved: a confirmed wrong-recipient address triggers security containmentâ€”future delivery suppression and guest/access revocation where possibleâ€”without substituting a corrected address into the existing meeting.
84. Resolved: the Harness course is assessed through a working product demonstration; this individual Geki-assisted build targets two days within a one-week allowance, web-only Supabase/free-tier infrastructure, synthetic demo data, zero paid-service budget, and high frontend visual quality.
85. Resolved: mentor/investor mode choice is unilateral within the allowed intersection. After confirmation, they may change mode with a mandatory reason only before the 12-hour cutoff; admin incident-only changes are allowed from 12 hours until strictly before six hours, and mode is immutable for every role inside the final six hours. The group is notified and does not re-approve.
86. Resolved: slot and mode are committed atomically from the intersection of the request-supported and accepted-slot-version-supported modes; an empty intersection cannot create a meeting.
87. Resolved: mode is absolutely immutable inside the final six hours. Admin incident-only mode changes are limited to the interval from 12 hours until strictly before six hours.
88. Resolved: an elective mode-change failure preserves a usable old resource and does not open provisioning recovery. Mode swaps are version/generation-fenced, cancellation wins races, and resource cleanup plus notifications are symmetric and idempotent.
89. Superseded: the course no longer accepts proposal or evidence uploads. It stores and verifies Google Drive links only and never handles external file bytes.
90. Resolved: the two-day main-flow slice is an implementation checkpoint, not a final scope reduction. Full Initial Scope is planned into Epics/Stories and targeted during the one-week allowance.
91. Resolved: authentication and email demonstrations use more than ten controlled real inboxes while business/profile data remains synthetic. Time-dependent feedback is demonstrated through an explicit seeded lifecycle checkpoint rather than relaxing the 48-hour rule.
92. Evidence: on 2026-07-26 the configured school account manually created, saved, and then deleted a temporary Calendar event containing a Google Meet link. This proves manual tenant capability only; API authorization remains open for Architecture validation.
93. Resolved: online availability is deployment-gated as `unvalidated`, `central-enabled`, `delegated-enabled`, or `unavailable`; known deployment failure removes online from future choices. A time-boxed exact-account OAuth/API spike and zero-cost provider/quota bill of materials are blocking Architecture gates.
94. Resolved: seeded lifecycle records are deployment-only, isolated, visibly labelled fixtures with suppressed external side effects and exclusion from ordinary KPIs/enforcement history.
95. Superseded: `controlled-demo-upload` is removed because the application has no file-upload endpoint.
96. Resolved: candidate mode consent is the mode selected during atomic finalization. `allowed_modes = request_supported_modes ∩ slot_version_supported_modes ∩ deployment_enabled_modes`; no separate recurring/per-slot candidate mode-capability calendar is required.
97. Resolved: full Initial Scope is planned into Epics/Stories, but a Story becomes an approved implementation commitment only when its product decisions and external Architecture gates pass.
98. Superseded: the product no longer performs anonymous Drive API metadata verification.
99. Resolved: rejected/expired/withdrawn proposal-link access is hidden immediately; accepted candidates retain application access until 30 days after meeting end/cancellation. Source ownership and any copied URL remain outside platform control.
100. Superseded by decision 108: a policy report requires text and may optionally contain declared Google Drive evidence links, but the course does not require fixture-only evidence.
101. Superseded: there is no Drive verification status. Native Google Docs remain rejected with export-to-`.docx`/`.pdf` guidance.
102. Resolved: the accepted-candidate 30-day proposal-link window begins from the terminal meeting/recovery-chain outcome, never from an intermediate cancellation used to create a replacement.
103. Superseded: the course uses no Drive API credential, fixture-ID verification, or Drive quota.
104. Resolved: before dispatch the leader must acknowledge `Anyone with the link - Viewer`, allowed format, and proposal immutability. The platform validates only URL shape and clearly states that permission/content is unverified.
105. Resolved: proposal link and content are leader-attested immutable after first invitation dispatch, although external content continuity is not technically observable. The leader may restore sharing on the same item; before acceptance, an irreparable link requires withdrawal/recreation. After acceptance, the meeting remains scheduled with `accepted-proposal-unavailable` and no replacement proposal reference.
106. Resolved: evidence links are optional and append-only. An unavailable link never invalidates report text; while the case/appeal is open the reporter may append a replacement, while the original reference/status remains in history.
107. Resolved: a candidate `proposal-link-problem` pauses the current invitation and freezes its remaining deadline, excludes candidate reliability effects, and routes to admin. Link/content responsibility remains with the leader/group; admin has broad reasoned discretion without a specialized adjudication workflow.
108. Resolved: the course build permits arbitrary Google Drive evidence links after an explicit warning/acknowledgement. Fixture-only evidence is not required; production/university use remains blocked on a restricted evidence channel.
109. Resolved: `proposal-problem-review` is a versioned invitation state with one pause per declaration/candidate, a 24-hour admin deadline, slot revalidation on resume, and automatic group-caused `proposal-unavailable` closure when unresolved or no valid slot remains.
110. Resolved: the product name remains `Mentor Booking`; no alternate sub-brand is used.
111. Resolved: all application-authored user-facing copy is Vietnamese with `vi-VN` formatting. Explicit exceptions are the product/proper/provider names, technical values, user/imported content, and unavoidable provider-owned surfaces; raw English implementation keys/errors cannot leak.
112. Resolved: the visual direction must be immediately FPT-recognizable through orange, blue, green, white, energetic geometry, and contemporary startup/campus presentation, but no official FPT logo or mark is used.
113. Resolved: the course build is desktop/laptop-only and targets 1366 x 768 and larger. There is no runtime viewport gate; browser zoom is unrestricted, and phone layouts/QA are explicitly outside scope.
114. Resolved: the public landing page includes an original high-impact SVG/CSS matchmaking animation with static and reduced-motion fallbacks and no paid runtime dependency.
115. Resolved: course demonstrations use real role accounts and genuine product workflows; hidden role switching or demo bypasses are forbidden.
116. Resolved: phone-size testing is not an acceptance obligation. Narrow/zoomed views may preserve a desktop minimum-width canvas rather than receiving a compact responsive layout.
117. Resolved: third-party Google/provider-owned surfaces are outside the Vietnamese-copy guarantee, while every application-owned surrounding instruction and mapped error remains Vietnamese.
118. Resolved: FPT recognition uses original visual language only; no official logo is required or permitted in the course build.
119. Resolved: the authenticated app uses a fixed left sidebar and a top bar for notifications, active role/context, and account actions.
120. Resolved: the course build is light-theme only; dark mode is outside scope.
121. Resolved: the landing page contains hero, problem, workflow, role benefits, and final CTA sections. It has no statistics section; `Đăng nhập` appears at the top-right and at the end.
122. Resolved: leader, mentor/investor, and admin dashboards use the role-specific priorities defined in Experience Direction.
123. Resolved: scheduling uses a weekly slot matrix, admin operations use tables, and dashboards use cards/charts with non-color interpretation support.
124. Resolved: large promotional motion is limited to landing; authenticated screens use only subtle functional transitions with reduced-motion support.
125. Resolved: both generic landing `Đăng nhập` CTAs scroll to and focus the three-entry role chooser; they never route directly to an ambiguous authentication portal.
126. Resolved: an active group has at least two active members and exactly one leader, persists until audited soft dissolution, uses immutable `group_id`, and permits audited `group_code` correction without code reuse.
127. Resolved: outcome/status provenance is shared between meeting sides, while ratings/private feedback/evidence remain author-and-admin only; one administrator resolves disputes to completed, identified-side no-show, or insufficient evidence.
128. Resolved: mentor/investor sanctions default to the reported professional profile; cross-profile extension requires a separate linked sanction and explicit reason.
129. Resolved: matching-quality proxy uses visible fit explanations plus leader relevant/not-relevant evaluation in the initial result set, with relevance rate and evaluation coverage reported separately.
130. Resolved: roster import supports explicit snapshot and delta workflows, always previewed and never inferred; leader changes require administrator approval.
131. Resolved: the course uses `Asia/Ho_Chi_Minh` for display and Calendar projection while storing and comparing authoritative instants in UTC.
132. Resolved: each side may submit feedback for seven days after meeting end and amend it for 24 hours without exceeding that cutoff. A pending leader transfer pauses remaining group time for at most 48 hours; authority/feedback version/cutoff revalidate atomically.
133. Resolved: an appeal may be submitted while a sanction is active and for 30 days after it ends. Each sanction version has one appeal; seven days is an escalation SLO, not auto-denial, and pending appeal does not suspend the sanction.
134. Resolved: ordinary OTP sessions use a 24-hour idle timeout, seven-day absolute lifetime and maximum three concurrent sessions; a fourth login atomically evicts the oldest, with current/all-device logout plus epoch-based revocation.
135. Resolved: external demo resources are cleaned within 24 hours, fixture content within seven days after final evaluation, proposal URLs after terminal access, evidence URLs only after appeal eligibility/terminal state plus 30 days, and all sensitive domain/audit content after 180 days with minimum tombstones/pseudonymization.
