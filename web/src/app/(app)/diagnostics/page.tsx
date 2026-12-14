"use client";

import { useEffect, useState, useSyncExternalStore } from "react";
import { IconAlert, IconBug, IconCheck } from "@/components/icons";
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
      {ok ? <IconCheck className="mt-0.5 shrink-0 text-accent" /> : <IconAlert className="mt-0.5 shrink-0 text-danger" />}
      <div>
        <p className="font-medium">{label}</p>
        <p className="text-sm text-muted">{detail}</p>
      </div>
    </li>
  );
}

// The route stays /diagnostics so old links keep working; people see "Help".
export default function HelpPage() {
  const { data: check, refetch, isFetching } = useServerCheck();
  const events = useEvents();
  const online = useSyncExternalStore(
    (cb) => { window.addEventListener("online", cb); window.addEventListener("offline", cb); return () => { window.removeEventListener("online", cb); window.removeEventListener("offline", cb); }; },
    () => navigator.onLine,
    () => true,
  );
  const failures = events.filter((e) => e.kind === "error" || (e.status ?? 200) >= 400 || e.status === 0);
  const reachable = !!check?.reachable;
  const signedIn = !!check?.hasSession;
  const allGood = online && reachable && signedIn && failures.length === 0;
  const checking = !check;

  return (
    <div>
      <PageHeader
        title="Help"
        subtitle="Is something not working? Start here."
        actions={<Button variant="secondary" loading={isFetching} onClick={() => refetch()}>Check again</Button>}
      />

      <Card className={`mb-4 ${checking ? "" : allGood ? "bg-accent-light" : "bg-warning-bg"}`}>
        <div className="flex items-center gap-3">
          {checking ? null : allGood ? <IconCheck width={28} height={28} className="text-accent" /> : <IconAlert width={28} height={28} className="text-danger" />}
          <div>
            <h2 className="text-lg font-semibold">Is everything working?</h2>
            <p className="text-sm">
              {checking
                ? "Checking…"
                : allGood
                  ? "Yes. Everything looks good. Your recordings will keep showing up by themselves."
                  : "Something needs attention. See below for what to do."}
            </p>
          </div>
        </div>
        <ul className="mt-3 divide-y divide-border">
          <Row
            ok={online}
            label="This computer is online"
            detail={online ? "Connected to the internet or your Wi-Fi." : "No connection. Check your Wi-Fi, then press Check again."}
          />
          <Row
            ok={reachable}
            label="Rememo is running"
            detail={
              checking
                ? "Checking…"
                : reachable
                  ? "Rememo is answering."
                  : "Rememo is not answering. Open Docker Desktop and wait a minute, or double-click “Rememo App” on your Mac. Then press Check again."
            }
          />
          <Row
            ok={signedIn}
            label="You are signed in"
            detail={signedIn ? "Yes. You will stay signed in on this computer." : "You are signed out. Please sign in again."}
          />
          <Row
            ok={failures.length === 0}
            label="No recent problems"
            detail={failures.length === 0 ? "Nothing has gone wrong while you have been here." : "Something went wrong a moment ago. Open “For the developer” below and copy the report to send."}
          />
        </ul>
      </Card>

      <Card className="mb-4">
        <h2 className="text-base font-semibold">Still stuck?</h2>
        <p className="mt-1 text-sm text-muted">
          Press the button, then paste what it copied into a message to your developer. It has no passwords and no words from your recordings.
        </p>
        <div className="mt-3">
          <CopyButton variant="primary" label="Copy a report to send" getText={() => buildReport(check ?? null)} />
        </div>
      </Card>

      <details className="rounded-card border border-border bg-card p-4">
        <summary className="min-h-11 cursor-pointer py-2 text-sm font-medium text-muted">For the developer</summary>
        <div className="mb-2 mt-2 flex items-center justify-between">
          <h2 className="flex items-center gap-2 text-sm font-semibold uppercase tracking-wide text-muted"><IconBug width={16} height={16} /> Recent activity</h2>
          <Button variant="ghost" className="min-h-9" onClick={clearEvents}>Clear</Button>
        </div>
        {check ? (
          <p className="mb-2 break-all text-xs text-muted">
            Server: {check.serverUrl} · {check.reachable ? `answers in ${check.latencyMs} ms` : (check.error ?? "not reachable")}
          </p>
        ) : null}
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
        <p className="mt-3 text-xs text-muted">Version {process.env.NEXT_PUBLIC_APP_VERSION} · built {process.env.NEXT_PUBLIC_BUILD_TIME}</p>
      </details>
    </div>
  );
}
