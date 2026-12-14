"use client";

import { useEffect } from "react";
import { Button, Card, CopyButton } from "@/components/ui";
import { buildReport, recordEvent } from "@/lib/diag";

export default function ErrorPage({ error, reset }: { error: Error; reset: () => void }) {
  useEffect(() => recordEvent({ kind: "error", message: `Page crashed: ${error.message}` }), [error]);
  return (
    <main className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4">
      <Card>
        <h1 className="text-lg font-semibold">This page ran into a problem</h1>
        <p className="mt-1 text-sm text-muted">Your recordings are safe. Press Try again. If it keeps happening, copy the details and send them to your developer.</p>
        <div className="mt-4 flex gap-2">
          <Button onClick={reset}>Try again</Button>
          <CopyButton getText={() => buildReport(null, `Crash: ${error.message}`)} label="Copy details to send" />
        </div>
      </Card>
    </main>
  );
}
