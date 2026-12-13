import { NextResponse } from "next/server";
import { SERVER_URL, hasSession } from "@/lib/session";

/** Checks, from the web app's own server, whether the Rememo API answers. Reveals no secrets. */
export async function GET() {
  const started = Date.now();
  let reachable = false;
  let healthStatus: number | null = null;
  let error: string | null = null;
  try {
    const res = await fetch(`${SERVER_URL}/health`, { cache: "no-store", signal: AbortSignal.timeout(5000) });
    healthStatus = res.status;
    reachable = res.ok;
    if (!res.ok) error = `The server answered with status ${res.status}.`;
  } catch (err) {
    error = err instanceof Error ? (err.cause instanceof Error ? err.cause.message : err.message) : String(err);
  }
  return NextResponse.json({
    serverUrl: SERVER_URL,
    reachable,
    healthStatus,
    latencyMs: reachable ? Date.now() - started : null,
    error,
    hasSession: await hasSession(),
    time: new Date().toISOString(),
  });
}
