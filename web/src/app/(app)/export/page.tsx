"use client";

import { useMutation, useQuery } from "@tanstack/react-query";
import { useSearchParams } from "next/navigation";
import { Suspense, useState } from "react";
import { IconDownload } from "@/components/icons";
import { Button, EmptyState, ErrorPanel, PageHeader, Skeleton, StatusBadge, inputClass } from "@/components/ui";
import { api } from "@/lib/api";
import { addDays, browserTimezone, isDateString, toDateString } from "@/lib/dates";
import { exportFormatsFor, rangeLabel, type ExportKind } from "@/lib/friendly";
import type { ExportFormat, ExportJob } from "@/lib/types";

type PresetKey = "today" | "yesterday" | "week" | "month" | "custom";
type TextFormat = "md" | "txt" | "json";

const PRESETS: { key: Exclude<PresetKey, "custom">; label: string; range: (t: string) => [string, string] }[] = [
  { key: "today", label: "Today", range: (t) => [t, t] },
  { key: "yesterday", label: "Yesterday", range: (t) => [addDays(t, -1), addDays(t, -1)] },
  { key: "week", label: "Last 7 days", range: (t) => [addDays(t, -6), t] },
  { key: "month", label: "This month", range: (t) => [t.slice(0, 8) + "01", t] },
];

const KINDS: { value: ExportKind; label: string; hint: string }[] = [
  { value: "text", label: "Text", hint: "Everything that was said, written out. Best for reading or pasting into ChatGPT." },
  { value: "audio", label: "Audio", hint: "One audio file with all the recordings joined together, so you can listen." },
  { value: "both", label: "Text and audio", hint: "Get both files." },
];

const TEXT_FORMATS: { value: TextFormat; label: string; hint: string }[] = [
  { value: "md", label: "Standard text", hint: "Best for ChatGPT. This is the usual choice." },
  { value: "txt", label: "Plain text", hint: "Opens in any app." },
  { value: "json", label: "Data file", hint: "Only for programmers." },
];

const FILE_NAMES: Record<ExportFormat, string> = { md: "Text", txt: "Plain text", json: "Data file", wav: "Audio" };

function presetFor(start: string, end: string, today: string): PresetKey {
  return PRESETS.find((p) => {
    const [a, b] = p.range(today);
    return a === start && b === end;
  })?.key ?? "custom";
}

function Step({ n, title, children }: { n: number; title: string; children: React.ReactNode }) {
  return (
    <section aria-labelledby={`step-${n}`} className="mb-6">
      <h2 id={`step-${n}`} className="mb-3 flex items-center gap-3 text-lg font-semibold">
        <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-accent text-sm font-semibold text-white" aria-hidden>{n}</span>
        {title}
      </h2>
      {children}
    </section>
  );
}

function JobRow({ id, label }: { id: string; label: string }) {
  const { data, error } = useQuery({
    queryKey: ["export", id],
    queryFn: () => api.getExport(id),
    refetchInterval: (q) => {
      const s = q.state.data?.status;
      return s === "ready" || s === "failed" ? false : 2000;
    },
  });
  const job: ExportJob | undefined = data;
  return (
    <li className="flex flex-wrap items-center justify-between gap-3 rounded-card border border-border bg-card px-4 py-3 shadow-card">
      <span className="font-medium">{label}</span>
      <span className="flex flex-wrap items-center gap-3">
        {error ? <span className="text-sm text-danger">We could not check on this one. Try again in a moment.</span> : null}
        {job ? <StatusBadge status={job.status} kind="export" /> : !error ? <span className="text-sm text-muted">Checking…</span> : null}
        {job?.status === "ready" && job.downloadUrl ? (
          <a
            href={job.downloadUrl}
            download
            className="inline-flex min-h-11 items-center gap-2 rounded-btn bg-accent px-4 text-sm font-medium text-white hover:brightness-110"
          >
            <IconDownload width={16} height={16} /> Download
          </a>
        ) : null}
        {job?.status === "failed" ? <span className="text-sm text-muted">Please try making it again.</span> : null}
      </span>
    </li>
  );
}

