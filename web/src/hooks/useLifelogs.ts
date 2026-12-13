"use client";

import { useQuery } from "@tanstack/react-query";
import { api } from "@/lib/api";
import { browserTimezone } from "@/lib/dates";

export function useLifelogs(date: string, search: string) {
  const timezone = browserTimezone();
  return useQuery({
    queryKey: ["lifelogs", date, search, timezone],
    queryFn: () => api.listLifelogs({ date, timezone, search: search || undefined }),
    // Recordings still being transcribed update on their own.
    refetchInterval: (query) => {
      const logs = query.state.data?.data.lifelogs ?? [];
      return logs.some((l) => l.status === "queued" || l.status === "processing") ? 5000 : false;
    },
  });
}
