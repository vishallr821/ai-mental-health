"use client"

import { format, subDays, parseISO } from "date-fns"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { cn } from "@/lib/utils"
import type { DailyLog } from "@/types"

const MOOD_EMOJI: Record<string, string> = {
  happy: "😊", neutral: "😐", stressed: "😰", sad: "😔",
}

const RISK_DOT: Record<string, string> = {
  low: "bg-green-400",
  moderate: "bg-amber-400",
  high: "bg-red-400",
}

interface Props {
  logs: DailyLog[]
}

export function RiskTimeline({ logs }: Props) {
  // Build 14-day timeline
  const days = Array.from({ length: 14 }, (_, i) => {
    const d = subDays(new Date(), 13 - i)
    const dateStr = format(d, "yyyy-MM-dd")
    const log = logs.find((l) => l.log_date === dateStr)
    return {
      date: dateStr,
      dayLabel: format(d, "EEE"),
      dateLabel: format(d, "d"),
      mood: log?.mood ?? null,
      riskLevel: log?.risk_level ?? null,
    }
  })

  return (
    <Card>
      <CardHeader className="pb-2">
        <CardTitle className="text-base">Risk timeline (14 days)</CardTitle>
      </CardHeader>
      <CardContent className="pb-3">
        <div className="flex gap-2 overflow-x-auto pb-2 scrollbar-hide" style={{ scrollbarWidth: "none" }}>
          {days.map(({ date, dayLabel, dateLabel, mood, riskLevel }) => (
            <div
              key={date}
              className="flex flex-col items-center gap-1.5 shrink-0"
              style={{ width: 48 }}
            >
              <span className="text-[10px] text-muted-foreground">{dayLabel} {dateLabel}</span>
              <div
                className={cn(
                  "h-5 w-5 rounded-full",
                  riskLevel ? RISK_DOT[riskLevel] : "bg-gray-200"
                )}
              />
              <span className="text-sm">{mood ? MOOD_EMOJI[mood] : "—"}</span>
            </div>
          ))}
        </div>
      </CardContent>
    </Card>
  )
}
