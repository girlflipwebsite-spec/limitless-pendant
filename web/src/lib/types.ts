export type RecordingStatus = "queued" | "processing" | "ready" | "failed";

export interface ContentItem {
  type: "heading1" | "blockquote";
  content: string;
  startTime?: string;
  endTime?: string;
  startOffsetMs?: number;
  endOffsetMs?: number;
}

export interface Lifelog {
  id: string;
  title: string;
  status: RecordingStatus;
  isStarred: boolean;
  startTime: string;
  endTime: string;
  durationMs: number;
  updatedAt: string | null;
  error?: string;
  markdown?: string;
  contents?: ContentItem[];
}

export interface LifelogList {
  data: { lifelogs: Lifelog[] };
  meta: { lifelogs: { nextCursor: string | null; count: number } };
}

export interface LifelogOne {
  data: { lifelog: Lifelog };
}

export interface ExportJob {
  id: string;
  status: "queued" | "processing" | "ready" | "failed";
  format: string;
  error: string | null;
  downloadUrl: string | null;
}

export type ExportFormat = "md" | "txt" | "json" | "wav";

export interface ApiKey {
  id: string;
  name: string;
  prefix: string;
  created_at: string;
  revoked_at: string | null;
}

export interface ApiKeyCreated extends ApiKey {
  key: string;
}
