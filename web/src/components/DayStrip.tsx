"use client";

import { friendlyTime } from "@/lib/friendly";
import type { Lifelog } from "@/lib/types";

const HOURS = [0, 6, 12, 18, 24];

/** A 24 hour bar showing when conversations happened. Click a block to open it. */
export function DayStrip({ logs, selectedId, onSelect }: { logs: Lifelog[]; selectedId: string | null; onSelect: (id: string) => void }) {
  return (
    <div className="rounded-card border border-border bg-card p-4 shadow-card">
      <div className="mb-2 flex items-center justify-between">
        <h2 className="text-xs font-semibold uppercase tracking-wide text-muted">When things were recorded</h2>
        <span className="text-xs text-muted">{logs.length === 0 ? "A quiet day" : "Tap a block to open it"}</span>
      </div>
      <div className="relative h-12 overflow-hidden rounded-btn bg-background">
        {HOURS.slice(1, -1).map((h) => (
          <span key={h} className="absolute inset-y-0 w-px bg-border" style={{ left: `${(h / 24) * 100}%` }} />
        ))}
        {logs.map((l) => {
          const d = new Date(l.startTime);
          const startMin = d.getHours() * 60 + d.getMinutes();
          const widthPct = Math.max((l.durationMs / 60000 / 1440) * 100, 0.7);
          const active = l.id === selectedId;
          return (
            <button
              key={l.id}
              onClick={() => onSelect(l.id)}
              title={`${friendlyTime(l.startTime)}  ${l.title}`}
              aria-label={`Open the recording from ${friendlyTime(l.startTime)}`}
              className={`absolute inset-y-2 rounded-md transition hover:brightness-110 ${
                active ? "bg-accent-dark ring-2 ring-accent/40" : l.status === "failed" ? "bg-danger/70" : "bg-accent-glow/80"
              }`}
              style={{ left: `${(startMin / 1440) * 100}%`, width: `${widthPct}%`, minWidth: 6 }}
            />
          );
        })}
      </div>
      <div className="relative mt-1.5 h-4 text-[11px] text-muted">
        {HOURS.map((h) => (
          <span key={h} className="absolute -translate-x-1/2 tabular-nums first:translate-x-0 last:-translate-x-full" style={{ left: `${(h / 24) * 100}%` }}>
            {h === 0 || h === 24 ? "12 AM" : h === 12 ? "12 PM" : h < 12 ? `${h} AM` : `${h - 12} PM`}
          </span>
        ))}
      </div>
    </div>
  );
}
