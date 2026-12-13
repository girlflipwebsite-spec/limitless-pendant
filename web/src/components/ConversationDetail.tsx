"use client";

import { useState } from "react";
import { clockTime, clockTimeSeconds, formatDuration } from "@/lib/dates";
import { transcriptLines, transcriptMarkdown } from "@/lib/transcript";
import type { Lifelog } from "@/lib/types";
import { AudioPlayer } from "./AudioPlayer";
import { Button, Card, StatusBadge } from "./ui";

function downloadText(filename: string, text: string) {
  const url = URL.createObjectURL(new Blob([text], { type: "text/markdown" }));
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

export function ConversationDetail({ log }: { log: Lifelog }) {
  const [current, setCurrent] = useState(0);
  const [seek, setSeek] = useState<{ seconds: number; at: number } | null>(null);
  const lines = transcriptLines(log);

  const activeIndex = lines.reduce(
    (acc, line, i) => ((line.startOffsetMs ?? 0) / 1000 <= current ? i : acc),
    -1,
  );

  return (
    <Card>
      <div className="mb-3 flex flex-wrap items-start justify-between gap-2">
        <div>
          <h2 className="text-lg font-semibold">{log.title}</h2>
          <p className="text-sm text-muted">
            {clockTime(log.startTime)} to {clockTime(log.endTime)} · {formatDuration(log.durationMs)}
          </p>
        </div>
        <StatusBadge status={log.status} />
      </div>

      {log.status === "ready" ? (
        <AudioPlayer lifelogId={log.id} onTime={setCurrent} seekRequest={seek} />
      ) : (
        <p className="rounded-btn bg-warning-bg px-3 py-2 text-sm text-warning-text">
          {log.status === "failed"
            ? "This recording could not be processed."
            : "Still being transcribed. This page updates by itself."}
        </p>
      )}

      <h3 className="mb-2 mt-5 text-sm font-semibold uppercase tracking-wide text-muted">Transcript</h3>
      {lines.length === 0 ? (
        <p className="text-sm text-muted">
          {log.status === "ready" ? "No speech was found in this recording." : "No transcript yet."}
        </p>
      ) : (
        <ol className="space-y-1">
          {lines.map((line, i) => (
            <li key={i}>
              <button
                onClick={() => setSeek({ seconds: (line.startOffsetMs ?? 0) / 1000, at: Date.now() })}
                aria-current={i === activeIndex ? "true" : undefined}
                className={`flex min-h-11 w-full items-start gap-3 rounded-btn px-2 py-2 text-left text-sm hover:bg-background ${
                  i === activeIndex ? "bg-accent-light" : ""
                }`}
              >
                <span className="shrink-0 tabular-nums text-muted">
                  {line.startTime ? clockTimeSeconds(line.startTime) : ""}
                </span>
                <span>{line.content}</span>
              </button>
            </li>
          ))}
        </ol>
      )}

      {lines.length > 0 ? (
        <Button
          variant="secondary"
          className="mt-4"
          onClick={() => downloadText(`rememo-${log.startTime.slice(0, 10)}-${clockTime(log.startTime).replace(":", "")}.md`, transcriptMarkdown(log))}
        >
          Download transcript (.md)
        </Button>
      ) : null}
    </Card>
  );
}
