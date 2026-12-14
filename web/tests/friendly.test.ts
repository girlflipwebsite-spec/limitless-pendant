import { describe, expect, it } from "vitest";
import {
  addedOn, dayName, daySummary, exportFormatsFor, friendlyDuration, friendlyExportStatus, friendlyOffset,
  friendlyStatus, friendlyTime, greetingFor, rangeLabel,
} from "@/lib/friendly";

describe("friendly time and length", () => {
  it("shows a 12 hour clock", () => {
    expect(friendlyTime("2026-12-09T14:15:02-08:00")).toBe("2:15 PM");
    expect(friendlyTime("2026-12-09T00:05:00-08:00")).toBe("12:05 AM");
    expect(friendlyTime("2026-12-09T12:00:00-08:00")).toBe("12:00 PM");
    expect(friendlyTime("2026-12-09T09:30:00-08:00")).toBe("9:30 AM");
  });

  it("says lengths in words", () => {
    expect(friendlyDuration(5000)).toBe("5 sec");
    expect(friendlyDuration(130000)).toBe("2 min 10 sec");
    expect(friendlyDuration(120000)).toBe("2 min");
    expect(friendlyDuration(3_900_000)).toBe("1 hr 5 min");
    expect(friendlyDuration(3_600_000)).toBe("1 hr");
  });

  it("shows where a line sits in a recording", () => {
    expect(friendlyOffset(5000)).toBe("0:05");
    expect(friendlyOffset(65000)).toBe("1:05");
    expect(friendlyOffset(3_723_000)).toBe("1:02:03");
  });
});

describe("friendly words", () => {
  it("names statuses without jargon", () => {
    expect(friendlyStatus("ready").label).toBe("Ready");
    expect(friendlyStatus("processing").label).toBe("Being written up");
    expect(friendlyStatus("queued").tone).toBe("wait");
    expect(friendlyStatus("failed").label).toBe("Could not be read");
    expect(friendlyExportStatus("ready").label).toBe("Ready to download");
  });

  it("greets by the hour", () => {
    expect(greetingFor(8)).toBe("Good morning");
    expect(greetingFor(14)).toBe("Good afternoon");
    expect(greetingFor(20)).toBe("Good evening");
  });

  it("names days and summarises them", () => {
    expect(dayName("2026-12-14", "2026-12-14")).toBe("Today");
    expect(dayName("2026-12-13", "2026-12-14")).toBe("Yesterday");
    expect(dayName("2026-12-01", "2026-12-14")).toContain("December 1");
    expect(daySummary(0, 0, true)).toContain("Nothing has been recorded yet today");
    expect(daySummary(1, 5000, false)).toBe("1 recording, 5 sec in total.");
    expect(daySummary(12, 130000, true)).toBe("So far today: 12 recordings, 2 min 10 sec in total.");
  });
});

describe("export choices", () => {
  it("picks the files for each choice", () => {
    expect(exportFormatsFor("text", "md")).toEqual(["md"]);
    expect(exportFormatsFor("text", "json")).toEqual(["json"]);
    expect(exportFormatsFor("audio", "md")).toEqual(["wav"]);
    expect(exportFormatsFor("both", "txt")).toEqual(["txt", "wav"]);
  });

  it("labels ranges", () => {
    expect(rangeLabel("2026-12-14", "2026-12-14", "2026-12-14")).toBe("Today");
    expect(rangeLabel("2026-12-08", "2026-12-14", "2026-12-14")).toBe("Dec 8 to Dec 14");
    expect(addedOn("2026-12-09T10:00:00Z")).toBe("Dec 9");
  });
});
