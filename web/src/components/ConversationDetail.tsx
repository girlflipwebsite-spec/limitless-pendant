"use client";

import { useState } from "react";
import { clockTime } from "@/lib/dates";
import { friendlyDuration, friendlyOffset, friendlyStatus, friendlyTime } from "@/lib/friendly";
import { transcriptLines, transcriptMarkdown } from "@/lib/transcript";
import type { Lifelog } from "@/lib/types";
import { AudioPlayer } from "./AudioPlayer";
import { IconChevronLeft, IconDownload } from "./icons";
import { Button, Card, CopyButton, ErrorPanel, StatusBadge } from "./ui";

function downloadText(filename: string, text: string) {
  const url = URL.createObjectURL(new Blob([text], { type: "text/markdown" }));
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

export function ConversationDetail({ log, onBack }: { log: Lifelog; onBack?: () => void }) {
  const [current, setCurrent] = useState(0);
  const [seek, setSeek] = useState<{ seconds: number; at: number } | null>(null);
  const lines = transcriptLines(log);

  const activeIndex = lines.reduce(
    (acc, line, i) => ((line.startOffsetMs ?? 0) / 1000 <= current ? i : acc),
    -1,
  );

  return (
    <Card className="lg:max-h-[calc(100vh-3rem)] lg:overflow-auto">
      {onBack ? (
        <button onClick={onBack} className="-ml-2 mb-3 inline-flex min-h-11 items-center gap-1 rounded-btn px-2 text-sm font-medium text-accent lg:hidden">
          <IconChevronLeft width={18} height={18} /> Back to the list
        </button>
      ) : null}
      <div className="mb-5 flex flex-wrap items-start justify-between gap-3">
        <div className="min-w-0">
          <p className="text-3xl font-semibold tabular-nums tracking-tight">{friendlyTime(log.startTime)}</p>
          <p className="mt-0.5 text-sm text-muted">
            {friendlyDuration(log.durationMs)} long, until {friendlyTime(log.endTime)}
          </p>
        </div>
        <StatusBadge status={log.status} />
      </div>
      <h2 className="mb-4 text-lg font-semibold leading-snug tracking-tight">{log.title}</h2>

      {log.status === "ready" ? (
        <AudioPlayer lifelogId={log.id} onTime={setCurrent} seekRequest={seek} />
      ) : log.status === "failed" ? (
        <ErrorPanel
          title="We could not read this recording"
          error={new Error(friendlyStatus("failed").hint)}
          context={`Recording ${log.id} (${log.startTime}). Server said: ${log.error || "no details"}`}
        />
      ) : (
        <p className="rounded-btn bg-warning-bg px-3 py-2 text-sm text-warning-text">
          {friendlyStatus(log.status).hint}
        </p>
      )}

      <div className="mb-2 mt-6 flex items-center justify-between">
        <h3 className="text-xs font-semibold uppercase tracking-wide text-muted">What was said</h3>
        {lines.length > 0 ? (
          <div className="flex gap-1">
            <CopyButton variant="ghost" className="min-h-9 px-3" label="Copy text" getText={() => transcriptMarkdown(log)} />
            <Button
              variant="ghost"
              className="min-h-9 px-3"
              onClick={() => downloadText(`rememo-${log.startTime.slice(0, 10)}-${clockTime(log.startTime).replace(":", "")}.md`, transcriptMarkdown(log))}
            >
              <IconDownload width={16} height={16} /> Save text
            </Button>
          </div>
        ) : null}
      </div>
      {lines.length === 0 ? (
        <p className="rounded-btn bg-background px-3 py-4 text-sm text-muted">
          {log.status === "ready" ? "No words were picked up in this recording. It may have been quiet or only background noise." : "The words will appear here when they are ready."}
        </p>
      ) : (
        <ol className="space-y-0.5">
          {lines.map((line, i) => (
            <li key={i}>
              <button
                onClick={() => setSeek({ seconds: (line.startOffsetMs ?? 0) / 1000, at: Date.now() })}
                title="Tap to listen from here"
                aria-current={i === activeIndex ? "true" : undefined}
                className={`flex min-h-11 w-full items-start gap-3 rounded-btn px-2.5 py-2 text-left text-sm transition hover:bg-background ${
                  i === activeIndex ? "bg-accent-light" : ""
                }`}
              >
                <span className="mt-px shrink-0 text-xs tabular-nums text-muted" title="Where this is in the recording. Tap to listen from here.">
                  {friendlyOffset(line.startOffsetMs ?? 0)}
                </span>
                <span className="leading-relaxed">{line.content}</span>
              </button>
            </li>
          ))}
        </ol>
      )}
    </Card>
  );
}
