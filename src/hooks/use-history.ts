import { useState, useEffect } from 'react'
import { DailyLog } from '@/types'
import { createClient } from '@/lib/supabase/client'

export function useHistory() {
  const [logs, setLogs] = useState<DailyLog[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const supabase = createClient()
    
    async function getHistory() {
      const { data: { user } } = await supabase.auth.getUser()
      if (user) {
        const { data } = await supabase
          .from('daily_logs')
          .select('*')
          .eq('user_id', user.id)
          .order('log_date', { ascending: false })
          .limit(30)
        setLogs(data || [])
      }
      setLoading(false)
    }
    
    getHistory()
  }, [])

  return { logs, loading }
}
