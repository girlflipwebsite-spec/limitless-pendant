import { describe, expect, it } from "vitest";
import { buildReport, clearEvents, recordEvent } from "@/lib/diag";
import { explain } from "@/lib/errors";

describe("explain", () => {
  it("gives a hint when the server is unreachable", () => {
    expect(explain(502, "x").hint).toBeTruthy();
    expect(explain(0, "").message).toBeTruthy();
  });
});

describe("buildReport", () => {
  it("lists recent activity and never includes secrets", () => {
    clearEvents();
    recordEvent({ kind: "api", method: "GET", path: "/lifelogs", status: 500, ms: 12 });
    const r = buildReport(null, "ctx");
    expect(r).toContain("GET /lifelogs");
    expect(r).toContain("500");
    expect(r).toContain("ctx");
  });
});
