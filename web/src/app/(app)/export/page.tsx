"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Card, EmptyState, ErrorPanel, PageHeader, Spinner, StatusBadge, inputClass } from "@/components/ui";
import { api } from "@/lib/api";
import { addDays, browserTimezone, toDateString } from "@/lib/dates";
import type { ExportFormat, ExportJob } from "@/lib/types";

const FORMATS: { value: ExportFormat; label: string }[] = [
  { value: "md", label: "Markdown (.md)" },
  { value: "txt", label: "Plain text (.txt)" },
  { value: "json", label: "JSON (.json)" },
  { value: "wav", label: "Combined audio (.wav)" },
];

const PRESETS: { label: string; range: (t: string) => [string, string] }[] = [
  { label: "Today", range: (t) => [t, t] },
  { label: "Yesterday", range: (t) => [addDays(t, -1), addDays(t, -1)] },
  { label: "Last 7 days", range: (t) => [addDays(t, -6), t] },
  { label: "This month", range: (t) => [t.slice(0, 8) + "01", t] },
];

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
    <li className="flex flex-wrap items-center justify-between gap-2 rounded-btn border border-border px-3 py-2">
      <span className="text-sm">{label}</span>
      <span className="flex items-center gap-3">
        {error ? <span className="text-sm text-danger">{error.message}</span> : null}
        {job ? <StatusBadge status={job.status} /> : <Spinner label="Checking" />}
        {job?.status === "ready" && job.downloadUrl ? (
          <a
            href={job.downloadUrl}
            download
            className="inline-flex min-h-11 items-center text-sm font-medium text-accent underline"
          >
            Download
          </a>
        ) : null}
        {job?.status === "failed" ? <span className="text-sm text-danger">{job.error}</span> : null}
      </span>
    </li>
  );
}

export default function ExportPage() {
  const today = toDateString(new Date());
  const [start, setStart] = useState(addDays(today, -6));
  const [end, setEnd] = useState(today);
  const [format, setFormat] = useState<ExportFormat>("md");
  const [jobs, setJobs] = useState<{ id: string; label: string }[]>([]);
  const queryClient = useQueryClient();

  const create = useMutation({
    mutationFn: () => api.createExport({ start, end, format, timezone: browserTimezone() }),
    onSuccess: (job) => {
      setJobs((prev) => [{ id: job.id, label: `${start} to ${end} · ${format.toUpperCase()}` }, ...prev]);
      void queryClient.invalidateQueries({ queryKey: ["export", job.id] });
    },
  });

  const invalid = !start || !end || start > end;

  return (
    <div>
      <PageHeader title="Export" subtitle="Combine a range of days into one transcript file (or one audio file) to download or upload to ChatGPT." />
      <div className="mb-3 flex flex-wrap gap-2">
        {PRESETS.map((p) => (
          <Button key={p.label} variant="secondary" className="min-h-9" onClick={() => { const [a, b] = p.range(today); setStart(a); setEnd(b); }}>
            {p.label}
          </Button>
        ))}
      </div>
      <Card className="mb-6">
        <form
          onSubmit={(e) => {
            e.preventDefault();
            if (!invalid) create.mutate();
          }}
          className="grid gap-4 sm:grid-cols-2"
        >
          <div>
            <label htmlFor="from" className="mb-1 block text-sm font-medium">
              From
            </label>
            <input id="from" type="date" value={start} onChange={(e) => setStart(e.target.value)} className={inputClass} />
          </div>
          <div>
            <label htmlFor="to" className="mb-1 block text-sm font-medium">
              To
            </label>
            <input id="to" type="date" value={end} onChange={(e) => setEnd(e.target.value)} className={inputClass} />
          </div>
          <div className="sm:col-span-2">
            <label htmlFor="format" className="mb-1 block text-sm font-medium">
              Format
            </label>
            <select
              id="format"
              value={format}
              onChange={(e) => setFormat(e.target.value as ExportFormat)}
              className={inputClass}
            >
              {FORMATS.map((f) => (
                <option key={f.value} value={f.value}>
                  {f.label}
                </option>
              ))}
            </select>
          </div>
          {invalid ? (
            <p className="text-sm text-danger sm:col-span-2">Pick a start date that is not after the end date.</p>
          ) : null}
          {create.error ? (
            <div className="sm:col-span-2">
              <ErrorPanel error={create.error} context="Export page, create export" />
            </div>
          ) : null}
          <div className="sm:col-span-2">
            <Button type="submit" disabled={invalid || create.isPending}>
              {create.isPending ? "Creating…" : "Create export"}
            </Button>
          </div>
        </form>
      </Card>

      <h2 className="mb-2 text-lg font-semibold">Recent exports</h2>
      {jobs.length === 0 ? (
        <EmptyState title="No exports yet" hint="Exports you create here show up with a Download button when ready." />
      ) : (
        <ul className="space-y-2">
          {jobs.map((j) => (
            <JobRow key={j.id} id={j.id} label={j.label} />
          ))}
        </ul>
      )}
    </div>
  );
}
