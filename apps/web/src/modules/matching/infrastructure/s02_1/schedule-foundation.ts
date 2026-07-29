import "server-only";

export type ScheduleSlot = {
  slotVersionId: string;
  weekday: number;
  slotNumber: number;
  startsAt: string;
  endsAt: string;
  supportedModes: string[];
};

export type CampusRoom = {
  code: string;
  name: string;
  capacity: number;
  capabilities: string[];
};

export type ScheduleFoundation = {
  timezone: string;
  slots: ScheduleSlot[];
  rooms: CampusRoom[];
};

export async function readScheduleFoundation(): Promise<ScheduleFoundation> {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) {
    return { timezone: "Asia/Ho_Chi_Minh", slots: [], rooms: [] };
  }

  const response = await fetch(
    `${url.replace(/\/$/, "")}/rest/v1/rpc/read_schedule_foundation`,
    {
      method: "POST",
      headers: {
        apikey: key,
        Authorization: `Bearer ${key}`,
        "Content-Type": "application/json",
      },
      body: "{}",
      cache: "no-store",
    },
  );
  if (!response.ok) throw new Error("SCHEDULE_FOUNDATION_UNAVAILABLE");
  const foundation = (await response.json()) as ScheduleFoundation;
  const occurrenceResponse = await fetch(
    `${url.replace(/\/$/, "")}/rest/v1/rpc/read_eligible_slot_occurrences`,
    {
      method: "POST",
      headers: {
        apikey: key,
        Authorization: `Bearer ${key}`,
        "Content-Type": "application/json",
      },
      body: "{}",
      cache: "no-store",
    },
  );
  if (!occurrenceResponse.ok)
    throw new Error("SCHEDULE_OCCURRENCES_UNAVAILABLE");
  return {
    ...foundation,
    slots: (await occurrenceResponse.json()) as ScheduleSlot[],
  };
}
