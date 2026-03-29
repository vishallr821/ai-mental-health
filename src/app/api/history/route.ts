import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'
import { format, subDays } from 'date-fns'

export async function GET(request: Request) {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  const { searchParams } = new URL(request.url)
  const period = searchParams.get('period') ?? 'week'

  const today = format(new Date(), 'yyyy-MM-dd')
  let startDate: string

  switch (period) {
    case 'month':
      startDate = format(subDays(new Date(), 29), 'yyyy-MM-dd')
      break
    case 'all':
      startDate = '2000-01-01'
      break
    default:
      startDate = format(subDays(new Date(), 6), 'yyyy-MM-dd')
  }

  const { data: logs, error } = await supabase
    .from('daily_logs')
    .select('*')
    .eq('user_id', user.id)
    .gte('log_date', startDate)
    .lte('log_date', today)
    .order('log_date', { ascending: true })

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  return NextResponse.json({ logs: logs ?? [] })
}
