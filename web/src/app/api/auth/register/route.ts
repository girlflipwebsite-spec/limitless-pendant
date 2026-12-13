import { NextRequest, NextResponse } from "next/server";
import { SERVER_URL, setTokens, type TokenPair } from "@/lib/session";

export async function POST(req: NextRequest) {
  const body = (await req.json().catch(() => null)) as { email?: string; password?: string } | null;
  if (!body?.email || !body.password) {
    return NextResponse.json({ message: "Enter your email and password." }, { status: 400 });
  }
  const res = await fetch(`${SERVER_URL}/v1/auth/register`, {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ email: body.email, password: body.password }),
    cache: "no-store",
  }).catch(() => null);
  if (!res) return NextResponse.json({ message: "Cannot reach the Rememo server." }, { status: 502 });
  const data = (await res.json().catch(() => ({}))) as Partial<TokenPair> & { message?: string };
  if (!res.ok || !data.access_token || !data.refresh_token) {
    return NextResponse.json(
      { message: data.message ?? "Could not sign in." },
      { status: res.status >= 400 ? res.status : 400 },
    );
  }
  await setTokens({ access_token: data.access_token, refresh_token: data.refresh_token });
  return NextResponse.json({ ok: true });
}
