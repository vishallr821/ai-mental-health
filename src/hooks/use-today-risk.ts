import { useState, useEffect, useCallback } from "react"
import { format } from "date-fns"
import type { RiskResult } from "@/lib/risk-engine/calculator"

interface UseTodayRiskReturn {
  riskResult: (RiskResult & { log_date?: string }) | null
  isLoading: boolean
}

export function useTodayRisk(): UseTodayRiskReturn {
  const [riskResult, setRiskResult] = useState<(RiskResult & { log_date?: string }) | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  const fetchRisk = useCallback(async () => {
    setIsLoading(true)
    try {
      const today = format(new Date(), "yyyy-MM-dd")
      const res = await fetch(`/api/risk?date=${today}`)
      if (!res.ok) throw new Error("Failed to fetch risk")
      const data = await res.json()
      setRiskResult(data.risk ?? null)
    } catch {
      setRiskResult(null)
    } finally {
      setIsLoading(false)
    }
  }, [])

  useEffect(() => {
    fetchRisk()
  }, [fetchRisk])

  return { riskResult, isLoading }
}
