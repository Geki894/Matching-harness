"use server";

import { cookies } from "next/headers";
import { randomBytes } from "node:crypto";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import {
  cancelFinalOnlineRecovery,
  completeRecipientContainmentWithRecreatedEvent,
  resolveLateCancellation,
  resolveOnlineRecoveryWithManualMeet,
  resolveRecipientContainment,
  reviewProfessionalProfile,
  reopenProfessionalProfile,
  revokeProfessionalProfile,
} from "../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";
import {
  recreateOnlineMeetingWithoutAttendee,
  removeOnlineMeetingAttendee,
} from "../../../src/modules/communications/infrastructure/s03_4/calendar-oauth";
import {
  runBrevoDemoSmoke,
  sendBrevoDemoEmail,
} from "../../../src/modules/communications/infrastructure/s03_2/brevo-mail";
import {
  issuePersonInvitation,
  recordPersonInvitationDelivery,
} from "../../../src/modules/groups/infrastructure/s04_6/person-invitation-adapter";
import { reviewLeaderRosterProposal } from "../../../src/modules/groups/infrastructure/s04_3/leader-transfer-adapter";
import { resolveDeadLetter } from "../../../src/modules/communications/infrastructure/s03_1/outbox-operations-adapter";
import { issueAdminInvitation } from "../../../src/modules/identity/infrastructure/s01_3/otp-adapter";

export async function resolveDeadLetterAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const deadLetterId = String(formData.get("deadLetterId") ?? "");
  const decision = String(formData.get("decision") ?? "");
  const reason = String(formData.get("reason") ?? "").trim();
  if (
    !deadLetterId ||
    !["ACKNOWLEDGE", "REQUEUE", "SUPERSEDE"].includes(decision) ||
    !reason
  ) {
    redirect("/quan-tri?outbox=failed");
  }
  try {
    const outcome = await resolveDeadLetter({
      adminToken: token,
      deadLetterId,
      decision: decision as "ACKNOWLEDGE" | "REQUEUE" | "SUPERSEDE",
      reason,
    });
    revalidatePath("/quan-tri");
    redirect(
      `/quan-tri?outbox=${outcome === "RESOLVED" ? "resolved" : "failed"}`,
    );
  } catch {
    redirect("/quan-tri?outbox=failed");
  }
}

export async function runBrevoDemoSmokeAction() {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const { resolvePrivilegedSession } =
    await import("../../../src/modules/identity/infrastructure/s01_3/otp-adapter");
  if ((await resolvePrivilegedSession(token)).outcome !== "AUTHORIZED") {
    redirect("/quan-tri/dang-nhap");
  }
  const result = await runBrevoDemoSmoke();
  revalidatePath("/quan-tri");
  redirect(`/quan-tri?mail=${result.outcome.toLowerCase()}`);
}

export async function issuePersonInvitationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  const targetKind = String(formData.get("targetKind") ?? "");
  if (
    !/^\S+@\S+\.\S+$/.test(email) ||
    !["LEADER", "MENTOR", "INVESTOR"].includes(targetKind)
  ) {
    redirect("/quan-tri?invite=invalid");
  }

  let destination = "/quan-tri?invite=failed";
  try {
    const invitationToken = randomBytes(32).toString("base64url");
    const result = await issuePersonInvitation({
      adminToken: token,
      email,
      targetKind: targetKind as "LEADER" | "MENTOR" | "INVESTOR",
      token: invitationToken,
    });
    if (result.outcome !== "PENDING_DELIVERY" || !result.invitationId) {
      destination = "/quan-tri?invite=failed";
    } else {
      const mail = await sendBrevoDemoEmail({
        recipient: email,
        subject: "Mentor Booking · Lời mời tham gia demo",
        textContent: `Bạn nhận được lời mời ${targetKind} cho Mentor Booking. Xác nhận mailbox tại http://localhost:3000/tham-gia?token=${invitationToken}. Việc nhận email không tự cấp quyền.`,
        htmlContent: `<p>Bạn nhận được lời mời <strong>${targetKind}</strong> cho Mentor Booking.</p><p><a href="http://localhost:3000/tham-gia?token=${invitationToken}">Xác nhận mailbox</a></p><p>Việc nhận email không tự cấp quyền.</p>`,
      });
      if (mail.outcome === "ACCEPTED" && mail.receipt) {
        await recordPersonInvitationDelivery({
          adminToken: token,
          invitationId: result.invitationId,
          providerReceipt: mail.receipt,
          outcome: "ACCEPTED",
        });
        destination = "/quan-tri?invite=delivered";
      } else if (mail.outcome === "REJECTED") {
        await recordPersonInvitationDelivery({
          adminToken: token,
          invitationId: result.invitationId,
          providerReceipt: `brevo-rejected:${mail.status ?? "unknown"}`,
          outcome: "REJECTED",
        });
        destination = "/quan-tri?invite=failed";
      } else {
        // A disarmed or allowlist-blocked adapter creates only the durable internal invite.
        destination = "/quan-tri?invite=queued";
      }
    }
  } catch {
    destination = "/quan-tri?invite=failed";
  }
  redirect(destination);
}

