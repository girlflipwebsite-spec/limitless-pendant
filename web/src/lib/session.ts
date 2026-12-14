import "server-only";
import { cookies } from "next/headers";

export const SERVER_URL = (process.env.REMEMO_SERVER_URL ?? "http://localhost:8000").replace(/\/$/, "");
export const ACCESS_COOKIE = "rm_access";
export const REFRESH_COOKIE = "rm_refresh";

export interface TokenPair {
  access_token: string;
  refresh_token: string;
}

const secure = process.env.COOKIE_SECURE === "true";

/** Tokens live only in httpOnly cookies, so page scripts can never read them. */
export async function setTokens(pair: TokenPair): Promise<void> {
  const jar = await cookies();
  const base = { httpOnly: true, sameSite: "lax" as const, secure, path: "/" };
  jar.set(ACCESS_COOKIE, pair.access_token, { ...base, maxAge: 60 * 15 });
  jar.set(REFRESH_COOKIE, pair.refresh_token, { ...base, maxAge: 60 * 60 * 24 * 365 });
}

export async function clearTokens(): Promise<void> {
  const jar = await cookies();
  jar.delete(ACCESS_COOKIE);
  jar.delete(REFRESH_COOKIE);
}

export async function hasSession(): Promise<boolean> {
  const jar = await cookies();
  return Boolean(jar.get(ACCESS_COOKIE)?.value || jar.get(REFRESH_COOKIE)?.value);
}

export async function refreshTokens(refreshToken: string): Promise<TokenPair | null> {
  const res = await fetch(`${SERVER_URL}/v1/auth/refresh`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ refresh_token: refreshToken }),
    cache: "no-store",
  });
  if (!res.ok) return null;
  return (await res.json()) as TokenPair;
}
