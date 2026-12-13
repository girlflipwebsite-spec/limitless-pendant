"use client";

import { useSearchParams } from "next/navigation";
import { Suspense, useState } from "react";
import { ConversationDetail } from "@/components/ConversationDetail";
import { IconClock, IconMic } from "@/components/icons";
import { Button, Card, EmptyState, ErrorPanel, PageHeader, Skeleton, StatCard, StatusBadge, inputClass } from "@/components/ui";
import { useLifelogs } from "@/hooks/useLifelogs";
import {
  addDays, clockTime, dayOfMonth, formatDayLong, formatDuration, hourHeading, isDateString, toDateString, weekdayShort,
} from "@/lib/dates";
import { transcriptLines } from "@/lib/transcript";

function DayView() {
  const params = useSearchParams();
  const initial = params.get("date");
  const [date, setDate] = useState(() => (initial && isDateString(initial) ? initial : toDateString(new Date())));
  const [selectedId, setSelectedId] = useState<string | null>(params.get("open"));
  const { data, isLoading, error, refetch } = useLifelogs(date, "");

  const logs = data?.data.lifelogs ?? [];
  const selected = logs.find((l) => l.id === selectedId) ?? null;
  const today = toDateString(new Date());
  const totalMs = logs.reduce((a, l) => a + l.durationMs, 0);
  const week = Array.from({ length: 7 }, (_, i) => addDays(date, i - 6));

  const groups: { heading: string; items: typeof logs }[] = [];
  for (const l of logs) {
    const h = hourHeading(l.startTime);
    const last = groups[groups.length - 1];
    if (last && last.heading === h) last.items.push(l);
    else groups.push({ heading: h, items: [l] });
  }

  return (
    <div>
      <PageHeader
        title={formatDayLong(date)}
        subtitle={date === today ? "Today" : undefined}
        actions={
          <div className="flex items-center gap-2">
            <Button variant="secondary" onClick={() => setDate(addDays(date, -1))} aria-label="Previous day">←</Button>
            <input
              type="date"
              aria-label="Pick a day"
              value={date}
              onChange={(e) => isDateString(e.target.value) && (setDate(e.target.value), setSelectedId(null))}
              className={`${inputClass} w-auto`}
            />
            <Button variant="secondary" onClick={() => setDate(addDays(date, 1))} aria-label="Next day">→</Button>
            <Button variant="secondary" onClick={() => setDate(today)}>Today</Button>
          </div>
        }
      />

      <div className="mb-4 flex gap-1 overflow-x-auto" role="tablist" aria-label="Last 7 days">
        {week.map((d) => (
          <button
            key={d}
            role="tab"
            aria-selected={d === date}
            onClick={() => { setDate(d); setSelectedId(null); }}
            className={`flex min-h-14 min-w-14 flex-1 flex-col items-center justify-center rounded-btn border text-sm ${
              d === date ? "border-accent bg-accent text-white" : "border-border bg-card hover:bg-accent-light"
            }`}
          >
            <span className="text-xs opacity-80">{weekdayShort(d)}</span>
            <span className="font-semibold">{dayOfMonth(d)}</span>
          </button>
        ))}
      </div>

      <div className="mb-4 grid grid-cols-2 gap-3">
        <StatCard label="Conversations" value={String(logs.length)} icon={<IconMic />} />
        <StatCard label="Total time" value={formatDuration(totalMs)} icon={<IconClock />} />
      </div>

      <div className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.3fr)]">
        <section aria-label="Conversations" className={selected ? "hidden lg:block" : ""}>
          {isLoading ? (
            <div className="space-y-2">{[0, 1, 2].map((i) => <Skeleton key={i} className="h-20" />)}</div>
          ) : null}
          {error ? <ErrorPanel title="Could not load this day" error={error} onRetry={() => refetch()} context={`Day page, ${date}`} /> : null}
          {!isLoading && !error && logs.length === 0 ? (
            <EmptyState title="No recordings this day" hint="Sync your Pendant, or pick another day above." icon={<IconMic />} />
          ) : null}
          {groups.map((g) => (
            <div key={g.heading} className="mb-4">
              <h2 className="mb-1.5 text-xs font-semibold uppercase tracking-wide text-muted">{g.heading}</h2>
              <ul className="space-y-2">
                {g.items.map((log) => {
                  const preview = transcriptLines(log).slice(0, 2).map((l) => l.content).join(" ");
                  return (
                    <li key={log.id}>
                      <button
                        onClick={() => setSelectedId(log.id)}
                        aria-current={log.id === selectedId ? "true" : undefined}
                        className={`block min-h-11 w-full rounded-card border p-4 text-left transition ${
                          log.id === selectedId ? "border-accent bg-accent-light" : "border-border bg-card hover:border-accent/50"
                        }`}
                      >
                        <div className="flex items-center justify-between gap-2">
                          <span className="text-sm font-medium tabular-nums">
                            {clockTime(log.startTime)} · {formatDuration(log.durationMs)}
                          </span>
                          <StatusBadge status={log.status} />
                        </div>
                        <p className="mt-1 line-clamp-1 font-medium">{log.title}</p>
                        {preview ? <p className="mt-0.5 line-clamp-2 text-sm text-muted">{preview}</p> : null}
                      </button>
                    </li>
                  );
                })}
              </ul>
            </div>
          ))}
        </section>

        <section aria-label="Conversation detail" className={selected ? "" : "hidden lg:block"}>
          <div className="lg:sticky lg:top-6">
            {selected ? (
              <ConversationDetail key={selected.id} log={selected} onBack={() => setSelectedId(null)} />
            ) : (
              <Card><p className="text-sm text-muted">Select a conversation to read its transcript and play the audio.</p></Card>
            )}
          </div>
        </section>
      </div>
    </div>
  );
}

export default function DayPage() {
  return (
    <Suspense fallback={<Skeleton className="h-40" />}>
      <DayView />
    </Suspense>
  );
}
