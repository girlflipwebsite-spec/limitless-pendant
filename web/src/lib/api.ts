import type {
  ApiKey,
  ApiKeyCreated,
  ExportFormat,
  ExportJob,
  LifelogList,
  LifelogOne,
} from "./types";

import { recordEvent } from "./diag";
import { ApiError, explain } from "./errors";

export { ApiError };

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const method = init?.method ?? "GET";
  const started = performance.now();
  let res: Response;
  try {
    res = await fetch(`/api/v1${path}`, init);
  } catch {
    const { message, hint } = explain(0);
    recordEvent({ kind: "api", method, path: path.split("?")[0], status: 0, ms: Math.round(performance.now() - started), message });
    throw new ApiError(message, 0, hint, "network", path);
  }
  const ms = Math.round(performance.now() - started);
  const requestId = res.headers.get("x-request-id") ?? undefined;
  if (res.status === 401 && typeof window !== "undefined") {
    recordEvent({ kind: "api", method, path: path.split("?")[0], status: 401, ms, requestId });
    // A full page load on purpose: it also clears every cached query.
    // eslint-disable-next-line @next/next/no-location-assign-relative-destination
    window.location.assign("/login");
    throw new ApiError("Please sign in again.", 401);
  }
  if (!res.ok) {
    let serverMessage: string | undefined;
    let code: string | undefined;
    let serverHint: string | undefined;
    try {
      const body = (await res.json()) as { message?: string; detail?: string; error?: string; hint?: string };
      serverMessage = body.message ?? (typeof body.detail === "string" ? body.detail : undefined);
      code = body.error;
      serverHint = body.hint;
    } catch {
      /* keep the generic message */
    }
    const e = explain(res.status, serverMessage);
    recordEvent({ kind: "api", method, path: path.split("?")[0], status: res.status, ms, message: serverMessage ?? e.message, requestId });
    throw new ApiError(serverMessage || e.message, res.status, serverHint ?? e.hint, code, path, requestId);
  }
  recordEvent({ kind: "api", method, path: path.split("?")[0], status: res.status, ms, requestId });
  if (res.status === 204) return undefined as T;
  return (await res.json()) as T;
}

function qs(params: Record<string, string | number | boolean | undefined>): string {
  const p = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== "") p.set(k, String(v));
  const s = p.toString();
  return s ? `?${s}` : "";
}

export const api = {
  listLifelogs: (args: { date: string; timezone: string; search?: string }) =>
    request<LifelogList>(
      `/lifelogs${qs({
        date: args.date,
        timezone: args.timezone,
        search: args.search,
        limit: 100,
        includeMarkdown: false,
        includeContents: true,
      })}`,
    ),
  searchLifelogs: (args: { start: string; end: string; timezone: string; search: string }) =>
    request<LifelogList>(
      `/lifelogs${qs({
        start: args.start,
        end: args.end,
        timezone: args.timezone,
        search: args.search,
        limit: 100,
        includeMarkdown: false,
        includeContents: true,
      })}`,
    ),
  getLifelog: (id: string, timezone: string) =>
    request<LifelogOne>(`/lifelogs/${id}${qs({ timezone })}`),
  audioUrl: (id: string) => request<{ url: string }>(`/lifelogs/${id}/audio`),
  deleteLifelog: (id: string) => request<void>(`/lifelogs/${id}`, { method: "DELETE" }),
  createExport: (args: { start: string; end: string; format: ExportFormat; timezone: string }) =>
    request<ExportJob>(`/export${qs(args)}`, { method: "POST" }),
  getExport: (id: string) => request<ExportJob>(`/export/${id}`),
  listKeys: () => request<ApiKey[]>("/api-keys"),
  createKey: (name: string) =>
    request<ApiKeyCreated>("/api-keys", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ name }),
    }),
  revokeKey: (id: string) => request<void>(`/api-keys/${id}`, { method: "DELETE" }),
};
