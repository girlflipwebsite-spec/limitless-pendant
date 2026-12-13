"use client";

import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { Button, Card, EmptyState, ErrorNote, Spinner, inputClass } from "@/components/ui";
import { api } from "@/lib/api";
import type { ApiKeyCreated } from "@/lib/types";

export default function ApiKeysPage() {
  const queryClient = useQueryClient();
  const [name, setName] = useState("");
  const [created, setCreated] = useState<ApiKeyCreated | null>(null);
  const [copied, setCopied] = useState(false);

  const keys = useQuery({ queryKey: ["api-keys"], queryFn: api.listKeys });
  const create = useMutation({
    mutationFn: () => api.createKey(name.trim()),
    onSuccess: (key) => {
      setCreated(key);
      setCopied(false);
      setName("");
      void queryClient.invalidateQueries({ queryKey: ["api-keys"] });
    },
  });
  const revoke = useMutation({
    mutationFn: (id: string) => api.revokeKey(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["api-keys"] }),
  });

  async function copy(text: string) {
    await navigator.clipboard.writeText(text);
    setCopied(true);
  }

  const active = (keys.data ?? []).filter((k) => !k.revoked_at);

  return (
    <div>
      <h1 className="mb-1 text-2xl font-semibold">API keys</h1>
      <p className="mb-4 text-sm text-muted">
        Keys let the Mac app (and scripts) upload and read your recordings. A key is shown once, when you create it.
      </p>

      <Card className="mb-6">
        <form
          onSubmit={(e) => {
            e.preventDefault();
            if (name.trim()) create.mutate();
          }}
          className="flex flex-wrap items-end gap-2"
        >
          <div className="min-w-48 flex-1">
            <label htmlFor="keyname" className="mb-1 block text-sm font-medium">
              Key name
            </label>
            <input
              id="keyname"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="My Mac"
              maxLength={120}
              className={inputClass}
            />
          </div>
          <Button type="submit" disabled={!name.trim() || create.isPending}>
            Create key
          </Button>
        </form>
        {create.error ? (
          <div className="mt-3">
            <ErrorNote message={create.error.message} />
          </div>
        ) : null}
        {created ? (
          <div className="mt-4 rounded-btn bg-accent-light p-3">
            <p className="text-sm font-medium">Copy this key now. You will not be able to see it again.</p>
            <div className="mt-2 flex flex-wrap items-center gap-2">
              <code className="break-all rounded-btn bg-card px-2 py-1 text-sm">{created.key}</code>
              <Button variant="secondary" onClick={() => copy(created.key)}>
                {copied ? "Copied" : "Copy"}
              </Button>
            </div>
          </div>
        ) : null}
      </Card>

      <h2 className="mb-2 text-lg font-semibold">Your keys</h2>
      {keys.isLoading ? <Spinner label="Loading keys" /> : null}
      {keys.error ? <ErrorNote message={keys.error.message} /> : null}
      {keys.data && active.length === 0 ? (
        <EmptyState title="No keys yet" hint="Create one above to connect your Mac app." />
      ) : null}
      <ul className="space-y-2">
        {active.map((k) => (
          <li key={k.id} className="flex flex-wrap items-center justify-between gap-2 rounded-card border border-border bg-card px-4 py-3">
            <div>
              <p className="font-medium">{k.name}</p>
              <p className="text-sm text-muted">
                {k.prefix}… · created {k.created_at.slice(0, 10)}
              </p>
            </div>
            <Button
              variant="danger"
              disabled={revoke.isPending}
              onClick={() => {
                if (window.confirm(`Revoke "${k.name}"? Anything using it will stop working.`)) revoke.mutate(k.id);
              }}
            >
              Revoke
            </Button>
          </li>
        ))}
      </ul>

      <h2 className="mb-2 mt-8 text-lg font-semibold">Use a key</h2>
      <Card>
        <pre className="overflow-x-auto text-sm">{`curl "https://YOUR-SERVER/v1/lifelogs?date=2026-12-09" \\
  -H "X-API-Key: rm_..."`}</pre>
        <p className="mt-2 text-sm text-muted">
          In the Mac app run <code>python -m pendant.cli login</code> and paste the server address and the key.
        </p>
      </Card>
    </div>
  );
}
