"use client";

import { useQuery } from "@tanstack/react-query";
import { useEffect, useRef, useState } from "react";
import { api } from "@/lib/api";
import { IconDownload } from "./icons";
import { ErrorPanel, Skeleton } from "./ui";

interface Props {
  lifelogId: string;
  onTime: (seconds: number) => void;
  /** Bump seekRequest.at to jump to seekRequest.seconds. */
  seekRequest: { seconds: number; at: number } | null;
}

const SPEEDS = [1, 1.25, 1.5, 2];

export function AudioPlayer({ lifelogId, onTime, seekRequest }: Props) {
  const audioRef = useRef<HTMLAudioElement>(null);
  const [speed, setSpeed] = useState(1);
  // Signed URLs are short-lived, so fetch a fresh one whenever a conversation is opened.
  const { data, error, isLoading, refetch } = useQuery({
    queryKey: ["audio-url", lifelogId],
    queryFn: () => api.audioUrl(lifelogId),
    staleTime: 60_000,
  });

  useEffect(() => {
    const el = audioRef.current;
    if (!el || !seekRequest) return;
    el.currentTime = seekRequest.seconds;
    void el.play().catch(() => undefined);
  }, [seekRequest]);

  useEffect(() => {
    if (audioRef.current) audioRef.current.playbackRate = speed;
  }, [speed, data]);

  if (isLoading) return <Skeleton className="h-14" />;
  if (error || !data) {
    return <ErrorPanel title="The audio is not available right now" error={error ?? new Error("No audio URL")} onRetry={() => refetch()} context={`Audio for recording ${lifelogId}`} />;
  }
  return (
    <div className="rounded-card bg-gradient-to-br from-accent-light to-background p-3 ring-1 ring-accent/10">
      <audio
        ref={audioRef}
        controls
        preload="metadata"
        src={data.url}
        className="h-12 w-full accent-[var(--color-accent)]"
        onTimeUpdate={(e) => onTime(e.currentTarget.currentTime)}
        onLoadedMetadata={(e) => {
          e.currentTarget.playbackRate = speed;
        }}
      >
        This browser cannot play the audio. Use the Download audio link instead.
      </audio>
      <div className="mt-2 flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-1" role="group" aria-label="How fast to play">
          {SPEEDS.map((s) => (
            <button
              key={s}
              onClick={() => setSpeed(s)}
              aria-pressed={speed === s}
              className={`min-h-9 rounded-btn px-2.5 text-xs font-medium ${speed === s ? "bg-accent text-white" : "text-muted hover:bg-accent-light"}`}
            >
              {s}×
            </button>
          ))}
        </div>
        <a href={data.url} download className="inline-flex min-h-9 items-center gap-1.5 text-sm font-medium text-accent hover:underline">
          <IconDownload width={16} height={16} /> Download audio
        </a>
      </div>
    </div>
  );
}
