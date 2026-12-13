"use client";

import { useQuery } from "@tanstack/react-query";
import type { ServerCheck } from "@/lib/diag";

export async function fetchServerCheck(): Promise<ServerCheck> {
  try {
    const res = await fetch("/api/diagnostics", { cache: "no-store" });
    return (await res.json()) as ServerCheck;
  } catch {
    return {
      serverUrl: "?",
      reachable: false,
      healthStatus: null,
      latencyMs: null,
      error: "The web app itself did not answer. Check that the Rememo App window is still open.",
      hasSession: false,
      time: new Date().toISOString(),
    };
  }
}

export function useServerCheck() {
  return useQuery({ queryKey: ["server-check"], queryFn: fetchServerCheck, refetchInterval: 30_000 });
}
