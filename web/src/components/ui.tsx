"use client";

import Link from "next/link";
import { createContext, useCallback, useContext, useState } from "react";
import type { ButtonHTMLAttributes, ReactNode } from "react";
import { buildReport, copyText } from "@/lib/diag";
import { ApiError } from "@/lib/errors";
import { friendlyExportStatus, friendlyStatus } from "@/lib/friendly";
import { IconAlert, IconCheck, IconCopy, IconRefresh } from "./icons";

export function Card({ children, className = "" }: { children: ReactNode; className?: string }) {
  return (
    <div className={`rounded-card border border-border bg-card p-5 shadow-card ${className}`}>
      {children}
    </div>
  );
}

export function PageHeader({ title, subtitle, actions }: { title: string; subtitle?: string; actions?: ReactNode }) {
  return (
    <div className="mb-6 flex flex-wrap items-end justify-between gap-3">
      <div>
        <h1 className="text-2xl font-semibold tracking-tight">{title}</h1>
        {subtitle ? <p className="mt-1 text-sm text-muted">{subtitle}</p> : null}
      </div>
      {actions ? <div className="flex flex-wrap items-center gap-2">{actions}</div> : null}
    </div>
  );
}

type ButtonProps = ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: "primary" | "secondary" | "ghost" | "danger";
  loading?: boolean;
};

const BUTTON_STYLES = {
  primary: "bg-gradient-to-b from-accent-glow/90 to-accent text-white shadow-sm shadow-accent/30 hover:brightness-110 active:brightness-95",
  secondary: "border border-border bg-card text-ink hover:bg-accent-light hover:border-accent/30",
  ghost: "text-muted hover:bg-accent-light hover:text-ink",
  danger: "border border-danger/40 bg-card text-danger hover:bg-warning-bg",
};
const BUTTON_BASE =
  "inline-flex min-h-11 items-center justify-center gap-2 rounded-btn px-4 text-sm font-medium transition disabled:cursor-not-allowed disabled:opacity-50";

export function Button({ variant = "primary", loading, className = "", disabled, children, ...props }: ButtonProps) {
  return (
    <button {...props} disabled={disabled || loading} className={`${BUTTON_BASE} ${BUTTON_STYLES[variant]} ${className}`}>
      {loading ? <span className="h-4 w-4 animate-spin rounded-full border-2 border-current border-t-transparent" aria-hidden /> : null}
      {children}
    </button>
  );
}

/** A link that looks like a button (for moving to another page). */
export function LinkButton({
  href,
  variant = "primary",
  className = "",
  children,
  ...rest
}: { href: string; variant?: ButtonProps["variant"]; className?: string; children: ReactNode; "aria-label"?: string }) {
  return (
    <Link href={href} {...rest} className={`${BUTTON_BASE} ${BUTTON_STYLES[variant ?? "primary"]} ${className}`}>
      {children}
    </Link>
  );
}

export function Skeleton({ className = "" }: { className?: string }) {
  return <div className={`animate-pulse rounded-btn bg-border/60 ${className}`} aria-hidden />;
}

export function Spinner({ label = "Loading" }: { label?: string }) {
  return (
    <div role="status" className="space-y-2 py-2">
      <span className="sr-only">{label}</span>
      <Skeleton className="h-20" />
      <Skeleton className="h-20" />
      <Skeleton className="h-20" />
    </div>
  );
}

export function EmptyState({ title, hint, icon }: { title: string; hint?: string; icon?: ReactNode }) {
  return (
    <div className="rounded-card border border-dashed border-border bg-card/50 px-6 py-12 text-center">
      {icon ? <div className="mx-auto mb-3 flex h-12 w-12 items-center justify-center rounded-full bg-accent-light text-accent">{icon}</div> : null}
      <p className="font-medium">{title}</p>
      {hint ? <p className="mx-auto mt-1 max-w-sm text-sm text-muted">{hint}</p> : null}
    </div>
  );
}

export function StatCard({ label, value, sub, icon }: { label: string; value: string; sub?: string; icon?: ReactNode }) {
  return (
    <div className="flex flex-col items-start gap-2 rounded-card border border-border bg-card p-3 shadow-card sm:flex-row sm:items-center sm:gap-4 sm:p-4">
      {icon ? (
        <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-accent-light text-accent sm:h-11 sm:w-11">{icon}</span>
      ) : null}
      <div className="min-w-0">
        <p className="text-[10px] font-medium uppercase tracking-wide text-muted sm:text-xs">{label}</p>
        <p className="text-xl font-semibold tabular-nums leading-tight sm:text-2xl">{value}</p>
        {sub ? <p className="text-xs text-muted">{sub}</p> : null}
      </div>
    </div>
  );
}

