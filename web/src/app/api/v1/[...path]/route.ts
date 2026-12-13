import { cookies } from "next/headers";
import { NextRequest, NextResponse } from "next/server";
import {
  ACCESS_COOKIE,
  REFRESH_COOKIE,
  SERVER_URL,
  clearTokens,
  refreshTokens,
  setTokens,
} from "@/lib/session";

/**
 * Same-origin proxy to the Rememo server. It adds the Bearer token from the
 * httpOnly cookie and refreshes it once when the server says 401.
 */
async function forward(req: NextRequest, ctx: { params: Promise<{ path: string[] }> }) {
  const { path } = await ctx.params;
  const target = `${SERVER_URL}/v1/${path.map(encodeURIComponent).join("/")}${req.nextUrl.search}`;
  const hasBody = !["GET", "HEAD"].includes(req.method);
  const body = hasBody ? await req.arrayBuffer() : undefined;
  const contentType = req.headers.get("content-type");

  const call = (token: string) =>
    fetch(target, {
      method: req.method,
      headers: { authorization: `Bearer ${token}`, ...(contentType ? { "content-type": contentType } : {}) },
      body,
      cache: "no-store",
    });

  const jar = await cookies();
  const access = jar.get(ACCESS_COOKIE)?.value;
  const refresh = jar.get(REFRESH_COOKIE)?.value;

  const requestId = crypto.randomUUID();
  const unreachable = (err: unknown) =>
    NextResponse.json(
      {
        error: "server_unreachable",
        message: "The Rememo server is not answering.",
        hint: "On the Mac that runs Rememo: open Docker Desktop and check the containers are running, or double-click Rememo App.command again.",
        detail: err instanceof Error ? err.message : String(err),
      },
      { status: 502, headers: { "x-request-id": requestId } },
    );

  let res: Response | null = null;
  try {
    res = access ? await call(access) : null;
    if ((!res || res.status === 401) && refresh) {
      const pair = await refreshTokens(refresh);
      if (pair) {
        await setTokens(pair);
        res = await call(pair.access_token);
      }
    }
  } catch (err) {
    return unreachable(err);
  }
  if (!res || res.status === 401) {
    await clearTokens();
    return NextResponse.json({ error: "unauthorized", message: "Please sign in again." }, { status: 401 });
  }
  const headers = new Headers({ "x-request-id": requestId });
  const type = res.headers.get("content-type");
  if (type) headers.set("content-type", type);
  const retry = res.headers.get("retry-after");
  if (retry) headers.set("retry-after", retry);
  return new NextResponse(res.status === 204 ? null : res.body, { status: res.status, headers });
}

export { forward as GET, forward as POST, forward as DELETE };
