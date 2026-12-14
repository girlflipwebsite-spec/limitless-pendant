"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Card, CopyButton, EmptyState, ErrorPanel, PageHeader, Spinner, inputClass } from "@/components/ui";
import { api } from "@/lib/api";
import { addedOn } from "@/lib/friendly";
import type { ApiKeyCreated } from "@/lib/types";

// The route stays /api-keys so old links keep working; people see "Devices".
export default function DevicesPage() {
  const queryClient = useQueryClient();
  const [name, setName] = useState("");
  const [created, setCreated] = useState<ApiKeyCreated | null>(null);

  const keys = useQuery({ queryKey: ["api-keys"], queryFn: api.listKeys });
  const create = useMutation({
    mutationFn: () => api.createKey(name.trim()),
    onSuccess: (key) => {
      setCreated(key);
      setName("");
      void queryClient.invalidateQueries({ queryKey: ["api-keys"] });
    },
  });
  const revoke = useMutation({
    mutationFn: (id: string) => api.revokeKey(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["api-keys"] }),
  });

  const active = (keys.data ?? []).filter((k) => !k.revoked_at);

  return (
    <div>
      <PageHeader
        title="Connect your devices"
        subtitle="Only needed to link the Rememo app on your Mac or phone to your account. If recordings already show up, you can skip this page."
      />

      <Card className="mb-6">
        <h2 className="mb-1 text-base font-semibold">Link a new device</h2>
        <p className="mb-3 text-sm text-muted">
          Give the device a name, then press the button. You will get a private code. Paste that code into the Rememo app on the device (open its settings).
        </p>
        <form
          onSubmit={(e) => {
            e.preventDefault();
            if (name.trim()) create.mutate();
          }}
          className="flex flex-wrap items-end gap-2"
        >
          <div className="min-w-48 flex-1">
            <label htmlFor="keyname" className="mb-1 block text-sm font-medium">
              Name of the device
            </label>
            <input
              id="keyname"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="For example: My Mac"
              maxLength={120}
              className={inputClass}
            />
          </div>
          <Button type="submit" disabled={!name.trim() || create.isPending} loading={create.isPending}>
            Get my code
          </Button>
        </form>
        {create.error ? (
          <div className="mt-3">
            <ErrorPanel title="We could not make a code" error={create.error} context="Devices, make code" />
          </div>
        ) : null}
        {created ? (
          <div className="mt-4 rounded-btn bg-accent-light p-3">
            <p className="text-sm font-medium">Here is your code. Copy it now, because it is shown only once.</p>
            <div className="mt-2 flex flex-wrap items-center gap-2">
              <code className="break-all rounded-btn bg-card px-2 py-1 text-sm">{created.key}</code>
              <CopyButton label="Copy code" doneLabel="Copied" getText={() => created.key} />
            </div>
          </div>
        ) : null}
      </Card>

      <h2 className="mb-2 text-lg font-semibold">Devices that are linked</h2>
      {keys.isLoading ? <Spinner label="Loading your devices" /> : null}
      {keys.error ? <ErrorPanel title="We could not load your devices" error={keys.error} onRetry={() => keys.refetch()} context="Devices, list" /> : null}
      {keys.data && active.length === 0 ? (
        <EmptyState title="No devices linked yet" hint="Link your Mac or phone above. Then its recordings will show up here by themselves." />
      ) : null}
      <ul className="space-y-2">
        {active.map((k) => (
          <li key={k.id} className="flex flex-wrap items-center justify-between gap-2 rounded-card border border-border bg-card px-4 py-3">
            <div>
              <p className="font-medium">{k.name}</p>
              <p className="text-sm text-muted">Linked on {addedOn(k.created_at)}</p>
            </div>
            <Button
              variant="danger"
              disabled={revoke.isPending}
              aria-label={`Unlink ${k.name}`}
              onClick={() => {
                if (window.confirm(`Unlink "${k.name}"? It will stop sending recordings until you link it again. Nothing already saved is deleted.`)) revoke.mutate(k.id);
              }}
            >
              Unlink
            </Button>
          </li>
        ))}
      </ul>

      <details className="mt-8 rounded-card border border-border bg-card p-4">
        <summary className="min-h-11 cursor-pointer py-2 text-sm font-medium text-muted">For the developer</summary>
        <p className="mb-2 text-sm text-muted">The code is an API key. Use it in scripts like this:</p>
        <pre className="overflow-x-auto text-sm">{`curl "https://YOUR-SERVER/v1/lifelogs?date=2026-12-09" \\
  -H "X-API-Key: rm_..."`}</pre>
        <p className="mt-2 text-sm text-muted">
          In the Mac app run <code>python -m pendant.cli login</code> and paste the server address and the code.
        </p>
      </details>
    </div>
  );
}
