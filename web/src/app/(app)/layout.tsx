import { redirect } from "next/navigation";
import { AppShell } from "@/components/AppShell";
import { hasSession } from "@/lib/session";

export default async function AppLayout({ children }: { children: React.ReactNode }) {
  if (!(await hasSession())) redirect("/login");
  return <AppShell>{children}</AppShell>;
}
