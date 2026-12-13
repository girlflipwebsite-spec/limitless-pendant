import { describe, expect, it } from "vitest";
import {
  addDays,
  clockTime,
  formatDuration,
  isDateString,
  toDateString,
} from "@/lib/dates";
import { transcriptMarkdown } from "@/lib/transcript";
import type { Lifelog } from "@/lib/types";

describe("dates", () => {
  it("adds days across month and year boundaries", () => {
    expect(addDays("2026-12-31", 1)).toBe("2027-01-01");
    expect(addDays("2026-03-01", -1)).toBe("2026-02-28");
    expect(addDays("2024-02-28", 1)).toBe("2024-02-29");
  });

  it("formats local dates and validates strings", () => {
    expect(toDateString(new Date(2026, 11, 9))).toBe("2026-12-09");
    expect(isDateString("2026-12-09")).toBe(true);
    expect(isDateString("2026-02-30")).toBe(false);
    expect(isDateString("12/09/2026")).toBe(false);
  });

  it("reads the clock in the string's own offset", () => {
    expect(clockTime("2026-12-09T09:05:02.679000-08:00")).toBe("09:05");
  });

  it("formats durations", () => {
    expect(formatDuration(0)).toBe("0s");
    expect(formatDuration(13620)).toBe("14s");
    expect(formatDuration(125000)).toBe("2m 5s");
    expect(formatDuration(3_900_000)).toBe("1h 5m");
  });
});

describe("transcript markdown", () => {
  it("lists timestamped lines and skips headings", () => {
    const log = {
      title: "Hello",
      contents: [
        { type: "heading1", content: "Hello" },
        { type: "blockquote", content: "Hi there", startTime: "2026-12-09T09:00:21-08:00" },
      ],
    } as Lifelog;
    expect(transcriptMarkdown(log)).toBe("# Hello\n\n- **[09:00:21]** Hi there\n");
  });
});
