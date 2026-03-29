import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { format, subDays } from 'date-fns'
import { calculateRisk } from '@/lib/risk-engine/calculator'

export async function GET(request: Request) {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  const { searchParams } = new URL(request.url)
  const period = searchParams.get('period') ?? 'week'

  const today = format(new Date(), 'yyyy-MM-dd')
  const startDate = period === 'month'
    ? format(subDays(new Date(), 29), 'yyyy-MM-dd')
    : format(subDays(new Date(), 6), 'yyyy-MM-dd')

  const [profileRes, logsRes] = await Promise.all([
    supabase.from('profiles').select('*').eq('id', user.id).single(),
    supabase
      .from('daily_logs')
      .select('*')
      .eq('user_id', user.id)
      .gte('log_date', startDate)
      .lte('log_date', today)
      .order('log_date', { ascending: true }),
  ])

  const profile = profileRes.data
  const logs = logsRes.data ?? []

  // Stats
  const sleepArr = logs.map((l: { sleep_hours: number }) => l.sleep_hours)
  const avgSleep = sleepArr.length > 0
    ? Math.round((sleepArr.reduce((a: number, b: number) => a + b, 0) / sleepArr.length) * 10) / 10
    : 0

  const moodCounts: Record<string, number> = {}
  for (const l of logs) {
    const mood = (l as { mood: string }).mood
    moodCounts[mood] = (moodCounts[mood] || 0) + 1
  }
  const dominantMood = Object.entries(moodCounts).sort((a, b) => b[1] - a[1])[0]?.[0] ?? null

  const withRisk = logs.filter((l: { risk_level: string | null }) => l.risk_level != null)
  const riskCounts = { low: 0, moderate: 0, high: 0 }
  for (const l of withRisk) {
    const level = (l as { risk_level: string }).risk_level as keyof typeof riskCounts
    if (level in riskCounts) riskCounts[level]++
  }

  // Today's risk
  let riskResult = null
  const todayLog = logs.find((l: { log_date: string }) => l.log_date === today)
  if (todayLog) {
    const { data: recentLogs } = await supabase
      .from('daily_logs')
      .select('mood, log_date')
      .eq('user_id', user.id)
      .lt('log_date', today)
      .order('log_date', { ascending: false })
      .limit(14)

    let consecutiveNegativeDays = 0
    if (recentLogs) {
      for (const entry of recentLogs) {
        if (entry.mood === 'stressed' || entry.mood === 'sad') {
          consecutiveNegativeDays++
        } else break
      }
    }

    riskResult = calculateRisk({
      mood: (todayLog as { mood: string }).mood,
      sleepHours: (todayLog as { sleep_hours: number }).sleep_hours,
      screenTimeHours: (todayLog as { screen_time_hours: number }).screen_time_hours,
      socialLevel: (todayLog as { social_level: number }).social_level,
      consecutiveNegativeDays,
    })
  }

  // Streak
  let streakDays = 0
  for (let i = 0; i < 365; i++) {
    const d = format(subDays(new Date(), i), 'yyyy-MM-dd')
    if (logs.find((l: { log_date: string }) => l.log_date === d)) {
      streakDays++
    } else break
  }

  return NextResponse.json({
    profile,
    logs,
    stats: { avgSleep, dominantMood, streakDays, riskCounts },
    riskResult,
    period,
    startDate,
    endDate: today,
  })
}
