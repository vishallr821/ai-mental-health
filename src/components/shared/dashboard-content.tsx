"use client"

import Link from "next/link"
import { format, subDays } from "date-fns"
import {
  ArrowRight,
  ClipboardCheck,
  History,
  FileText,
  Flame,
} from "lucide-react"
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
} from "recharts"

import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import { RiskScoreDial } from "@/components/risk/risk-score-dial"
import { cn } from "@/lib/utils"
import type { DailyLog } from "@/types"

/* ── Constants ── */

const MOOD_META: Record<string, { emoji: string; dot: string; value: number }> = {
  happy: { emoji: "😊", dot: "bg-green-400", value: 4 },
  neutral: { emoji: "😐", dot: "bg-amber-400", value: 3 },
  stressed: { emoji: "😰", dot: "bg-orange-400", value: 2 },
  sad: { emoji: "😔", dot: "bg-red-400", value: 1 },
}

const RISK_COLORS: Record<string, string> = {
  low: "bg-green-100 text-green-700",
  moderate: "bg-amber-100 text-amber-700",
  high: "bg-red-100 text-red-700",
}

const MOOD_EMOJI_MAP: Record<number, string> = {
  1: "😔",
  2: "😰",
  3: "😐",
  4: "😊",
}

/* ── Helpers ── */

function getGreeting(): string {
  const h = new Date().getHours()
  if (h < 12) return "Good morning"
  if (h < 17) return "Good afternoon"
  return "Good evening"
}

/* ── Types ── */

interface Props {
  userName: string
  dayNumber: number
  todayLog: DailyLog | null
  last7Logs: DailyLog[]
  streakDays: number
}

/* ── Component ── */

