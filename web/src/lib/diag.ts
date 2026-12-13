/**
 * Debug log kept in memory in the browser (never sent anywhere, never saved).
 * It records the last API calls and errors so a problem can be copied as plain
 * text and pasted to the developer. It never stores tokens, API keys or transcript text.
 */

export interface DiagEvent {
  t: number; // ms since epoch
  kind: "api" | "error";
  method?: string;
  path?: string;
  status?: number; // 0 = no response at all
  ms?: number;
  message?: string;
  requestId?: string;
}

const MAX = 60;
const events: DiagEvent[] = [];
const listeners = new Set<() => void>();

export function recordEvent(e: Omit<DiagEvent, "t">): void {
  events.push({ t: Date.now(), ...e });
  if (events.length > MAX) events.shift();
  listeners.forEach((l) => l());
}

export function getEvents(): DiagEvent[] {
  return [...events];
}

export function clearEvents(): void {
  events.length = 0;
  listeners.forEach((l) => l());
}

export function subscribe(fn: () => void): () => void {
  listeners.add(fn);
  return () => listeners.delete(fn);
}

let installed = false;
/** Catches crashes and failed promises anywhere on the page. Safe to call twice. */
export function installGlobalCapture(): void {
  if (installed || typeof window === "undefined") return;
  installed = true;
  window.addEventListener("error", (ev) => {
    recordEvent({ kind: "error", message: `${ev.message} (${ev.filename?.split("/").pop() ?? "?"}:${ev.lineno})` });
  });
  window.addEventListener("unhandledrejection", (ev) => {
    const r = ev.reason as { message?: string } | string | undefined;
    recordEvent({ kind: "error", message: `Unhandled: ${typeof r === "string" ? r : (r?.message ?? "unknown")}` });
  });
}

export interface ServerCheck {
  serverUrl: string;
  reachable: boolean;
  healthStatus: number | null;
  latencyMs: number | null;
  error: string | null;
  hasSession: boolean;
  time: string;
}

const pad = (n: number) => String(n).padStart(2, "0");
function clock(t: number): string {
  const d = new Date(t);
  return `${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
}

/** The text a user copies and pastes to the developer. */
export function buildReport(check: ServerCheck | null, extra?: string): string {
  const nav = typeof navigator !== "undefined" ? navigator : undefined;
  const lines: string[] = [
    "REMEMO WEB DIAGNOSTIC REPORT",
    `Created: ${new Date().toString()}`,
    `App version: ${process.env.NEXT_PUBLIC_APP_VERSION ?? "?"} (built ${process.env.NEXT_PUBLIC_BUILD_TIME ?? "?"})`,
    `Page: ${typeof location !== "undefined" ? location.pathname + location.search : "?"}`,
    `Browser: ${nav?.userAgent ?? "?"}`,
    `Online: ${nav ? String(nav.onLine) : "?"}   Timezone: ${Intl.DateTimeFormat().resolvedOptions().timeZone}`,
    "",
  ];
  if (check) {
    lines.push(
      "SERVER CHECK",
      `  Server address (as the web app sees it): ${check.serverUrl}`,
      `  Reachable: ${check.reachable ? "yes" : "NO"}   Health status: ${check.healthStatus ?? "none"}   Latency: ${check.latencyMs ?? "?"} ms`,
      `  Signed in: ${check.hasSession ? "yes" : "no"}`,
      ...(check.error ? [`  Error: ${check.error}`] : []),
      "",
    );
  } else {
    lines.push("SERVER CHECK: not run yet", "");
  }
  if (extra) lines.push("CONTEXT", extra, "");
  lines.push("RECENT ACTIVITY (newest last)");
  const list = getEvents().slice(-30);
  if (list.length === 0) lines.push("  (nothing yet)");
  for (const e of list) {
    if (e.kind === "api") {
      lines.push(
        `  ${clock(e.t)}  ${e.method} ${e.path}  ->  ${e.status === 0 ? "NO RESPONSE" : e.status}  ${e.ms ?? "?"}ms` +
          `${e.message ? `  "${e.message}"` : ""}${e.requestId ? `  [${e.requestId.slice(0, 8)}]` : ""}`,
      );
    } else {
      lines.push(`  ${clock(e.t)}  ERROR  ${e.message}`);
    }
  }
  lines.push("", "(No passwords, API keys or transcript text are included in this report.)");
  return lines.join("\n");
}

export async function copyText(text: string): Promise<boolean> {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    // Older browsers / plain-http pages: fall back to a temporary textarea.
    try {
      const ta = document.createElement("textarea");
      ta.value = text;
      ta.style.position = "fixed";
      ta.style.opacity = "0";
      document.body.appendChild(ta);
      ta.select();
      const ok = document.execCommand("copy");
      ta.remove();
      return ok;
    } catch {
      return false;
    }
  }
}
