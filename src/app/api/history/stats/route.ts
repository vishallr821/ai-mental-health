import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { format, subDays } from 'date-fns'

export async function GET() {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  const today = format(new Date(), 'yyyy-MM-dd')

  // Get recent logs for stats
  const { data: logs } = await supabase
    .from('daily_logs')
    .select('*')
    .eq('user_id', user.id)
    .gte('log_date', format(subDays(new Date(), 29), 'yyyy-MM-dd'))
    .lte('log_date', today)
    .order('log_date', { ascending: false })

  const recentLogs = logs ?? []

  // Check-in streak (consecutive days ending today)
  let streakDays = 0
  for (let i = 0; i < 365; i++) {
    const checkDate = format(subDays(new Date(), i), 'yyyy-MM-dd')
    const found = recentLogs.find((l: { log_date: string }) => l.log_date === checkDate)
    if (found) {
      streakDays++
    } else {
      break
    }
  }

  // Average sleep (last 7 days with data)
  const last7 = recentLogs.slice(0, 7)
  const avgSleep = last7.length > 0
    ? Math.round((last7.reduce((sum: number, l: { sleep_hours: number }) => sum + l.sleep_hours, 0) / last7.length) * 10) / 10
    : 0

  // Dominant mood
  const moodCounts: Record<string, number> = {}
  for (const l of last7) {
    const mood = (l as { mood: string }).mood
    moodCounts[mood] = (moodCounts[mood] || 0) + 1
  }
  const dominantMood = Object.entries(moodCounts).sort((a, b) => b[1] - a[1])[0]?.[0] ?? null

  // Low risk percentage
  const withRisk = last7.filter((l: { risk_level: string | null }) => l.risk_level != null)
  const lowRiskCount = withRisk.filter((l: { risk_level: string | null }) => l.risk_level === 'low').length
  const lowRiskPercent = withRisk.length > 0
    ? Math.round((lowRiskCount / withRisk.length) * 100)
    : 0

  return NextResponse.json({
    stats: {
      avgSleep,
      dominantMood,
      streakDays,
      lowRiskPercent,
      lowRiskCount,
      totalDays: last7.length,
    },
  })
}
