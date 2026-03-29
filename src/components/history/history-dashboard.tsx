"use client"

import { useState } from "react"
import { Flame, Moon, Brain, ShieldCheck } from "lucide-react"
import { Card, CardContent } from "@/components/ui/card"
import { Tabs, TabsList, TabsTrigger, TabsContent } from "@/components/ui/tabs"
import { MoodTrendChart } from "@/components/charts/mood-trend-chart"
import { SleepChart } from "@/components/charts/sleep-chart"
import { RiskTimeline } from "@/components/history/risk-timeline"
import type { DailyLog } from "@/types"

const MOOD_EMOJI: Record<string, string> = {
  happy: "😊", neutral: "😐", stressed: "😰", sad: "😔",
}

interface Stats {
  avgSleep: number
  dominantMood: string | null
  streakDays: number
  lowRiskPercent: number
  lowRiskCount: number
  totalDays: number
}

interface Props {
  weekLogs: DailyLog[]
  monthLogs: DailyLog[]
  stats: Stats
}

export function HistoryDashboard({ weekLogs, monthLogs, stats }: Props) {
  const [period, setPeriod] = useState<"week" | "month">("week")
  const activeLogs = period === "week" ? weekLogs : monthLogs

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold">History & Progress</h1>
        <p className="text-muted-foreground">Track your mental wellbeing over time.</p>
      </div>

      {/* Summary stats row */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        <Card>
          <CardContent className="py-4 text-center">
            <Moon className="h-5 w-5 mx-auto text-blue-500 mb-1" />
            <p className="text-2xl font-bold tabular-nums">{stats.avgSleep} hrs</p>
            <p className="text-xs text-muted-foreground">Avg sleep this week</p>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="py-4 text-center">
            <Brain className="h-5 w-5 mx-auto text-purple-500 mb-1" />
            <p className="text-2xl">
              {stats.dominantMood ? MOOD_EMOJI[stats.dominantMood] : "—"}
            </p>
            <p className="text-xs text-muted-foreground capitalize">
              {stats.dominantMood ? `Most felt: ${stats.dominantMood}` : "No data"}
            </p>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="py-4 text-center">
            <Flame className="h-5 w-5 mx-auto text-orange-500 mb-1" />
            <p className="text-2xl font-bold">🔥 {stats.streakDays}</p>
            <p className="text-xs text-muted-foreground">
              {stats.streakDays > 0 ? "day streak — keep it up!" : "Start your streak!"}
            </p>
          </CardContent>
        </Card>
        <Card>
          <CardContent className="py-4 text-center">
            <ShieldCheck className="h-5 w-5 mx-auto text-green-500 mb-1" />
            <p className="text-2xl font-bold tabular-nums">{stats.lowRiskPercent}%</p>
            <p className="text-xs text-muted-foreground">
              Low risk ({stats.lowRiskCount} of {stats.totalDays} days)
            </p>
          </CardContent>
        </Card>
      </div>

      {/* Period tabs */}
      <Tabs value={period} onValueChange={(v) => setPeriod(v as "week" | "month")}>
        <TabsList>
          <TabsTrigger value="week">Week</TabsTrigger>
          <TabsTrigger value="month">Month</TabsTrigger>
        </TabsList>

        <TabsContent value={period} className="mt-4 space-y-6">
          <MoodTrendChart logs={activeLogs} />
          <SleepChart logs={activeLogs} />
        </TabsContent>
      </Tabs>

      {/* Risk timeline — always show 14 days */}
      <RiskTimeline logs={monthLogs} />
    </div>
  )
}
