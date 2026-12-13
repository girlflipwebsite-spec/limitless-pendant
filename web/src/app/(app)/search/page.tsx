"use client";

import { useQuery } from "@tanstack/react-query";
import Link from "next/link";
import { useState } from "react";
import { IconSearch } from "@/components/icons";
import { Button, Card, EmptyState, ErrorPanel, PageHeader, Skeleton, inputClass } from "@/components/ui";
import { api } from "@/lib/api";
import { addDays, browserTimezone, clockTime, formatDayShort, toDateString } from "@/lib/dates";
import { transcriptLines } from "@/lib/transcript";

export default function SearchPage() {
  const today = toDateString(new Date());
  const [q, setQ] = useState("");
  const [submitted, setSubmitted] = useState("");
  const [days, setDays] = useState(30);

  const { data, isFetching, error, refetch } = useQuery({
    queryKey: ["search", submitted, days],
    enabled: submitted.length > 0,
    queryFn: () =>
      api.searchLifelogs({ start: addDays(today, -days), end: today, timezone: browserTimezone(), search: submitted }),
  });
  const logs = data?.data.lifelogs ?? [];

  return (
    <div>
      <PageHeader title="Search" subtitle="Find a word or phrase across your recent conversations." />
      <Card className="mb-4">
        <form
          onSubmit={(e) => { e.preventDefault(); setSubmitted(q.trim()); }}
          className="flex flex-wrap items-end gap-2"
        >
          <div className="min-w-48 flex-1">
            <label htmlFor="q" className="mb-1 block text-sm font-medium">Search for</label>
            <input id="q" value={q} onChange={(e) => setQ(e.target.value)} placeholder="e.g. invoice" className={inputClass} />
          </div>
          <div>
            <label htmlFor="range" className="mb-1 block text-sm font-medium">Look back</label>
            <select id="range" value={days} onChange={(e) => setDays(Number(e.target.value))} className={inputClass}>
              <option value={7}>7 days</option>
              <option value={30}>30 days</option>
              <option value={90}>90 days</option>
              <option value={365}>1 year</option>
            </select>
          </div>
          <Button type="submit" disabled={!q.trim()}><IconSearch width={16} height={16} /> Search</Button>
        </form>
      </Card>
      {isFetching ? <Skeleton className="h-24" /> : null}
      {error ? <ErrorPanel title="Search failed" error={error} onRetry={() => refetch()} context="Search page" /> : null}
      {submitted && !isFetching && !error && logs.length === 0 ? (
        <EmptyState title="Nothing found" hint="Try a different word or a longer time range." icon={<IconSearch />} />
      ) : null}
      <ul className="space-y-2">
        {logs.map((l) => {
          const hit = transcriptLines(l).find((c) => c.content.toLowerCase().includes(submitted.toLowerCase()));
          const day = l.startTime.slice(0, 10);
          return (
            <li key={l.id}>
              <Link href={`/?date=${day}&open=${l.id}`} className="block min-h-11 rounded-card border border-border bg-card p-4 hover:border-accent/50">
                <p className="text-sm font-medium">{formatDayShort(day)} · {clockTime(l.startTime)}</p>
                <p className="mt-0.5 font-medium">{l.title}</p>
                {hit ? <p className="mt-0.5 line-clamp-2 text-sm text-muted">{hit.content}</p> : null}
              </Link>
            </li>
          );
        })}
      </ul>
    </div>
  );
}
