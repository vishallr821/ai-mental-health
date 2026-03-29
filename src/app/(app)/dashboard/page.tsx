import { createClient } from "@/lib/supabase/server"
import { format, subDays, differenceInDays } from "date-fns"
import { DashboardContent } from "@/components/shared/dashboard-content"
import type { DailyLog } from "@/types"

export const metadata = {
  title: "Dashboard — DA14ET",
  description: "Your daily mental health overview and wellness insights.",
}

export default async function DashboardPage() {
  const supabase = await createClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) return null

  const today = format(new Date(), "yyyy-MM-dd")
  const sevenDaysAgo = format(subDays(new Date(), 6), "yyyy-MM-dd")

  const [profileRes, todayRes, weekRes] = await Promise.all([
    supabase
      .from("profiles")
      .select("name, created_at")
      .eq("id", user.id)
      .single(),
    supabase
      .from("daily_logs")
      .select("*")
      .eq("user_id", user.id)
      .eq("log_date", today)
      .maybeSingle(),
    supabase
      .from("daily_logs")
      .select("*")
      .eq("user_id", user.id)
      .gte("log_date", sevenDaysAgo)
      .lte("log_date", today)
      .order("log_date", { ascending: true }),
  ])

  const profile = profileRes.data
  const todayLog = todayRes.data as DailyLog | null
  const last7Logs = (weekRes.data ?? []) as DailyLog[]

  // Calculate streak
  let streakDays = 0
  const allDates = new Set(last7Logs.map((l) => l.log_date))
  for (let i = 0; i < 365; i++) {
    const d = format(subDays(new Date(), i), "yyyy-MM-dd")
    if (allDates.has(d) || (i > 6 && false)) {
      // For days beyond 7, we'd need more data; keep simple for now
      if (i <= 6 && allDates.has(d)) streakDays++
      else break
    } else break
  }

  const dayNumber = profile?.created_at
    ? differenceInDays(new Date(), new Date(profile.created_at)) + 1
    : 1

  return (
    <DashboardContent
      userName={profile?.name || ""}
      dayNumber={dayNumber}
      todayLog={todayLog}
      last7Logs={last7Logs}
      streakDays={streakDays}
    />
  )
}
