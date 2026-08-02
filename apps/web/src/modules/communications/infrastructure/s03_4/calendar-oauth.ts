import "server-only";

import {
  createCipheriv,
  createDecipheriv,
  createHash,
  createHmac,
  randomBytes,
  timingSafeEqual,
} from "node:crypto";

const calendarScope = "https://www.googleapis.com/auth/calendar.events.owned";
const cookieName = "mentor_booking_calendar_oauth";

export function isCalendarOAuthConfigured() {
  return Boolean(
    process.env.GOOGLE_CALENDAR_CLIENT_ID &&
    process.env.GOOGLE_CALENDAR_CLIENT_SECRET &&
    process.env.GOOGLE_CALENDAR_REDIRECT_URI &&
    process.env.GOOGLE_CALENDAR_ORGANIZER_EMAIL?.trim() &&
    process.env.SUPABASE_URL &&
    process.env.SUPABASE_SERVICE_ROLE_KEY,
  );
}

function config() {
  const clientId = process.env.GOOGLE_CALENDAR_CLIENT_ID;
  const clientSecret = process.env.GOOGLE_CALENDAR_CLIENT_SECRET;
  const redirectUri = process.env.GOOGLE_CALENDAR_REDIRECT_URI;
  const organizerEmail =
    process.env.GOOGLE_CALENDAR_ORGANIZER_EMAIL?.trim().toLowerCase();
  const supabaseUrl = process.env.SUPABASE_URL;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (
    !clientId ||
    !clientSecret ||
    !redirectUri ||
    !organizerEmail ||
    !supabaseUrl ||
    !serviceKey
  )
    throw new Error("CALENDAR_OAUTH_NOT_CONFIGURED");
  return {
    clientId,
    clientSecret,
    redirectUri,
    organizerEmail,
    rpcUrl: `${supabaseUrl.replace(/\/$/, "")}/rest/v1/rpc`,
    serviceKey,
  };
}

async function rpc<T>(name: string, body: Record<string, unknown>): Promise<T> {
  const { rpcUrl, serviceKey } = config();
  const response = await fetch(`${rpcUrl}/${name}`, {
    method: "POST",
    headers: {
      apikey: serviceKey,
      Authorization: `Bearer ${serviceKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify(body),
    cache: "no-store",
  });
  if (!response.ok) throw new Error(`CALENDAR_RPC_${response.status}`);
  return (await response.json()) as T;
}

function tokenKey() {
  return createHash("sha256")
    .update(config().clientSecret)
    .update("mentor-booking:calendar-refresh-token:v1")
    .digest();
}

function encrypt(value: string) {
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", tokenKey(), iv);
  const ciphertext = Buffer.concat([
    cipher.update(value, "utf8"),
    cipher.final(),
  ]);
  return Buffer.concat([iv, cipher.getAuthTag(), ciphertext]).toString(
    "base64url",
  );
}

function decrypt(value: string) {
  const payload = Buffer.from(value, "base64url");
  if (payload.length < 29) throw new Error("CALENDAR_TOKEN_INVALID");
  const decipher = createDecipheriv(
    "aes-256-gcm",
    tokenKey(),
    payload.subarray(0, 12),
  );
  decipher.setAuthTag(payload.subarray(12, 28));
  return Buffer.concat([
    decipher.update(payload.subarray(28)),
    decipher.final(),
  ]).toString("utf8");
}

function sign(value: string) {
  return createHmac("sha256", config().clientSecret)
    .update(value)
    .digest("base64url");
}

export function createAuthorizationRequest() {
  const state = randomBytes(24).toString("base64url");
  const verifier = randomBytes(32).toString("base64url");
  const challenge = createHash("sha256").update(verifier).digest("base64url");
  const { clientId, redirectUri, organizerEmail } = config();
  const params = new URLSearchParams({
    client_id: clientId,
    redirect_uri: redirectUri,
    response_type: "code",
    scope: `openid email ${calendarScope}`,
    access_type: "offline",
    prompt: "consent",
    login_hint: organizerEmail,
    state,
    code_challenge: challenge,
    code_challenge_method: "S256",
  });
  const payload = Buffer.from(JSON.stringify({ state, verifier })).toString(
    "base64url",
  );
  return {
    authorizationUrl: `https://accounts.google.com/o/oauth2/v2/auth?${params}`,
    cookieValue: `${payload}.${sign(payload)}`,
  };
}

export function verifyAuthorizationState(
  cookieValue: string | undefined,
  state: string | null,
) {
  if (!cookieValue || !state) return null;
  const [payload, signature] = cookieValue.split(".");
  if (!payload || !signature) return null;
  const expected = sign(payload);
  if (
    signature.length !== expected.length ||
    !timingSafeEqual(Buffer.from(signature), Buffer.from(expected))
  )
    return null;
  try {
    const parsed = JSON.parse(
      Buffer.from(payload, "base64url").toString("utf8"),
    ) as { state?: string; verifier?: string };
    return parsed.state === state && parsed.verifier ? parsed.verifier : null;
  } catch {
    return null;
  }
}

async function accessToken() {
  const credential = await rpc<{
    outcome: string;
    refreshTokenCiphertext?: string;
  }>("read_central_calendar_credential", {});
  if (credential.outcome !== "CONNECTED" || !credential.refreshTokenCiphertext)
    throw new Error("CALENDAR_NOT_CONNECTED");
  const { clientId, clientSecret } = config();
  const body = new URLSearchParams({
    client_id: clientId,
    client_secret: clientSecret,
    refresh_token: decrypt(credential.refreshTokenCiphertext),
    grant_type: "refresh_token",
  });
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body,
    cache: "no-store",
  });
  const result = (await response.json()) as { access_token?: string };
  if (!response.ok || !result.access_token)
    throw new Error("CALENDAR_REFRESH_DENIED");
  return result.access_token;
}

