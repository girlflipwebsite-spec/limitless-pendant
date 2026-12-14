"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import { IconCheck, IconWave } from "./icons";
import { Button, ErrorNote, inputClass } from "./ui";

const POINTS = [
  "Your Pendant syncs by itself, every conversation saved.",
  "Read, search and replay any moment of your day.",
  "Private by design: your audio stays yours.",
];

function Bars() {
  // Decorative waveform, purely visual.
  const heights = [18, 34, 52, 28, 64, 40, 72, 48, 30, 58, 36, 66, 44, 26, 54, 32, 46, 20];
  return (
    <div className="flex h-20 items-center gap-1.5" aria-hidden>
      {heights.map((h, i) => (
        <span key={i} className="w-1.5 rounded-full bg-white/70" style={{ height: h, opacity: 0.35 + (i % 5) * 0.13 }} />
      ))}
    </div>
  );
}

export function AuthForm({ mode }: { mode: "login" | "register" }) {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const isLogin = mode === "login";

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      const res = await fetch(`/api/auth/${mode}`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ email, password }),
      });
      const body = (await res.json().catch(() => ({}))) as { message?: string };
      if (!res.ok) {
        setError(body.message ?? "Something went wrong. Please try again.");
        return;
      }
      router.replace("/");
      router.refresh();
    } catch {
      setError("Cannot reach the server. Check your connection and try again.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="grid min-h-screen lg:grid-cols-[1.05fr_1fr]">
      <section className="relative hidden overflow-hidden bg-gradient-to-br from-accent-dark via-accent to-accent-glow p-12 text-white lg:flex lg:flex-col lg:justify-between">
        <div className="pointer-events-none absolute -right-24 -top-24 h-80 w-80 rounded-full bg-white/10 blur-3xl" />
        <div className="pointer-events-none absolute -bottom-32 -left-16 h-96 w-96 rounded-full bg-black/10 blur-3xl" />
        <div className="relative flex items-center gap-3">
          <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-white/15 ring-1 ring-white/25"><IconWave /></span>
          <span className="text-xl font-semibold tracking-tight">Rememo</span>
        </div>
        <div className="relative max-w-md">
          <Bars />
          <h2 className="mt-8 text-4xl font-semibold leading-tight tracking-tight">Every conversation, remembered.</h2>
          <ul className="mt-8 space-y-4">
            {POINTS.map((t) => (
              <li key={t} className="flex items-start gap-3 text-white/90">
                <span className="mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-white/20"><IconCheck width={14} height={14} /></span>
                {t}
              </li>
            ))}
          </ul>
        </div>
        <p className="relative text-sm text-white/60">Rememo AI</p>
      </section>

      <section className="flex items-center justify-center px-5 py-10">
        <div className="w-full max-w-sm animate-rise">
          <div className="mb-8 flex items-center gap-2.5 lg:hidden">
            <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-accent-glow to-accent-dark text-white"><IconWave /></span>
            <span className="text-xl font-semibold tracking-tight">Rememo</span>
          </div>
          <h1 className="text-3xl font-semibold tracking-tight">{isLogin ? "Welcome back" : "Create your account"}</h1>
          <p className="mb-8 mt-2 text-muted">{isLogin ? "Sign in to see your recordings." : "It takes a minute. Your recordings stay private."}</p>
          <form onSubmit={submit} className="space-y-4">
            <div>
              <label htmlFor="email" className="mb-1.5 block text-sm font-medium">Email</label>
              <input id="email" type="email" autoComplete="email" required placeholder="you@example.com" value={email} onChange={(e) => setEmail(e.target.value)} className={inputClass} />
            </div>
            <div>
              <label htmlFor="password" className="mb-1.5 block text-sm font-medium">Password</label>
              <input id="password" type={show ? "text" : "password"} autoComplete={isLogin ? "current-password" : "new-password"} required minLength={8} value={password} onChange={(e) => setPassword(e.target.value)} className={inputClass} />
              <div className="mt-1 flex items-center justify-between">
                <label className="flex min-h-11 items-center gap-2 text-sm text-muted">
                  <input type="checkbox" checked={show} onChange={(e) => setShow(e.target.checked)} className="accent-[var(--color-accent)]" /> Show password
                </label>
                {!isLogin ? <span className="text-xs text-muted">At least 8 characters</span> : null}
              </div>
            </div>
            {error ? <ErrorNote message={error} /> : null}
            <Button type="submit" loading={busy} className="w-full">
              {isLogin ? "Sign in" : "Create account"}
            </Button>
          </form>
          <p className="mt-6 text-center text-sm text-muted">
            {isLogin ? "New here? " : "Already have an account? "}
            <Link href={isLogin ? "/register" : "/login"} className="font-medium text-accent hover:underline">
              {isLogin ? "Create an account" : "Sign in"}
            </Link>
          </p>
        </div>
      </section>
    </main>
  );
}
