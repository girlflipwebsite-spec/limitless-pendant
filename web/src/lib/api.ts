import type {
  ApiKey,
  ApiKeyCreated,
  ExportFormat,
  ExportJob,
  LifelogList,
  LifelogOne,
} from "./types";

export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
  ) {
    super(message);
  }
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const res = await fetch(`/api/v1${path}`, init);
  if (res.status === 401 && typeof window !== "undefined") {
    // A full page load on purpose: it also clears every cached query.
    // eslint-disable-next-line @next/next/no-location-assign-relative-destination
    window.location.assign("/login");
    throw new ApiError("Please sign in again.", 401);
  }
  if (!res.ok) {
    let message = `Request failed (${res.status})`;
    try {
      const body = (await res.json()) as { message?: string };
      if (body.message) message = body.message;
    } catch {
      /* keep the generic message */
    }
    throw new ApiError(message, res.status);
  }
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