export function StatusBadge({ status, kind = "recording" }: { status: string; kind?: "recording" | "export" }) {
  const info = kind === "export" ? friendlyExportStatus(status) : friendlyStatus(status);
  const tone = {
    ok: "bg-accent-light text-accent",
    wait: "bg-warning-bg text-warning-text",
    bad: "bg-danger/10 text-danger",
  }[info.tone];
  return (
    <span title={info.hint} className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-medium ${tone}`}>
      {info.tone === "wait" ? <span className="h-1.5 w-1.5 animate-pulse rounded-full bg-current" /> : null}
      {info.label}
    </span>
  );
}

export const inputClass =
  "min-h-11 w-full rounded-btn border border-border bg-card px-3 text-sm text-ink placeholder:text-muted focus:border-accent";

// --- toasts ----------------------------------------------------------------

type Toast = { id: number; text: string; tone: "ok" | "error" };
const ToastCtx = createContext<(text: string, tone?: Toast["tone"]) => void>(() => undefined);
export const useToast = () => useContext(ToastCtx);

export function ToastProvider({ children }: { children: ReactNode }) {
  const [toasts, setToasts] = useState<Toast[]>([]);
  const push = useCallback((text: string, tone: Toast["tone"] = "ok") => {
    const id = Date.now() + Math.random();
    setToasts((t) => [...t, { id, text, tone }]);
    setTimeout(() => setToasts((t) => t.filter((x) => x.id !== id)), 3500);
  }, []);
  return (
    <ToastCtx.Provider value={push}>
      {children}
      <div className="pointer-events-none fixed inset-x-0 bottom-20 z-50 flex flex-col items-center gap-2 px-4 md:bottom-6" aria-live="polite">
        {toasts.map((t) => (
          <div
            key={t.id}
            className={`pointer-events-auto flex items-center gap-2 rounded-btn px-4 py-2.5 text-sm text-white shadow-lg ${t.tone === "ok" ? "bg-ink" : "bg-danger"}`}
          >
            {t.tone === "ok" ? <IconCheck width={16} height={16} /> : <IconAlert width={16} height={16} />}
            {t.text}
          </div>
        ))}
      </div>
    </ToastCtx.Provider>
  );
}

export function CopyButton({
  getText,
  label = "Copy",
  doneLabel = "Copied",
  variant = "secondary",
  className = "",
}: {
  getText: () => string;
  label?: string;
  doneLabel?: string;
  variant?: ButtonProps["variant"];
  className?: string;
}) {
  const toast = useToast();
  const [done, setDone] = useState(false);
  return (
    <Button
      type="button"
      variant={variant}
      className={className}
      onClick={async () => {
        const ok = await copyText(getText());
        if (ok) {
          setDone(true);
          toast("Copied. You can paste it now.");
          setTimeout(() => setDone(false), 2000);
        } else {
          toast("Could not copy by itself. Select the text and copy it.", "error");
        }
      }}
    >
      {done ? <IconCheck width={16} height={16} /> : <IconCopy width={16} height={16} />}
      {done ? doneLabel : label}
    </Button>
  );
}

/** A problem shown in plain words, with the likely fix, Retry, and "Copy details" for the developer. */
export function ErrorPanel({
  error,
  title = "Something did not work",
  onRetry,
  context,
}: {
  error: unknown;
  title?: string;
  onRetry?: () => void;
  context?: string;
}) {
  const e = error instanceof ApiError ? error : null;
  const message = e?.message ?? (error instanceof Error ? error.message : String(error));
  const hint = e?.hint;
  const details = () =>
    buildReport(
      null,
      [
        context ? `Where: ${context}` : null,
        `Problem: ${message}`,
        e ? `HTTP status: ${e.status}${e.code ? ` (${e.code})` : ""}` : null,
        e?.path ? `Request: ${e.path.split("?")[0]}` : null,
        e?.requestId ? `Request id: ${e.requestId}` : null,
      ]
        .filter(Boolean)
        .join("\n"),
    );
  return (
    <div role="alert" className="rounded-card border border-danger/25 bg-warning-bg p-4">
      <div className="flex items-start gap-3">
        <IconAlert className="mt-0.5 shrink-0 text-danger" />
        <div className="min-w-0 flex-1">
          <p className="font-medium text-ink">{title}</p>
          <p className="mt-0.5 text-sm text-danger">{message}</p>
          {hint ? <p className="mt-1 text-sm text-warning-text">{hint}</p> : null}
          <div className="mt-3 flex flex-wrap gap-2">
            {onRetry ? (
              <Button variant="secondary" onClick={onRetry} className="min-h-9">
                <IconRefresh width={16} height={16} /> Try again
              </Button>
            ) : null}
            <CopyButton getText={details} label="Copy details to send for help" className="min-h-9" />
          </div>
        </div>
      </div>
    </div>
  );
}

export function ErrorNote({ message }: { message: string }) {
  return (
    <p role="alert" className="rounded-btn bg-warning-bg px-3 py-2 text-sm text-danger">
      {message}
    </p>
  );
}
