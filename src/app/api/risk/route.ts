import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { calculateRisk } from '@/lib/risk-engine/calculator'

export async function GET(request: Request) {
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  const { searchParams } = new URL(request.url)
  const date = searchParams.get('date')

  if (!date) {
    return NextResponse.json({ error: 'date query param required' }, { status: 400 })
  }

  const { data: log, error } = await supabase
    .from('daily_logs')
    .select('*')
    .eq('user_id', user.id)
    .eq('log_date', date)
    .maybeSingle()

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  if (!log) {
    return NextResponse.json({ log: null, risk: null })
  }

  // Count consecutive negative days for full risk re-calculation
  const { data: recentLogs } = await supabase
    .from('daily_logs')
    .select('mood, log_date')
    .eq('user_id', user.id)
    .lt('log_date', date)
    .order('log_date', { ascending: false })
    .limit(14)

  let consecutiveNegativeDays = 0
  if (recentLogs) {
    for (const entry of recentLogs) {
      if (entry.mood === 'stressed' || entry.mood === 'sad') {
        consecutiveNegativeDays++
      } else {
        break
      }
    }
  }

  const risk = calculateRisk({
    mood: log.mood,
    sleepHours: log.sleep_hours,
    screenTimeHours: log.screen_time_hours,
    socialLevel: log.social_level,
    consecutiveNegativeDays,
  })

  return NextResponse.json({ log, risk })
}

export async function POST() {
  return NextResponse.json({ message: 'Use POST /api/behavior instead for risk calculation' })
}
