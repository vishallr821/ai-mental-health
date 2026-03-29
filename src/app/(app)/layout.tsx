import { redirect } from "next/navigation"
import { createClient } from "@/lib/supabase/server"
import { Sidebar } from "@/components/layout/sidebar"
import { Navbar } from "@/components/layout/navbar"
import { BottomNav } from "@/components/layout/bottom-nav"
import { RiskAlertBanner } from "@/components/shared/risk-alert-banner"

import { CompanionWidget } from "@/components/chat/companion-widget"

export default async function AppLayout({
  children,
}: {
  children: React.ReactNode
}) {
  const supabase = await createClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) {
    redirect("/login")
  }

  const { data: profile } = await supabase
    .from("profiles")
    .select("name")
    .eq("id", user.id)
    .single()

  const userName = profile?.name || ""
  const userEmail = user.email || ""

  return (
    <div className="flex min-h-screen bg-gray-50">
      <Sidebar userName={userName} userEmail={userEmail} />
      <div className="flex-1 flex flex-col min-h-screen">
        <Navbar userName={userName} userEmail={userEmail} />
        <RiskAlertBanner />
        <main className="flex-1 p-4 md:p-6 lg:p-8 pb-20 md:pb-6 animate-fade-in">
          {children}
        </main>
        <BottomNav />
      </div>
      <CompanionWidget userName={userName} />
    </div>
  )
}

