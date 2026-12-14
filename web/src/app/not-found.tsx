import Link from "next/link";

export default function NotFound() {
  return (
    <main className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4 text-center">
      <h1 className="text-lg font-semibold">We could not find that page</h1>
      <p className="mt-1 text-sm text-muted">The link may be old or mistyped.</p>
      <Link href="/" className="mt-4 font-medium text-accent underline">Go to Today</Link>
    </main>
  );
}
