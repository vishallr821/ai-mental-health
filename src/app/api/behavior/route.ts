import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { z } from 'zod'
import { calculateRisk } from '@/lib/risk-engine/calculator'

const bodySchema = z.object({
  sleepHours: z.number().min(0).max(24),
  screenTimeHours: z.number().min(0).max(24),
  socialLevel: z.number().min(0).max(10),
  date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
})

export async function GET() {
  return NextResponse.json({ message: 'Behavior data' })
}

export async function POST(request: Request) {
  const supabase = await createClient()

  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  // Validate body
  const raw = await request.json()
  const parsed = bodySchema.safeParse(raw)
  if (!parsed.success) {
    return NextResponse.json({ error: parsed.error.flatten().fieldErrors }, { status: 400 })
  }

  const { sleepHours, screenTimeHours, socialLevel, date } = parsed.data

  // Fetch today's mood from daily_logs (saved during check-in step)
  const { data: todayLog } = await supabase
    .from('daily_logs')
    .select('mood')
    .eq('user_id', user.id)
    .eq('log_date', date)
    .maybeSingle()

  const mood = todayLog?.mood ?? 'neutral'

  // Count consecutive negative days (mood IN stressed, sad) going backwards
  const { data: recentLogs } = await supabase
    .from('daily_logs')
    .select('mood, log_date')
    .eq('user_id', user.id)
    .lt('log_date', date)
    .order('log_date', { ascending: false })
    .limit(14)

  let consecutiveNegativeDays = 0
  if (recentLogs) {
    for (const log of recentLogs) {
      if (log.mood === 'stressed' || log.mood === 'sad') {
        consecutiveNegativeDays++
      } else {
        break
      }
    }
  }

  // Run risk engine
  const result = calculateRisk({
    mood,
    sleepHours,
    screenTimeHours,
    socialLevel,
    consecutiveNegativeDays,
  })

  // Upsert daily_logs with behavior fields + risk
  const { data, error } = await supabase
    .from('daily_logs')
    .upsert(
      {
        user_id: user.id,
        log_date: date,
        mood,
        sleep_hours: sleepHours,
        screen_time_hours: screenTimeHours,
        social_level: socialLevel,
        risk_score: result.score,
        risk_level: result.level,
      },
      { onConflict: 'user_id,log_date' }
    )
    .select()
    .single()

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  return NextResponse.json({ log: data, risk: result })
}
