/** Turns a failed request into plain words, with the likely fix. */

export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
    public hint?: string,
    public code?: string,
    public path?: string,
    public requestId?: string,
  ) {
    super(message);
  }
}

export function explain(status: number, serverMessage?: string): { message: string; hint?: string } {
  if (status === 0) {
    return {
      message: "Cannot reach the web app's server.",
      hint: "Check your internet or Wi-Fi. If this Mac runs Rememo, make sure the Rememo App window is still open.",
    };
  }
  if (status === 401) return { message: "Your session ended.", hint: "Sign in again." };
  if (status === 403) return { message: "You do not have access to that.", hint: "Sign in with the right account." };
  if (status === 404) return { message: serverMessage || "That item was not found.", hint: "It may have been removed." };
  if (status === 429) return { message: "Too many requests at once.", hint: "Wait a few seconds and try again." };
  if (status === 502 || status === 503) {
    return {
      message: "The Rememo server is not answering.",
      hint: "On the Mac that runs Rememo: open Docker Desktop, check the containers are green, or double-click Rememo App.command again.",
    };
  }
  if (status >= 500) return { message: serverMessage || "The server hit an error.", hint: "Copy the details and send them to the developer." };
  return { message: serverMessage || `Request failed (${status}).` };
}