export async function exchangeAuthorizationCode(
  code: string,
  verifier: string,
) {
  const { clientId, clientSecret, redirectUri, organizerEmail } = config();
  const body = new URLSearchParams({
    code,
    client_id: clientId,
    client_secret: clientSecret,
    redirect_uri: redirectUri,
    grant_type: "authorization_code",
    code_verifier: verifier,
  });
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body,
    cache: "no-store",
  });
  const token = (await response.json()) as {
    access_token?: string;
    refresh_token?: string;
    scope?: string;
  };
  if (!response.ok || !token.access_token || !token.refresh_token)
    throw new Error("CALENDAR_TOKEN_EXCHANGE_FAILED");
  const identity = await fetch(
    "https://openidconnect.googleapis.com/v1/userinfo",
    {
      headers: { Authorization: `Bearer ${token.access_token}` },
      cache: "no-store",
    },
  );
  const profile = (await identity.json()) as {
    email?: string;
    email_verified?: boolean;
  };
  if (
    !identity.ok ||
    !profile.email_verified ||
    profile.email?.trim().toLowerCase() !== organizerEmail
  )
    throw new Error("CALENDAR_WRONG_ORGANIZER");
  const scopes = (token.scope ?? "").split(" ").filter(Boolean);
  if (!scopes.includes(calendarScope)) throw new Error("CALENDAR_SCOPE_DENIED");
  const stored = await rpc<string>("store_central_calendar_credential", {
    p_organizer_email: organizerEmail,
    p_refresh_token_ciphertext: encrypt(token.refresh_token),
    p_scopes: scopes,
  });
  if (stored !== "STORED") throw new Error("CALENDAR_CREDENTIAL_REJECTED");
}

