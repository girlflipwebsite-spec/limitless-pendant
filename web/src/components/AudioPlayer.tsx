"use client";

import { useQuery } from "@tanstack/react-query";
import { useEffect, useRef } from "react";
import { api } from "@/lib/api";
import { ErrorNote, Spinner } from "./ui";

interface Props {
  lifelogId: string;
  onTime: (seconds: number) => void;
  /** Bump seekRequest.at to jump to seekRequest.seconds. */
  seekRequest: { seconds: number; at: number } | null;
}

export function AudioPlayer({ lifelogId, onTime, seekRequest }: Props) {
  const audioRef = useRef<HTMLAudioElement>(null);
  // Signed URLs are short-lived, so fetch a fresh one whenever a conversation is opened.
  const { data, error, isLoading } = useQuery({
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

  if (isLoading) return <Spinner label="Loading audio" />;
  if (error || !data) {
    return <ErrorNote message="Audio is not available yet. It appears once transcription finishes." />;
  }
  return (
    <div>
      {/* Fixed height so nothing jumps when the audio loads. */}
      <audio
        ref={audioRef}
        controls
        preload="metadata"
        src={data.url}
        className="h-12 w-full"
        onTimeUpdate={(e) => onTime(e.currentTarget.currentTime)}
      >
        Your browser cannot play this audio.
      </audio>
      <a
        href={data.url}
        download
        className="mt-2 inline-flex min-h-11 items-center text-sm font-medium text-accent underline"
      >
        Download audio
      </a>
    </div>
  );
}
