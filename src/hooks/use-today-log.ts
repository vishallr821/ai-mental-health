import { useState, useEffect, useCallback } from 'react'
import { DailyLog } from '@/types'
import { format } from 'date-fns'

export function useTodayLog() {
  const [log, setLog] = useState<DailyLog | null>(null)
  const [isLoading, setIsLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const fetchLog = useCallback(async () => {
    setIsLoading(true)
    setError(null)
    try {
      const today = format(new Date(), 'yyyy-MM-dd')
      const res = await fetch(`/api/checkin?date=${today}`)
      if (!res.ok) {
        throw new Error('Failed to fetch today\'s log')
      }
      const data = await res.json()
      setLog(data.log ?? null)
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : 'Unknown error')
    } finally {
      setIsLoading(false)
    }
  }, [])

  useEffect(() => {
    fetchLog()
  }, [fetchLog])

  return { log, isLoading, error, refetch: fetchLog }
}