export async function runCentralCalendarSmoke() {
  let eventId: string | undefined;
  let access: string | undefined;
  try {
    access = await accessToken();
    eventId = `mb${randomBytes(12).toString("hex")}`;
    const headers = {
      Authorization: `Bearer ${access}`,
      "Content-Type": "application/json",
    };
    const start = new Date(Date.now() + 60 * 60 * 1000);
    const end = new Date(start.getTime() + 15 * 60 * 1000);
    const event = await fetch(
      "https://www.googleapis.com/calendar/v3/calendars/primary/events?conferenceDataVersion=1&sendUpdates=none",
      {
        method: "POST",
        headers,
        body: JSON.stringify({
          id: eventId,
          summary: "[TEST] Mentor Booking — tự xóa",
          start: {
            dateTime: start.toISOString(),
            timeZone: "Asia/Ho_Chi_Minh",
          },
          end: { dateTime: end.toISOString(), timeZone: "Asia/Ho_Chi_Minh" },
          conferenceData: {
            createRequest: {
              requestId: eventId,
              conferenceSolutionKey: { type: "hangoutsMeet" },
            },
          },
        }),
      },
    );
    if (!event.ok) throw new Error("CALENDAR_CREATE_FAILED");
    const created = (await event.json()) as { id?: string };
    if (!created.id) throw new Error("CALENDAR_CREATE_FAILED");
    eventId = created.id;
    let conferenceReady = false;
    for (let attempt = 0; attempt < 5; attempt += 1) {
      const read = await fetch(
        `https://www.googleapis.com/calendar/v3/calendars/primary/events/${encodeURIComponent(eventId)}`,
        { headers, cache: "no-store" },
      );
      if (!read.ok) throw new Error("CALENDAR_READBACK_FAILED");
      const projection = (await read.json()) as {
        conferenceData?: {
          entryPoints?: Array<{ entryPointType?: string; uri?: string }>;
        };
      };
      conferenceReady = Boolean(
        projection.conferenceData?.entryPoints?.some(
          (entry) =>
            entry.entryPointType === "video" &&
            entry.uri?.includes("meet.google.com"),
        ),
      );
      if (conferenceReady) break;
      await new Promise((resolve) => setTimeout(resolve, 700));
    }
    if (!conferenceReady) throw new Error("GOOGLE_MEET_NOT_READY");
    const deleted = await fetch(
      `https://www.googleapis.com/calendar/v3/calendars/primary/events/${encodeURIComponent(eventId)}?sendUpdates=none`,
      { method: "DELETE", headers },
    );
    if (!deleted.ok) throw new Error("CALENDAR_CLEANUP_FAILED");
    await rpc("record_calendar_capability_result", {
      p_outcome: "PASS",
      p_reason:
        "Đã tạo, đọc lại Meet link và xóa event thử bằng tài khoản organizer.",
    });
    return { outcome: "PASS" as const };
  } catch (error) {
    if (eventId && access) {
      await fetch(
        `https://www.googleapis.com/calendar/v3/calendars/primary/events/${encodeURIComponent(eventId)}?sendUpdates=none`,
        { method: "DELETE", headers: { Authorization: `Bearer ${access}` } },
      ).catch(() => undefined);
    }
    const code =
      error instanceof Error ? error.message : "CALENDAR_UNKNOWN_FAILURE";
    await rpc("record_calendar_capability_result", {
      p_outcome: "FAIL",
      p_reason: `Kiểm tra Calendar không thành công: ${code}`,
    }).catch(() => undefined);
    return { outcome: "FAIL" as const, code };
  }
}

type OnlineMeetingDraft = {
  meetingId: string;
  projectTitle: string;
  startsAt: string;
  endsAt: string;
  attendees: string[];
};

type CalendarEventProjection = {
  id?: string;
  conferenceData?: {
    entryPoints?: Array<{ entryPointType?: string; uri?: string }>;
  };
};

function meetUrlFrom(event: CalendarEventProjection) {
  return event.conferenceData?.entryPoints?.find(
    (entry) =>
      entry.entryPointType === "video" &&
      entry.uri?.startsWith("https://meet.google.com/"),
  )?.uri;
}

/**
 * Creates one idempotent Calendar event for a meeting that is already reserved
 * in the database. The caller commits its projection only after this function
 * returns a usable Meet URL.
 */
export async function provisionOnlineMeeting(draft: OnlineMeetingDraft) {
  const access = await accessToken();
  const eventId = "mb" + draft.meetingId.replace(/-/g, "");
  const headers = {
    Authorization: "Bearer " + access,
    "Content-Type": "application/json",
  };
  const eventUrl =
    "https://www.googleapis.com/calendar/v3/calendars/primary/events/" +
    encodeURIComponent(eventId);
  const payload = {
    id: eventId,
    summary: "Mentor Booking · " + draft.projectTitle,
    description:
      "Cuộc gặp được tạo bởi hệ thống Mentor Booking. Vui lòng thay đổi hoặc hủy lịch trong ứng dụng.",
    start: { dateTime: draft.startsAt, timeZone: "Asia/Ho_Chi_Minh" },
    end: { dateTime: draft.endsAt, timeZone: "Asia/Ho_Chi_Minh" },
    attendees: draft.attendees.map((email) => ({ email })),
    guestsCanModify: false,
    guestsCanInviteOthers: false,
    guestsCanSeeOtherGuests: true,
    conferenceData: {
      createRequest: {
        requestId: eventId,
        conferenceSolutionKey: { type: "hangoutsMeet" },
      },
    },
  };
  const created = await fetch(
    eventUrl + "?conferenceDataVersion=1&sendUpdates=all",
    {
      method: "PUT",
      headers,
      body: JSON.stringify(payload),
      cache: "no-store",
    },
  );
  if (!created.ok) throw new Error("CALENDAR_EVENT_CREATE_FAILED");

  for (let attempt = 0; attempt < 7; attempt += 1) {
    const read = await fetch(eventUrl, { headers, cache: "no-store" });
    if (!read.ok) throw new Error("CALENDAR_EVENT_READBACK_FAILED");
    const projection = (await read.json()) as CalendarEventProjection;
    const meetUrl = meetUrlFrom(projection);
    if (projection.id === eventId && meetUrl) {
      return { eventId, meetUrl };
    }
    await new Promise((resolve) => setTimeout(resolve, 700));
  }
  throw new Error("GOOGLE_MEET_NOT_READY");
}

