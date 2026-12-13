"use client";

import { useEffect, useState, useSyncExternalStore } from "react";
import { IconBug, IconCheck, IconAlert } from "@/components/icons";
import { Button, Card, CopyButton, PageHeader } from "@/components/ui";
import { useServerCheck } from "@/hooks/useServerCheck";
import { buildReport, clearEvents, getEvents, subscribe } from "@/lib/diag";

function useEvents() {
  const [snap, setSnap] = useState(getEvents());
  useEffect(() => subscribe(() => setSnap(getEvents())), []);
  return snap;
}

function Row({ ok, label, detail }: { ok: boolean; label: string; detail: string }) {
  return (
    <li className="flex items-start gap-3 py-2.5">
      {ok ? <IconCheck className="mt-0.5 text-accent" /> : <IconAlert className="mt-0.5 text-danger" />}
      <div>
        <p className="font-medium">{label}</p>
        <p className="text-sm text-muted">{detail}</p>
      </div>
    </li>
  );
}

export default function DiagnosticsPage() {
  const { data: check, refetch, isFetching } = useServerCheck();
  const events = useEvents();
  const online = useSyncExternalStore(
    (cb) => { window.addEventListener("online", cb); window.addEventListener("offline", cb); return () => { window.removeEventListener("online", cb); window.removeEventListener("offline", cb); }; },
    () => navigator.onLine,
    () => true,
  );
  const failures = events.filter((e) => e.kind === "error" || (e.status ?? 200) >= 400 || e.status === 0);

  return (
    <div>
      <PageHeader
        title="Help & diagnostics"
        subtitle="If something looks wrong, press “Copy full report” and paste it in your message."
        actions={
          <div className="flex gap-2">
            <Button variant="secondary" loading={isFetching} onClick={() => refetch()}>Run checks again</Button>
            <CopyButton variant="primary" label="Copy full report" getText={() => buildReport(check ?? null)} />
          </div>
        }
      />
      <Card className="mb-4">
        <h2 className="mb-1 text-sm font-semibold uppercase tracking-wide text-muted">Checks</h2>
        <ul className="divide-y divide-border">
          <Row ok={online} label="This device is online" detail={online ? "Connected to a network." : "No network. Check Wi-Fi."} />
          <Row
            ok={!!check?.reachable}
            label="Web app can reach the Rememo server"
            detail={check ? (check.reachable ? `OK (${check.latencyMs} ms) at ${check.serverUrl}` : (check.error ?? "Not reachable. Make sure the Rememo App window is open and Docker is running.")) : "Checking…"}
          />
          <Row ok={!!check?.hasSession} label="You are signed in" detail={check?.hasSession ? "Session active." : "Not signed in. Sign in again."} />
          <Row ok={failures.length === 0} label="No recent errors" detail={failures.length === 0 ? "Nothing failed in this session." : `${failures.length} failed request(s) or error(s) below.`} />
        </ul>
      </Card>
      <Card>
        <div className="mb-2 flex items-center justify-between">
          <h2 className="flex items-center gap-2 text-sm font-semibold uppercase tracking-wide text-muted"><IconBug width={16} height={16} /> Recent activity</h2>
          <Button variant="ghost" className="min-h-9" onClick={clearEvents}>Clear</Button>
        </div>
        {events.length === 0 ? <p className="text-sm text-muted">Nothing yet.</p> : (
          <ul className="max-h-96 space-y-1 overflow-auto font-mono text-xs">
            {[...events].reverse().map((e, i) => {
              const bad = e.kind === "error" || (e.status ?? 200) >= 400 || e.status === 0;
              return (
                <li key={i} className={bad ? "text-danger" : "text-muted"}>
                  {new Date(e.t).toLocaleTimeString()} {e.kind === "api" ? `${e.method} ${e.path} → ${e.status === 0 ? "NO RESPONSE" : e.status} ${e.ms}ms` : `ERROR ${e.message}`}
                </li>
              );
            })}
          </ul>
        )}
      </Card>
      <p className="mt-4 text-xs text-muted">Version {process.env.NEXT_PUBLIC_APP_VERSION} · built {process.env.NEXT_PUBLIC_BUILD_TIME}</p>
    </div>
  );
}
