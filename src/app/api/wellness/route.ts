import { NextResponse } from 'next/server'
import { createClient } from '@/lib/supabase/server'

export async function GET(request: Request) {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  const { searchParams } = new URL(request.url)
  const date = searchParams.get('date')

  if (!date) {
    return NextResponse.json({ error: 'date query param required' }, { status: 400 })
  }

  const { data, error } = await supabase
    .from('wellness_completions')
    .select('suggestion_id')
    .eq('user_id', user.id)
    .eq('log_date', date)

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  const completedIds = (data ?? []).map((r: { suggestion_id: string }) => r.suggestion_id)
  return NextResponse.json({ completedIds })
}

export async function POST(request: Request) {
  const supabase = await createClient()
  const { data: { user } } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 })
  }

  const body = await request.json()
  const { suggestionId, date } = body

  if (!suggestionId || !date) {
    return NextResponse.json({ error: 'suggestionId and date are required' }, { status: 400 })
  }

  const { error } = await supabase
    .from('wellness_completions')
    .insert({
      user_id: user.id,
      log_date: date,
      suggestion_id: suggestionId,
    })

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 })
  }

  return NextResponse.json({ success: true })
}
