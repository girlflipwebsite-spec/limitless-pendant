import Link from "next/link";

export default function NotFound() {
  return (
    <main className="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4 text-center">
      <h1 className="text-lg font-semibold">Page not found</h1>
      <p className="mt-1 text-sm text-muted">That page does not exist.</p>
      <Link href="/" className="mt-4 font-medium text-accent underline">Back to your day</Link>
    </main>
  );
}
