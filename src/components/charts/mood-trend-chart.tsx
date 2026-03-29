"use client"

import {
  LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer, CartesianGrid,
} from "recharts"
import { format, parseISO } from "date-fns"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import type { DailyLog } from "@/types"

const MOOD_SCORE: Record<string, number> = {
  happy: 4, neutral: 3, stressed: 2, sad: 1,
}

const MOOD_EMOJI: Record<number, string> = {
  1: "😔", 2: "😰", 3: "😐", 4: "😊",
}

const MOOD_DOT_COLOR: Record<string, string> = {
  happy: "#22c55e", neutral: "#f59e0b", stressed: "#f97316", sad: "#ef4444",
}

interface Props {
  logs: DailyLog[]
}

function CustomDot(props: { cx?: number; cy?: number; payload?: { mood: string } }) {
  const { cx, cy, payload } = props
  if (cx == null || cy == null || !payload) return null
  const color = MOOD_DOT_COLOR[payload.mood] ?? "#94a3b8"
  return <circle cx={cx} cy={cy} r={5} fill={color} stroke="#fff" strokeWidth={2} />
}

function CustomTooltip({ active, payload }: { active?: boolean; payload?: Array<{ payload: { fullDate: string; mood: string } }> }) {
  if (!active || !payload?.[0]) return null
  const data = payload[0].payload
  const emoji = MOOD_EMOJI[MOOD_SCORE[data.mood]] ?? ""
  return (
    <div className="rounded-lg border bg-white px-3 py-2 shadow-sm text-sm">
      <p className="font-medium">{data.fullDate}</p>
      <p className="text-muted-foreground capitalize">{emoji} {data.mood}</p>
    </div>
  )
}

export function MoodTrendChart({ logs }: Props) {
  const data = logs.map((l) => ({
    date: format(parseISO(l.log_date), "EEE"),
    fullDate: format(parseISO(l.log_date), "EEEE, MMM d"),
    score: MOOD_SCORE[l.mood] ?? 3,
    mood: l.mood,
  }))

  return (
    <Card>
      <CardHeader className="pb-2">
        <CardTitle className="text-base">Mood over time</CardTitle>
      </CardHeader>
      <CardContent>
        {data.length === 0 ? (
          <p className="text-center text-muted-foreground py-10 text-sm">No data yet — start checking in!</p>
        ) : (
          <ResponsiveContainer width="100%" height={220}>
            <LineChart data={data} margin={{ top: 5, right: 10, bottom: 5, left: 10 }}>
              <CartesianGrid strokeDasharray="3 3" vertical={false} />
              <XAxis dataKey="date" fontSize={12} tickLine={false} />
              <YAxis
                domain={[1, 4]}
                ticks={[1, 2, 3, 4]}
                tickFormatter={(v: number) => MOOD_EMOJI[v] ?? ""}
                fontSize={14}
                width={30}
                tickLine={false}
              />
              <Tooltip content={<CustomTooltip />} />
              <Line
                type="monotone"
                dataKey="score"
                stroke="#6C63FF"
                strokeWidth={2}
                dot={<CustomDot />}
                activeDot={{ r: 7 }}
              />
            </LineChart>
          </ResponsiveContainer>
        )}
      </CardContent>
    </Card>
  )
}