export async function issueAdminInvitationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const email = String(formData.get("email") ?? "")
    .trim()
    .toLowerCase();
  if (!/^\S+@\S+\.\S+$/.test(email)) {
    redirect("/quan-tri?adminInvite=invalid");
  }

  try {
    const invitationToken = randomBytes(32).toString("base64url");
    const result = await issueAdminInvitation({
      adminToken: token,
      email,
      invitationToken,
    });
    if (result.outcome !== "PENDING") {
      redirect("/quan-tri?adminInvite=failed");
    }
    const mail = await sendBrevoDemoEmail({
      recipient: email,
      subject: "Mentor Booking · Lời mời quản trị viên",
      textContent: `Bạn được mời làm quản trị viên Mentor Booking. Mở trang /quan-tri/kich-hoat, nhập email ${email} và mã lời mời trong email này: ${invitationToken}`,
      htmlContent: `<p>Bạn được mời làm <strong>quản trị viên</strong> Mentor Booking.</p><p>Hãy mở trang kích hoạt, nhập email <strong>${email}</strong> và mã lời mời trong email này.</p><p>Mã lời mời: <code>${invitationToken}</code></p>`,
    });
    revalidatePath("/quan-tri");
    redirect(
      `/quan-tri?adminInvite=${mail.outcome === "ACCEPTED" ? "delivered" : "queued"}`,
    );
  } catch {
    redirect("/quan-tri?adminInvite=failed");
  }
}

export async function resolveLateCancellationAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await resolveLateCancellation({
    adminToken: token,
    lateRequestId: String(formData.get("lateRequestId") ?? ""),
    decision: String(formData.get("decision")) as "APPROVE" | "DENY",
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
}

export async function decideProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const outcome = await reviewProfessionalProfile({
    adminToken: token,
    profileId: String(formData.get("profileId")),
    expectedVersion: Number(formData.get("version")),
    decision: String(formData.get("decision")) as "APPROVE" | "REJECT",
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
  const notice =
    outcome === "ACTIVE" || outcome === "REJECTED"
      ? outcome.toLowerCase()
      : outcome === "SELF_REVIEW_FORBIDDEN"
        ? "self-review"
        : outcome === "ADMIN_STEP_UP_REQUIRED"
          ? "step-up"
          : "failed";
  redirect(`/quan-tri?professional=${notice}`);
}
export async function reopenProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const outcome = await reopenProfessionalProfile({
    adminToken: token,
    profileId: String(formData.get("profileId")),
    expectedVersion: Number(formData.get("version")),
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
  redirect(
    `/quan-tri?professional=${outcome === "REOPENED" ? "reopened" : "failed"}`,
  );
}
export async function revokeProfessionalProfileAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const outcome = await revokeProfessionalProfile({
    adminToken: token,
    profileId: String(formData.get("profileId")),
    expectedVersion: Number(formData.get("version")),
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
  redirect(
    `/quan-tri?professional=${outcome === "REVOKED" ? "revoked" : "failed"}`,
  );
}

export async function reviewLeaderRosterProposalAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await reviewLeaderRosterProposal({
    adminToken: token,
    proposalId: String(formData.get("proposalId") ?? ""),
    decision: String(formData.get("decision") ?? "") as "APPROVE" | "REJECT",
    reason: String(formData.get("reason") ?? ""),
  });
  revalidatePath("/quan-tri");
}

export async function containRecipientAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  const eventId = String(formData.get("providerEventId") ?? "");
  const email = String(formData.get("recipientEmail") ?? "");
  let removed = false;
  try {
    removed = eventId
      ? await removeOnlineMeetingAttendee(eventId, email)
      : false;
  } catch {
    removed = false;
  }
  if (!removed && eventId) {
    try {
      const replacement = await recreateOnlineMeetingWithoutAttendee(
        eventId,
        email,
        Number(formData.get("generation")),
      );
      await completeRecipientContainmentWithRecreatedEvent({
        adminToken: token,
        incidentId: String(formData.get("incidentId")),
        generation: Number(formData.get("generation")),
        providerEventId: replacement.eventId,
        meetUrl: replacement.meetUrl,
      });
      revalidatePath("/quan-tri");
      return;
    } catch {
      // Keep the containment incident visible; no unverified success is recorded.
    }
  }
  await resolveRecipientContainment({
    adminToken: token,
    incidentId: String(formData.get("incidentId")),
    generation: Number(formData.get("generation")),
    targetAbsent: removed,
    providerProof: { eventId, recipientEmail: email, readBackAbsent: removed },
  });
  revalidatePath("/quan-tri");
}

export async function provideManualMeetAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await resolveOnlineRecoveryWithManualMeet({
    adminToken: token,
    incidentId: String(formData.get("incidentId") ?? ""),
    meetUrl: String(formData.get("meetUrl") ?? ""),
  });
  revalidatePath("/quan-tri");
}

export async function cancelFinalRecoveryAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) return;
  await cancelFinalOnlineRecovery(
    token,
    String(formData.get("incidentId") ?? ""),
  );
  revalidatePath("/quan-tri");
}

export async function resolveOutcomeDisputeAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const disputeId = String(formData.get("disputeId") ?? "");
  const resolution = String(formData.get("resolution") ?? "COMPLETED") as
    "COMPLETED" | "IDENTIFIED_SIDE_NO_SHOW" | "INSUFFICIENT_EVIDENCE";
  const faultSide = String(formData.get("faultSide") ?? "NONE") as
    "GROUP" | "PROFESSIONAL" | "BOTH" | "NONE";
  const reason = String(formData.get("reason") ?? "").trim();
  if (!disputeId || !reason) redirect("/quan-tri?dispute=failed");
  try {
    const { resolveOutcomeDispute } =
      await import("../../../src/modules/feedback/infrastructure/feedback-adapter");
    await resolveOutcomeDispute({
      adminSessionToken: token,
      disputeId,
      resolution,
      faultSide,
      reason,
    });
    revalidatePath("/quan-tri");
    redirect("/quan-tri?dispute=resolved");
  } catch {
    redirect("/quan-tri?dispute=failed");
  }
}

export async function issueAdminSanctionAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const targetType = String(formData.get("targetType") ?? "PROFESSIONAL") as
    "GROUP" | "PROFESSIONAL";
  const targetId = String(formData.get("targetId") ?? "");
  const sanctionType = String(formData.get("sanctionType") ?? "WARNING") as
    | "WARNING"
    | "RESTRICT_MATCHING"
    | "SOFT_BAN_TEMPORARY"
    | "SOFT_BAN_INDEFINITE";
  const durationDaysStr = formData.get("durationDays");
  const durationDays = durationDaysStr ? Number(durationDaysStr) : undefined;
  const reason = String(formData.get("reason") ?? "").trim();

  if (!targetId || !reason) redirect("/quan-tri?sanction=failed");
  try {
    const { issueAdminSanction } =
      await import("../../../src/modules/enforcement/infrastructure/enforcement-adapter");
    await issueAdminSanction({
      adminSessionToken: token,
      targetType,
      targetId,
      sanctionType,
      durationDays,
      reason,
    });
    revalidatePath("/quan-tri");
    redirect("/quan-tri?sanction=created");
  } catch {
    redirect("/quan-tri?sanction=failed");
  }
}

export async function decideSanctionAppealAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_admin_session")?.value;
  if (!token) redirect("/quan-tri/dang-nhap");
  const appealId = String(formData.get("appealId") ?? "");
  const decision = String(formData.get("decision") ?? "UPHOLD") as
    "UPHOLD" | "SHORTEN" | "NARROW" | "LIFT";
  const reason = String(formData.get("reason") ?? "").trim();
  const newDurationStr = formData.get("newDurationDays");
  const newDurationDays = newDurationStr ? Number(newDurationStr) : undefined;

  if (!appealId || !reason) redirect("/quan-tri?appeal=failed");
  try {
    const { decideSanctionAppeal } =
      await import("../../../src/modules/enforcement/infrastructure/enforcement-adapter");
    await decideSanctionAppeal({
      adminSessionToken: token,
      appealId,
      decision,
      reason,
      newDurationDays,
    });
    revalidatePath("/quan-tri");
    redirect("/quan-tri?appeal=decided");
  } catch {
    redirect("/quan-tri?appeal=failed");
  }
}
