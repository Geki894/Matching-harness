"use server";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { randomUUID } from "node:crypto";
import {
  submitMeetingFeedback,
  amendMeetingFeedback,
  createOrUpdateMeetingNote,
} from "../../../src/modules/feedback/infrastructure/feedback-adapter";

export async function submitFeedbackAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const meetingId = String(formData.get("meetingId") ?? "");
  const reportedOutcome = String(
    formData.get("reportedOutcome") ?? "COMPLETED",
  ) as "COMPLETED" | "NO_SHOW";
  const ratingStr = formData.get("rating");
  const rating = ratingStr ? Number(ratingStr) : undefined;
  const privateComment = String(formData.get("privateComment") ?? "");

  await submitMeetingFeedback({
    sessionToken: token,
    meetingId,
    reportedOutcome,
    rating,
    privateComment,
    idempotencyKey: `fb-ui-${randomUUID()}`,
  });

  redirect(`/danh-gia-cuoc-hop?meetingId=${meetingId}&submitted=true`);
}

export async function amendFeedbackAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const meetingId = String(formData.get("meetingId") ?? "");
  const expectedVersion = Number(formData.get("expectedVersion") ?? 1);
  const reportedOutcome = String(
    formData.get("reportedOutcome") ?? "COMPLETED",
  ) as "COMPLETED" | "NO_SHOW";
  const ratingStr = formData.get("rating");
  const rating = ratingStr ? Number(ratingStr) : undefined;
  const privateComment = String(formData.get("privateComment") ?? "");

  await amendMeetingFeedback({
    sessionToken: token,
    meetingId,
    expectedVersion,
    reportedOutcome,
    rating,
    privateComment,
  });

  redirect(`/danh-gia-cuoc-hop?meetingId=${meetingId}&amended=true`);
}

export async function saveNoteAction(formData: FormData) {
  const token = (await cookies()).get("mentor_booking_session")?.value;
  if (!token) redirect("/dang-nhap");

  const meetingId = String(formData.get("meetingId") ?? "");
  const visibility = String(formData.get("visibility") ?? "PRIVATE_ADMIN") as
    "PRIVATE_ADMIN" | "SHARED_COUNTERPARTY";
  const content = String(formData.get("content") ?? "");
  const noteId = formData.get("noteId")
    ? String(formData.get("noteId"))
    : undefined;

  await createOrUpdateMeetingNote({
    sessionToken: token,
    meetingId,
    visibility,
    content,
    noteId,
  });

  redirect(`/danh-gia-cuoc-hop?meetingId=${meetingId}&savedNote=true`);
}