export async function deleteOnlineMeetingEvent(eventId: string) {
  const access = await accessToken();
  const response = await fetch(
    "https://www.googleapis.com/calendar/v3/calendars/primary/events/" +
      encodeURIComponent(eventId) +
      "?sendUpdates=all",
    { method: "DELETE", headers: { Authorization: "Bearer " + access } },
  );
  if (!response.ok && response.status !== 404) {
    throw new Error("CALENDAR_EVENT_CLEANUP_FAILED");
  }
}

export async function removeOnlineMeetingAttendee(
  eventId: string,
  email: string,
) {
  const access = await accessToken();
  const url =
    "https://www.googleapis.com/calendar/v3/calendars/primary/events/" +
    encodeURIComponent(eventId);
  const headers = {
    Authorization: "Bearer " + access,
    "Content-Type": "application/json",
  };
  const current = await fetch(url, { headers, cache: "no-store" });
  if (!current.ok) throw new Error("CALENDAR_EVENT_READBACK_FAILED");
  const event = (await current.json()) as CalendarEventProjection & {
    attendees?: Array<{ email?: string }>;
  };
  const attendees = (event.attendees ?? []).filter(
    (item) => item.email?.toLowerCase() !== email.toLowerCase(),
  );
  const patched = await fetch(url + "?sendUpdates=all", {
    method: "PATCH",
    headers,
    body: JSON.stringify({ attendees }),
    cache: "no-store",
  });
  if (!patched.ok) throw new Error("CALENDAR_ATTENDEE_REMOVE_FAILED");
  const readback = await fetch(url, { headers, cache: "no-store" });
  if (!readback.ok) throw new Error("CALENDAR_EVENT_READBACK_FAILED");
  const verified = (await readback.json()) as CalendarEventProjection & {
    attendees?: Array<{ email?: string }>;
  };
  return !(verified.attendees ?? []).some(
    (item) => item.email?.toLowerCase() === email.toLowerCase(),
  );
}

export async function recreateOnlineMeetingWithoutAttendee(
  eventId: string,
  email: string,
  generation: number,
) {
  const access = await accessToken();
  const base =
    "https://www.googleapis.com/calendar/v3/calendars/primary/events/";
  const headers = {
    Authorization: "Bearer " + access,
    "Content-Type": "application/json",
  };
  const current = await fetch(base + encodeURIComponent(eventId), {
    headers,
    cache: "no-store",
  });
  if (!current.ok) throw new Error("CALENDAR_EVENT_READBACK_FAILED");
  const old = (await current.json()) as CalendarEventProjection &
    Record<string, unknown> & { attendees?: Array<{ email?: string }> };
  const newId = `${eventId}g${generation}`;
  const payload: Record<string, unknown> = {
    ...old,
    id: newId,
    attendees: (old.attendees ?? []).filter(
      (item) => item.email?.toLowerCase() !== email.toLowerCase(),
    ),
    conferenceData: {
      createRequest: {
        requestId: newId,
        conferenceSolutionKey: { type: "hangoutsMeet" },
      },
    },
  };
  for (const key of [
    "etag",
    "created",
    "updated",
    "htmlLink",
    "iCalUID",
    "kind",
  ])
    delete payload[key];
  const created = await fetch(
    base +
      encodeURIComponent(newId) +
      "?conferenceDataVersion=1&sendUpdates=all",
    {
      method: "PUT",
      headers,
      body: JSON.stringify(payload),
      cache: "no-store",
    },
  );
  if (!created.ok) throw new Error("CALENDAR_EVENT_RECREATE_FAILED");
  for (let attempt = 0; attempt < 7; attempt += 1) {
    const read = await fetch(base + encodeURIComponent(newId), {
      headers,
      cache: "no-store",
    });
    if (!read.ok) throw new Error("CALENDAR_EVENT_READBACK_FAILED");
    const projection = (await read.json()) as CalendarEventProjection;
    const meetUrl = meetUrlFrom(projection);
    if (projection.id === newId && meetUrl) {
      await deleteOnlineMeetingEvent(eventId);
      return { eventId: newId, meetUrl };
    }
    await new Promise((resolve) => setTimeout(resolve, 700));
  }
  throw new Error("GOOGLE_MEET_NOT_READY");
}

export async function readCentralCalendarStatus() {
  return rpc<{
    outcome: "PASS" | "FAIL" | "UNAVAILABLE";
    reason: string;
    updatedAt?: string;
  }>("read_calendar_capability_status", {});
}

export const calendarOAuthCookie = { name: cookieName, maxAge: 10 * 60 };
