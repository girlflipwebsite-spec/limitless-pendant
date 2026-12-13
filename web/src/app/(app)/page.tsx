"use client";

import { useState } from "react";
import { ConversationDetail } from "@/components/ConversationDetail";
import { Button, Card, EmptyState, ErrorNote, Spinner, StatusBadge, inputClass } from "@/components/ui";
import { useLifelogs } from "@/hooks/useLifelogs";
import { addDays, clockTime, formatDayLong, formatDuration, isDateString, toDateString } from "@/lib/dates";
import { transcriptLines } from "@/lib/transcript";

export default function DayPage() {
  const [date, setDate] = useState(() => toDateString(new Date()));
  const [search, setSearch] = useState("");
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const { data, isLoading, error, refetch } = useLifelogs(date, search);

  const logs = data?.data.lifelogs ?? [];
  const selected = logs.find((l) => l.id === selectedId) ?? null;

  return (
    <div>
      <h1 className="mb-4 text-2xl font-semibold">{formatDayLong(date)}</h1>

      <div className="mb-4 flex flex-wrap items-center gap-2">
        <Button variant="secondary" onClick={() => setDate(addDays(date, -1))} aria-label="Previous day">
          ←
        </Button>
        <label className="sr-only" htmlFor="day">
          Pick a day
        </label>
        <input
          id="day"
          type="date"
          value={date}
          onChange={(e) => isDateString(e.target.value) && setDate(e.target.value)}
          className={`${inputClass} w-auto`}
        />
        <Button variant="secondary" onClick={() => setDate(addDays(date, 1))} aria-label="Next day">
          →
        </Button>
        <Button variant="secondary" onClick={() => setDate(toDateString(new Date()))}>
          Today
        </Button>
        <label className="sr-only" htmlFor="search">
          Search transcripts
        </label>
        <input
          id="search"
          type="search"
          placeholder="Search this day"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className={`${inputClass} min-w-48 flex-1`}
        />
      </div>

      <div className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_minmax(0,1.3fr)]">
        <section aria-label="Conversations">
          {isLoading ? <Spinner label="Loading conversations" /> : null}
          {error ? (
            <div className="space-y-2">
              <ErrorNote message={error.message} />
              <Button variant="secondary" onClick={() => refetch()}>
                Try again
              </Button>
            </div>
          ) : null}
          {!isLoading && !error && logs.length === 0 ? (
            <EmptyState
              title="No recordings this day"
              hint={search ? "Nothing matches that search." : "Sync your Pendant to see recordings here."}
            />
          ) : null}
          <ul className="space-y-2">
            {logs.map((log) => {
              const preview = transcriptLines(log)
                .slice(0, 2)
                .map((l) => l.content)
                .join(" ");
              return (
                <li key={log.id}>
                  <button
                    onClick={() => setSelectedId(log.id)}
                    aria-current={log.id === selectedId ? "true" : undefined}
                    className={`block min-h-11 w-full rounded-card border p-4 text-left ${
                      log.id === selectedId ? "border-accent bg-accent-light" : "border-border bg-card hover:bg-background"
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
        </section>

        <section aria-label="Conversation detail">
          {selected ? (
            <ConversationDetail key={selected.id} log={selected} />
          ) : (
            <Card>
              <p className="text-sm text-muted">Select a conversation to read its transcript and play the audio.</p>
            </Card>
          )}
        </section>
      </div>
    </div>
  );
}