export function DashboardContent({
  userName,
  dayNumber,
  todayLog,
  last7Logs,
  streakDays,
}: Props) {
  const checkedIn = !!todayLog

  // Build 7-day array (fill missing days)
  const days = Array.from({ length: 7 }, (_, i) => {
    const date = format(subDays(new Date(), 6 - i), "yyyy-MM-dd")
    const log = last7Logs.find((l) => l.log_date === date)
    return { date, mood: log?.mood ?? null }
  })

  // Chart data
  const chartData = days.map(({ date, mood }) => ({
    day: format(new Date(date + "T00:00:00"), "EEE"),
    value: mood ? MOOD_META[mood]?.value ?? 0 : null,
  }))

  return (
    <div className="space-y-5 max-w-5xl mx-auto">
      {/* ── Row 1: Greeting + CTA ── */}
      <Card className="shadow-sm border-0 bg-gradient-to-r from-primary/5 to-primary/10">
        <CardContent className="flex flex-col sm:flex-row items-start sm:items-center gap-4 py-5">
          <div className="flex-1">
            <h1 className="text-2xl sm:text-3xl font-bold tracking-tight">
              {getGreeting()}, {userName || "there"} 👋
            </h1>
            <p className="text-sm text-muted-foreground mt-1">
              {format(new Date(), "EEEE, MMMM d yyyy")} — Day {dayNumber} of your journey
            </p>
          </div>
          {checkedIn ? (
            <Badge variant="outline" className="gap-1.5 text-green-700 border-green-300 bg-green-50 px-3 py-1.5">
              ✓ You&apos;ve checked in today
            </Badge>
          ) : (
            <Link href="/checkin">
              <Button className="animate-pulse-green gap-2">
                Check In Now <ArrowRight className="h-4 w-4" />
              </Button>
            </Link>
          )}
        </CardContent>
      </Card>

      {/* ── Row 2: Risk + Streak ── */}
      <div className="grid gap-4 grid-cols-1 md:grid-cols-2">
        {/* Card A — Today's Risk */}
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm font-medium text-muted-foreground">Today&apos;s Risk</CardTitle>
          </CardHeader>
          <CardContent>
            {checkedIn && todayLog.risk_score != null && todayLog.risk_level ? (
              <div className="flex items-center gap-5">
                <RiskScoreDial
                  score={todayLog.risk_score}
                  level={todayLog.risk_level as "low" | "moderate" | "high"}
                  size={80}
                />
                <div className="flex-1 min-w-0">
                  <Badge className={cn("text-xs mb-1", RISK_COLORS[todayLog.risk_level])}>
                    {todayLog.risk_level}
                  </Badge>
                  <p className="text-xs text-muted-foreground">
                    Score: {todayLog.risk_score} / 100
                  </p>
                  <Link
                    href="/risk"
                    className="inline-flex items-center text-xs font-medium text-primary hover:underline mt-2"
                  >
                    View details <ArrowRight className="ml-1 h-3 w-3" />
                  </Link>
                </div>
              </div>
            ) : (
              <div className="flex flex-col items-center justify-center py-4 text-center">
                <span className="text-3xl mb-2">🎯</span>
                <p className="text-sm text-muted-foreground">Check in to see your risk score</p>
              </div>
            )}
          </CardContent>
        </Card>

        {/* Card B — Streak */}
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-sm font-medium text-muted-foreground">Check-in Streak</CardTitle>
          </CardHeader>
          <CardContent>
            <div className="flex items-center gap-4 mb-4">
              <Flame className="h-8 w-8 text-orange-500" />
              <div>
                <p className="text-3xl font-bold tabular-nums">{streakDays}</p>
                <p className="text-xs text-muted-foreground">day streak</p>
              </div>
            </div>
            <div className="flex items-center justify-between gap-1.5">
              {days.map(({ date, mood }) => {
                const dayLabel = format(new Date(date + "T00:00:00"), "EEE")[0]
                return (
                  <div key={date} className="flex flex-col items-center gap-1">
                    <div
                      className={cn(
                        "h-3.5 w-3.5 rounded-full",
                        mood ? MOOD_META[mood]?.dot || "bg-green-400" : "bg-gray-200"
                      )}
                    />
                    <span className="text-[9px] text-muted-foreground">{dayLabel}</span>
                  </div>
                )
              })}
            </div>
          </CardContent>
        </Card>
      </div>

      {/* ── Row 3: Mood Trend Mini Chart ── */}
      <Card>
        <CardHeader className="pb-1">
          <CardTitle className="text-sm font-medium text-muted-foreground">
            Your mood this week
          </CardTitle>
        </CardHeader>
        <CardContent>
          {last7Logs.length > 0 ? (
            <ResponsiveContainer width="100%" height={140}>
              <LineChart data={chartData}>
                <XAxis
                  dataKey="day"
                  tick={{ fontSize: 11 }}
                  axisLine={false}
                  tickLine={false}
                />
                <YAxis
                  domain={[1, 4]}
                  ticks={[1, 2, 3, 4]}
                  tickFormatter={(v: number) => MOOD_EMOJI_MAP[v] || ""}
                  tick={{ fontSize: 14 }}
                  axisLine={false}
                  tickLine={false}
                  width={28}
                />
                <Tooltip
                  formatter={(v) => [MOOD_EMOJI_MAP[Number(v)] || v, "Mood"]}
                  contentStyle={{ borderRadius: 8, fontSize: 12 }}
                />
                <Line
                  type="monotone"
                  dataKey="value"
                  stroke="#6C63FF"
                  strokeWidth={2.5}
                  dot={{ fill: "#6C63FF", r: 4 }}
                  connectNulls
                />
              </LineChart>
            </ResponsiveContainer>
          ) : (
            <div className="flex flex-col items-center justify-center py-8 text-center">
              <span className="text-3xl mb-2">📊</span>
              <p className="text-sm text-muted-foreground">Start checking in to see your mood trend</p>
            </div>
          )}
        </CardContent>
      </Card>

      {/* ── Row 4: Today's Suggestions Preview ── */}
      <div>
        <div className="flex items-center justify-between mb-3">
          <h2 className="text-sm font-medium text-muted-foreground">Today&apos;s Suggestions</h2>
          <Link
            href="/wellness"
            className="inline-flex items-center text-xs font-medium text-primary hover:underline"
          >
            View all <ArrowRight className="ml-1 h-3 w-3" />
          </Link>
        </div>
        <div className="grid gap-3 grid-cols-1 sm:grid-cols-2">
          <Card className="hover:shadow-md transition-shadow cursor-pointer">
            <CardContent className="flex items-start gap-3 py-4">
              <span className="text-2xl">🌙</span>
              <div>
                <p className="text-sm font-medium">Try the 4-7-8 breathing technique</p>
                <p className="text-xs text-muted-foreground mt-0.5">5 min · Easy</p>
              </div>
            </CardContent>
          </Card>
          <Card className="hover:shadow-md transition-shadow cursor-pointer">
            <CardContent className="flex items-start gap-3 py-4">
              <span className="text-2xl">🙏</span>
              <div>
                <p className="text-sm font-medium">Write 3 things you&apos;re grateful for</p>
                <p className="text-xs text-muted-foreground mt-0.5">5 min · Easy</p>
              </div>
            </CardContent>
          </Card>
        </div>
      </div>

      {/* ── Row 5: Quick Actions ── */}
      <div className="grid gap-3 grid-cols-1 sm:grid-cols-3">
        <Link href="/checkin" className="block">
          <Button variant="outline" className="w-full justify-start gap-2 h-12">
            <ClipboardCheck className="h-4 w-4 text-primary" />
            Daily Check-in
          </Button>
        </Link>
        <Link href="/history" className="block">
          <Button variant="outline" className="w-full justify-start gap-2 h-12">
            <History className="h-4 w-4 text-primary" />
            View History
          </Button>
        </Link>
        <Link href="/report" className="block">
          <Button variant="outline" className="w-full justify-start gap-2 h-12">
            <FileText className="h-4 w-4 text-primary" />
            Download Report
          </Button>
        </Link>
      </div>
    </div>
  )
}