function ExportView() {
  const params = useSearchParams();
  const today = toDateString(new Date());
  const qFrom = params.get("from");
  const qTo = params.get("to");
  const fromUrl = qFrom && qTo && isDateString(qFrom) && isDateString(qTo) && qFrom <= qTo ? ([qFrom, qTo] as const) : null;

  const [start, setStart] = useState(fromUrl ? fromUrl[0] : addDays(today, -6));
  const [end, setEnd] = useState(fromUrl ? fromUrl[1] : today);
  const [preset, setPreset] = useState<PresetKey>(fromUrl ? presetFor(fromUrl[0], fromUrl[1], today) : "week");
  const [kind, setKind] = useState<ExportKind>("text");
  const [textFormat, setTextFormat] = useState<TextFormat>("md");
  const [jobs, setJobs] = useState<{ id: string; label: string }[]>([]);

  const create = useMutation({
    mutationFn: async () => {
      const formats = exportFormatsFor(kind, textFormat);
      return Promise.all(
        formats.map(async (format) => ({
          format,
          job: await api.createExport({ start, end, format, timezone: browserTimezone() }),
        })),
      );
    },
    onSuccess: (made) => {
      const name = rangeLabel(start, end, today);
      setJobs((prev) => [...made.map((m) => ({ id: m.job.id, label: `${name} · ${FILE_NAMES[m.format]}` })), ...prev]);
    },
  });

  const invalid = !start || !end || start > end;

  return (
    <div>
      <PageHeader title="Export" subtitle="Download your recordings as one file. Three quick steps." />

      <form
        onSubmit={(e) => {
          e.preventDefault();
          if (!invalid) create.mutate();
        }}
      >
        <Step n={1} title="Which days?">
          <div className="flex flex-wrap gap-2" role="radiogroup" aria-label="Which days">
            {PRESETS.map((p) => (
              <button
                key={p.key}
                type="button"
                role="radio"
                aria-checked={preset === p.key}
                onClick={() => { const [a, b] = p.range(today); setStart(a); setEnd(b); setPreset(p.key); }}
                className={`min-h-11 rounded-btn border px-4 text-sm font-medium transition ${
                  preset === p.key ? "border-accent bg-accent text-white" : "border-border bg-card hover:bg-accent-light"
                }`}
              >
                {p.label}
              </button>
            ))}
            <button
              type="button"
              role="radio"
              aria-checked={preset === "custom"}
              onClick={() => setPreset("custom")}
              className={`min-h-11 rounded-btn border px-4 text-sm font-medium transition ${
                preset === "custom" ? "border-accent bg-accent text-white" : "border-border bg-card hover:bg-accent-light"
              }`}
            >
              Pick my own days
            </button>
          </div>
          {preset === "custom" ? (
            <div className="mt-3 grid max-w-md gap-3 sm:grid-cols-2">
              <div>
                <label htmlFor="from" className="mb-1 block text-sm font-medium">First day</label>
                <input id="from" type="date" value={start} onChange={(e) => setStart(e.target.value)} className={inputClass} />
              </div>
              <div>
                <label htmlFor="to" className="mb-1 block text-sm font-medium">Last day</label>
                <input id="to" type="date" value={end} onChange={(e) => setEnd(e.target.value)} className={inputClass} />
              </div>
            </div>
          ) : null}
          {invalid ? (
            <p role="alert" className="mt-2 text-sm text-danger">The first day cannot come after the last day.</p>
          ) : (
            <p className="mt-2 text-sm text-muted">You picked: <b className="text-ink">{rangeLabel(start, end, today)}</b></p>
          )}
        </Step>

        <Step n={2} title="What do you want?">
          <div className="grid gap-2 sm:grid-cols-3" role="radiogroup" aria-label="What you want">
            {KINDS.map((k) => (
              <label
                key={k.value}
                className={`flex min-h-20 cursor-pointer flex-col justify-center rounded-card border p-4 transition ${
                  kind === k.value ? "border-accent bg-accent-light ring-1 ring-accent" : "border-border bg-card hover:border-accent/50"
                }`}
              >
                <input type="radio" name="kind" value={k.value} checked={kind === k.value} onChange={() => setKind(k.value)} className="sr-only" />
                <span className="font-medium">{k.label}</span>
                <span className="mt-0.5 text-sm text-muted">{k.hint}</span>
              </label>
            ))}
          </div>
          {kind !== "audio" ? (
            <details className="mt-3 text-sm">
              <summary className="min-h-11 cursor-pointer py-2 font-medium text-accent">Other kinds of text file</summary>
              <div className="mt-1 grid gap-2 sm:grid-cols-3">
                {TEXT_FORMATS.map((f) => (
                  <label
                    key={f.value}
                    className={`flex min-h-14 cursor-pointer flex-col justify-center rounded-btn border p-3 ${
                      textFormat === f.value ? "border-accent bg-accent-light ring-1 ring-accent" : "border-border bg-card hover:border-accent/50"
                    }`}
                  >
                    <input type="radio" name="textformat" value={f.value} checked={textFormat === f.value} onChange={() => setTextFormat(f.value)} className="sr-only" />
                    <span className="font-medium">{f.label}</span>
                    <span className="text-xs text-muted">{f.hint}</span>
                  </label>
                ))}
              </div>
            </details>
          ) : null}
        </Step>

        <Step n={3} title="Get your file">
          <Button type="submit" disabled={invalid || create.isPending} loading={create.isPending} className="min-h-14 w-full text-base sm:w-auto sm:px-10">
            {create.isPending ? "Getting it ready…" : "Make my download"}
          </Button>
          <p className="mt-2 text-sm text-muted">When it is ready, a Download button shows up below.</p>
          {create.error ? (
            <div className="mt-3">
              <ErrorPanel title="We could not start your download" error={create.error} context="Export page, make download" />
            </div>
          ) : null}
        </Step>
      </form>

      <h2 className="mb-2 text-lg font-semibold">Your downloads</h2>
      {jobs.length === 0 ? (
        <EmptyState title="Nothing here yet" hint="After you press “Make my download”, your files show up here." icon={<IconDownload />} />
      ) : (
        <ul className="space-y-2" aria-live="polite">
          {jobs.map((j) => (
            <JobRow key={j.id} id={j.id} label={j.label} />
          ))}
        </ul>
      )}
    </div>
  );
}

export default function ExportPage() {
  return (
    <Suspense fallback={<Skeleton className="h-40" />}>
      <ExportView />
    </Suspense>
  );
}
