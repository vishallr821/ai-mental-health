import { createClient } from "@/lib/supabase/server"
import { format, subDays } from "date-fns"
import { HistoryDashboard } from "@/components/history/history-dashboard"

export default async function HistoryPage() {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  let weekLogs: ReturnType<typeof Object>[] = []
  let monthLogs: ReturnType<typeof Object>[] = []
  let stats = {
    avgSleep: 0,
    dominantMood: null as string | null,
    streakDays: 0,
    lowRiskPercent: 0,
    lowRiskCount: 0,
    totalDays: 0,
  }

  if (user) {
    const today = format(new Date(), "yyyy-MM-dd")
    const sevenAgo = format(subDays(new Date(), 6), "yyyy-MM-dd")
    const thirtyAgo = format(subDays(new Date(), 29), "yyyy-MM-dd")

    const [weekRes, monthRes] = await Promise.all([
      supabase
        .from("daily_logs")
        .select("*")
        .eq("user_id", user.id)
        .gte("log_date", sevenAgo)
        .lte("log_date", today)
        .order("log_date", { ascending: true }),
      supabase
        .from("daily_logs")
        .select("*")
        .eq("user_id", user.id)
        .gte("log_date", thirtyAgo)
        .lte("log_date", today)
        .order("log_date", { ascending: true }),
    ])

    weekLogs = weekRes.data ?? []
    monthLogs = monthRes.data ?? []

    // Streak
    let streakDays = 0
    for (let i = 0; i < 365; i++) {
      const d = format(subDays(new Date(), i), "yyyy-MM-dd")
      if ((monthRes.data ?? []).find((l: { log_date: string }) => l.log_date === d)) {
        streakDays++
      } else {
        break
      }
    }

    // Avg sleep (week)
    const wk = weekLogs as Array<{ sleep_hours: number; mood: string; risk_level: string | null }>
    const avgSleep = wk.length > 0
      ? Math.round((wk.reduce((s, l) => s + l.sleep_hours, 0) / wk.length) * 10) / 10
      : 0

    // Dominant mood (week)
    const moodCounts: Record<string, number> = {}
    for (const l of wk) {
      moodCounts[l.mood] = (moodCounts[l.mood] || 0) + 1
    }
    const dominantMood = Object.entries(moodCounts).sort((a, b) => b[1] - a[1])[0]?.[0] ?? null

    // Low risk %
    const withRisk = wk.filter((l) => l.risk_level != null)
    const lowRiskCount = withRisk.filter((l) => l.risk_level === "low").length
    const lowRiskPercent = withRisk.length > 0
      ? Math.round((lowRiskCount / withRisk.length) * 100)
      : 0

    stats = { avgSleep, dominantMood, streakDays, lowRiskPercent, lowRiskCount, totalDays: wk.length }
  }

  return (
    <HistoryDashboard
      weekLogs={weekLogs as any}
      monthLogs={monthLogs as any}
      stats={stats}
    />
  )
}
