/** Plain-language helpers: turn times, lengths and statuses into words a non-technical person reads at a glance. */

import { addDays, formatDayLong } from "./dates";

/** "2:15 PM" from an ISO string, reading the clock in the string's own offset. */
export function friendlyTime(iso: string): string {
  const h = Number(iso.slice(11, 13));
  const m = iso.slice(14, 16);
  return `${h % 12 === 0 ? 12 : h % 12}:${m} ${h >= 12 ? "PM" : "AM"}`;
}

/** "5 sec", "2 min 10 sec", "1 hr 5 min". */
export function friendlyDuration(ms: number): string {
  const total = Math.max(0, Math.round(ms / 1000));
  if (total < 60) return `${total} sec`;
  const minutes = Math.floor(total / 60);
  const seconds = total % 60;
  if (minutes < 60) return seconds ? `${minutes} min ${seconds} sec` : `${minutes} min`;
  const hours = Math.floor(minutes / 60);
  const rest = minutes % 60;
  return rest ? `${hours} hr ${rest} min` : `${hours} hr`;
}

/** "0:05" or "1:02:03": where a line sits inside its recording. */
export function friendlyOffset(ms: number): string {
  const total = Math.max(0, Math.floor(ms / 1000));
  const h = Math.floor(total / 3600);
  const m = Math.floor((total % 3600) / 60);
  const s = total % 60;
  const ss = String(s).padStart(2, "0");
  return h ? `${h}:${String(m).padStart(2, "0")}:${ss}` : `${m}:${ss}`;
}

export type FriendlyStatus = { label: string; hint: string; tone: "ok" | "wait" | "bad" };

/** What a recording's state means, in words. */
export function friendlyStatus(status: string): FriendlyStatus {
  switch (status) {
    case "ready":
      return { label: "Ready", hint: "You can listen to it and read what was said.", tone: "ok" };
    case "queued":
    case "processing":
      return { label: "Being written up", hint: "The words are being written down. This page updates by itself.", tone: "wait" };
    case "failed":
      return { label: "Could not be read", hint: "The audio could not be turned into text. Your recording is still safe.", tone: "bad" };
    default:
      return { label: status, hint: "", tone: "wait" };
  }
}

/** Same idea for download files being prepared. */
export function friendlyExportStatus(status: string): FriendlyStatus {
  switch (status) {
    case "ready":
      return { label: "Ready to download", hint: "", tone: "ok" };
    case "queued":
    case "processing":
      return { label: "Getting it ready…", hint: "This can take a minute for a lot of days.", tone: "wait" };
    case "failed":
      return { label: "Could not be made", hint: "Please try again.", tone: "bad" };
    default:
      return { label: status, hint: "", tone: "wait" };
  }
}

/** "Good morning" / "Good afternoon" / "Good evening" for an hour 0-23. */
export function greetingFor(hour: number): string {
  if (hour < 5) return "Hello";
  if (hour < 12) return "Good morning";
  if (hour < 18) return "Good afternoon";
  return "Good evening";
}

/** "Today", "Yesterday", or "Monday, December 14, 2026". */
export function dayName(date: string, today: string): string {
  if (date === today) return "Today";
  if (date === addDays(today, -1)) return "Yesterday";
  return formatDayLong(date);
}

/** One friendly sentence about a day. */
export function daySummary(count: number, totalMs: number, isToday: boolean): string {
  if (count === 0) {
    return isToday
      ? "Nothing has been recorded yet today. New recordings show up here by themselves."
      : "Nothing was recorded on this day.";
  }
  const things = count === 1 ? "1 recording" : `${count} recordings`;
  const length = friendlyDuration(totalMs);
  return isToday ? `So far today: ${things}, ${length} in total.` : `${things}, ${length} in total.`;
}

export type ExportKind = "text" | "audio" | "both";

/** Which export files to make for a choice on the Export page. */
export function exportFormatsFor(kind: ExportKind, textFormat: "md" | "txt" | "json"): ("md" | "txt" | "json" | "wav")[] {
  if (kind === "audio") return ["wav"];
  if (kind === "text") return [textFormat];
  return [textFormat, "wav"];
}

/** "Today", "Yesterday", "Dec 8 to Dec 14", used to name an export. */
export function rangeLabel(start: string, end: string, today: string): string {
  if (start === end) return dayName(start, today).replace(/, \d{4}$/, "");
  const short = (d: string) => {
    const [y, m, day] = d.split("-").map(Number) as [number, number, number];
    return new Date(y, m - 1, day).toLocaleDateString("en-US", { month: "short", day: "numeric" });
  };
  return `${short(start)} to ${short(end)}`;
}

/** "Added Dec 9" from "2026-12-09T10:00:00Z". */
export function addedOn(iso: string): string {
  const [y, m, d] = iso.slice(0, 10).split("-").map(Number) as [number, number, number];
  return new Date(y, m - 1, d).toLocaleDateString("en-US", { month: "short", day: "numeric" });
}
