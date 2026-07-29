"use server";

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import {
  replaceAdminSchedule,
  upsertAdminRoom,
  upsertAdminTaxonomy,
} from "../../../../src/modules/matching/infrastructure/s02_2/request-draft-adapter";

const path = "/quan-tri/cau-hinh";
async function token() {
  return (await cookies()).get("mentor_booking_admin_session")?.value;
}
const refresh = () => revalidatePath(path);
const finish = (outcome: string, resource: string) => {
  refresh();
  const notice =
    outcome === "UPDATED" || outcome === "SAVED"
      ? `${resource}:saved`
      : `${resource}:failed`;
  redirect(`${path}?notice=${notice}`);
};

export async function saveTaxonomyAction(data: FormData) {
  const value = await token();
  if (!value) redirect("/quan-tri/dang-nhap");
  const outcome = await upsertAdminTaxonomy({
    adminToken: value,
    expectedVersion: Number(data.get("version")),
    code: String(data.get("code") ?? ""),
    label: String(data.get("label") ?? ""),
    kind: String(data.get("kind") ?? ""),
    active: data.get("active") === "on",
  });
  finish(outcome, "taxonomy");
}
export async function saveRoomAction(data: FormData) {
  const value = await token();
  if (!value) redirect("/quan-tri/dang-nhap");
  const outcome = await upsertAdminRoom({
    adminToken: value,
    expectedVersion: Number(data.get("version")),
    code: String(data.get("code") ?? ""),
    name: String(data.get("name") ?? ""),
    capacity: Number(data.get("capacity")),
    capabilities: data.getAll("capabilities").map(String),
  });
  finish(outcome, "room");
}
export async function saveScheduleAction(data: FormData) {
  const value = await token();
  if (!value) redirect("/quan-tri/dang-nhap");
  const slots = Array.from({ length: 24 }, (_, index) => {
    const weekday = Math.floor(index / 4) + 1;
    const slotNumber = (index % 4) + 1;
    return {
      weekday,
      slotNumber,
      startsAt: String(data.get(`start-${weekday}-${slotNumber}`) ?? ""),
      endsAt: String(data.get(`end-${weekday}-${slotNumber}`) ?? ""),
      modes: data.getAll(`mode-${weekday}-${slotNumber}`).map(String),
    };
  });
  const outcome = await replaceAdminSchedule({
    adminToken: value,
    expectedVersion: Number(data.get("version")),
    slots,
  });
  finish(outcome, "schedule");
}
