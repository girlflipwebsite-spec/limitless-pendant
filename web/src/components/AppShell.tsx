"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";

const links = [
  { href: "/", label: "Day" },
  { href: "/export", label: "Export" },
  { href: "/api-keys", label: "API keys" },
];

export function AppShell({ children }: { children: React.ReactNode }) {
  const pathname = usePathname();
  const router = useRouter();

  async function signOut() {
    await fetch("/api/auth/logout", { method: "POST" });
    router.replace("/login");
    router.refresh();
  }

  return (
    <div className="min-h-screen md:grid md:grid-cols-[220px_1fr]">
      <aside className="border-b border-border bg-card md:min-h-screen md:border-b-0 md:border-r">
        <div className="flex items-center justify-between px-4 py-3 md:block md:py-6">
          <span className="text-lg font-semibold">Rememo AI</span>
          <button
            onClick={signOut}
            className="min-h-11 rounded-btn px-3 text-sm text-muted hover:text-ink md:hidden"
          >
            Sign out
          </button>
        </div>
        <nav aria-label="Main" className="flex gap-1 overflow-x-auto px-2 pb-2 md:flex-col md:pb-0">
          {links.map((l) => {
            const active = l.href === "/" ? pathname === "/" : pathname.startsWith(l.href);
            return (
              <Link
                key={l.href}
                href={l.href}
                aria-current={active ? "page" : undefined}
                className={`flex min-h-11 items-center whitespace-nowrap rounded-btn px-3 text-sm font-medium ${
                  active ? "bg-accent-light text-accent" : "text-ink hover:bg-background"
                }`}
              >
                {l.label}
              </Link>
            );
          })}
        </nav>
        <div className="hidden px-2 pt-6 md:block">
          <button
            onClick={signOut}
            className="flex min-h-11 w-full items-center rounded-btn px-3 text-sm text-muted hover:bg-background hover:text-ink"
          >
            Sign out
          </button>
        </div>
      </aside>
      <main className="mx-auto w-full max-w-5xl px-4 py-6 md:px-8">{children}</main>
    </div>
  );
}
