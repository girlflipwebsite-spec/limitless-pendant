"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useState } from "react";
import { useServerCheck } from "@/hooks/useServerCheck";
import { buildReport } from "@/lib/diag";
import { IconBug, IconDay, IconExport, IconKey, IconLogout, IconPulse, IconSearch, IconWave, IconX } from "./icons";
import { Button, CopyButton } from "./ui";

const links = [
  { href: "/", label: "Today", Icon: IconDay },
  { href: "/search", label: "Find", Icon: IconSearch },
  { href: "/export", label: "Export", Icon: IconExport },
  { href: "/api-keys", label: "Devices", Icon: IconKey },
  { href: "/diagnostics", label: "Help", Icon: IconPulse },
];

function isActive(pathname: string, href: string) {
  return href === "/" ? pathname === "/" : pathname.startsWith(href);
}

function ServerPill() {
  const { data, isLoading } = useServerCheck();
  const ok = data?.reachable;
  const color = isLoading ? "bg-muted" : ok ? "bg-emerald-500" : "bg-danger";
  const text = isLoading ? "Checking…" : ok ? "Rememo is running" : "Rememo is not answering";
  return (
    <Link
      href="/diagnostics"
      title={ok ? "Everything is connected. Tap for help." : "Tap for help"}
      className="flex min-h-9 items-center gap-2 rounded-btn px-3 text-xs text-muted hover:bg-accent-light"
    >
      <span className={`h-2 w-2 rounded-full ${color}`} />
      {text}
    </Link>
  );
}

function ReportSheet({ onClose }: { onClose: () => void }) {
  const { data } = useServerCheck();
  const report = buildReport(data ?? null);
  return (
    <div className="fixed inset-0 z-50 flex items-end justify-center bg-ink/40 p-0 md:items-center md:p-6" role="dialog" aria-modal="true" aria-label="Something not working?">
      <div className="max-h-[90vh] w-full max-w-2xl overflow-auto rounded-t-card bg-card p-5 shadow-xl md:rounded-card">
        <div className="mb-2 flex items-start justify-between gap-3">
          <div>
            <h2 className="text-lg font-semibold">Something not working?</h2>
            <p className="text-sm text-muted">
              Press <b>Copy report</b>, then paste it into a message to your developer. It has no passwords and no words from your recordings.
            </p>
          </div>
          <button onClick={onClose} aria-label="Close" className="flex min-h-11 min-w-11 items-center justify-center rounded-btn text-muted hover:bg-accent-light">
            <IconX />
          </button>
        </div>
        <pre className="max-h-72 overflow-auto whitespace-pre-wrap rounded-btn bg-background p-3 text-xs leading-relaxed text-ink">{report}</pre>
        <div className="mt-4 flex flex-wrap gap-2">
          <CopyButton variant="primary" label="Copy report" getText={() => buildReport(data ?? null)} />
          <Link href="/diagnostics" onClick={onClose} className="inline-flex min-h-11 items-center rounded-btn px-4 text-sm font-medium text-accent hover:bg-accent-light">
            Open the Help page
          </Link>
          <Button variant="ghost" onClick={onClose}>Close</Button>
        </div>
      </div>
    </div>
  );
}

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();
  const [reporting, setReporting] = useState(false);

  async function signOut() {
    await fetch("/api/auth/logout", { method: "POST" });
    router.replace("/login");
    router.refresh();
  }

  return (
    <div className="min-h-screen md:grid md:grid-cols-[232px_1fr]">
      {/* Desktop sidebar */}
      <aside className="hidden border-r border-border bg-card/80 backdrop-blur md:sticky md:top-0 md:flex md:h-screen md:flex-col">
        <div className="flex items-center gap-2.5 px-5 py-6">
          <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-accent-glow to-accent-dark text-white shadow-md shadow-accent/30"><IconWave /></span>
          <span className="text-lg font-semibold tracking-tight">Rememo</span>
        </div>
        <nav aria-label="Main" className="flex flex-col gap-1 px-3">
          {links.map(({ href, label, Icon }) => {
            const active = isActive(pathname, href);
            return (
              <Link
                key={href}
                href={href}
                aria-current={active ? "page" : undefined}
                className={`relative flex min-h-11 items-center gap-3 rounded-btn px-3 text-sm font-medium transition ${
                  active ? "bg-accent-light text-accent" : "text-muted hover:bg-background hover:text-ink"
                }`}
              >
                {active ? <span className="absolute -left-3 top-2.5 h-6 w-1 rounded-r-full bg-accent" /> : null}
                <Icon /> {label}
              </Link>
            );
          })}
        </nav>
        <div className="mt-auto space-y-1 border-t border-border p-3">
          <ServerPill />
          <a
            href="http://127.0.0.1:5151"
            title="Opens the page that connects to your Pendant and syncs it"
            target="_blank"
            rel="noreferrer"
            className="flex min-h-11 w-full items-center gap-3 rounded-btn px-3 text-sm text-muted hover:bg-accent-light hover:text-ink"
          >
            <IconWave /> Sync my Pendant
          </a>
          <button
            onClick={() => setReporting(true)}
            className="flex min-h-11 w-full items-center gap-3 rounded-btn px-3 text-sm text-muted hover:bg-accent-light hover:text-ink"
          >
            <IconBug /> Something not working?
          </button>
          <button
            onClick={signOut}
            className="flex min-h-11 w-full items-center gap-3 rounded-btn px-3 text-sm text-muted hover:bg-background hover:text-ink"
          >
            <IconLogout /> Sign out
          </button>
        </div>
      </aside>

      {/* Mobile top bar */}
      <header className="sticky top-0 z-30 flex items-center justify-between border-b border-border bg-card/95 px-4 py-2.5 backdrop-blur md:hidden">
        <span className="flex items-center gap-2 font-semibold">
          <span className="flex h-8 w-8 items-center justify-center rounded-btn bg-accent text-white"><IconWave width={18} height={18} /></span>
          Rememo
        </span>
        <div className="flex items-center">
          <button onClick={() => setReporting(true)} aria-label="Something not working? Get help" title="Something not working?" className="flex min-h-11 min-w-11 items-center justify-center rounded-btn text-muted"><IconBug /></button>
          <button onClick={signOut} aria-label="Sign out" className="flex min-h-11 min-w-11 items-center justify-center rounded-btn text-muted"><IconLogout /></button>
        </div>
      </header>

      <main className="mx-auto w-full max-w-6xl px-4 pb-28 pt-6 md:px-8 md:pb-10">{children}</main>

      {/* Mobile bottom tabs */}
      <nav aria-label="Main" className="fixed inset-x-0 bottom-0 z-30 grid grid-cols-5 border-t border-border bg-card/95 backdrop-blur md:hidden">
        {links.map(({ href, label, Icon }) => {
          const active = isActive(pathname, href);
          return (
            <Link
              key={href}
              href={href}
              aria-current={active ? "page" : undefined}
              className={`flex min-h-14 flex-col items-center justify-center gap-0.5 text-[11px] font-medium ${active ? "text-accent" : "text-muted"}`}
            >
              <Icon /> {label}
            </Link>
          );
        })}
      </nav>

      {reporting ? <ReportSheet onClose={() => setReporting(false)} /> : null}
    </div>
  );
}
