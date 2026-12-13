import { clockTimeSeconds } from "./dates";
import type { Lifelog } from "./types";

/** Plain Markdown transcript for one conversation (for the Download transcript button). */
export function transcriptMarkdown(log: Lifelog): string {
  const lines = [`# ${log.title}`, ""];
  for (const item of log.contents ?? []) {
    if (item.type !== "blockquote") continue;
    const time = item.startTime ? `**[${clockTimeSeconds(item.startTime)}]** ` : "";
    lines.push(`- ${time}${item.content}`);
  }
  return lines.join("\n") + "\n";
}

export function transcriptLines(log: Lifelog) {
  return (log.contents ?? []).filter((c) => c.type === "blockquote");
}
