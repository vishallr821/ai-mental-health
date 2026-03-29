import { createClient } from "@/lib/supabase/server"
import { format } from "date-fns"
import { calculateRisk } from "@/lib/risk-engine/calculator"
import { WELLNESS_SUGGESTIONS, getSuggestionsForRisk } from "@/lib/wellness/suggestions"
import { WellnessDashboard } from "@/components/wellness/wellness-dashboard"

export const metadata = {
  title: "Wellness — DA14ET",
  description: "Personalized wellness suggestions based on your mental health data.",
}

export default async function WellnessPage() {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  const today = format(new Date(), "yyyy-MM-dd")
  let suggestions = WELLNESS_SUGGESTIONS.slice(0, 5)
  let riskLevel: string | null = null
  let completedIds: string[] = []
  let aiEnabled = false
  let todayData = {
    mood: null as string | null,
    sleepHours: null as number | null,
    socialLevel: null as number | null,
    screenTimeHours: null as number | null,
    userName: "",
  }

  if (user) {
    // Fetch profile + today's log in parallel
    const [profileRes, logRes] = await Promise.all([
      supabase
        .from("profiles")
        .select("name, ai_suggestions_enabled")
        .eq("id", user.id)
        .single(),
      supabase
        .from("daily_logs")
        .select("*")
        .eq("user_id", user.id)
        .eq("log_date", today)
        .maybeSingle(),
    ])

    aiEnabled = profileRes.data?.ai_suggestions_enabled || false
    todayData.userName = profileRes.data?.name || ""

    const log = logRes.data

    if (log) {
      todayData.mood = log.mood
      todayData.sleepHours = log.sleep_hours
      todayData.socialLevel = log.social_level
      todayData.screenTimeHours = log.screen_time_hours
      riskLevel = log.risk_level

      if (log.risk_score != null) {
        const { data: recentLogs } = await supabase
          .from("daily_logs")
          .select("mood, log_date")
          .eq("user_id", user.id)
          .lt("log_date", today)
          .order("log_date", { ascending: false })
          .limit(14)

        let consecutiveNegativeDays = 0
        if (recentLogs) {
          for (const entry of recentLogs) {
            if (entry.mood === "stressed" || entry.mood === "sad") {
              consecutiveNegativeDays++
            } else break
          }
        }

        const riskResult = calculateRisk({
          mood: log.mood,
          sleepHours: log.sleep_hours,
          screenTimeHours: log.screen_time_hours,
          socialLevel: log.social_level,
          consecutiveNegativeDays,
        })

        suggestions = getSuggestionsForRisk(riskResult)
      }
    }

    // Fetch completed suggestions for today
    const { data: completions } = await supabase
      .from("wellness_completions")
      .select("suggestion_id")
      .eq("user_id", user.id)
      .eq("log_date", today)

    completedIds = (completions ?? []).map((r: { suggestion_id: string }) => r.suggestion_id)
  }

  return (
    <WellnessDashboard
      suggestions={suggestions}
      completedIds={completedIds}
      riskLevel={riskLevel}
      date={today}
      aiEnabled={aiEnabled}
      todayData={todayData}
    />
  )
}
