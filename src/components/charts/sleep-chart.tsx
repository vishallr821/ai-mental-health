"use client"

import {
  BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, CartesianGrid, Cell, ReferenceLine,
} from "recharts"
import { format, parseISO } from "date-fns"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import type { DailyLog } from "@/types"

function barColor(hours: number) {
  if (hours < 6) return "#ef4444"
  if (hours < 7) return "#f59e0b"
  if (hours <= 9) return "#22c55e"
  return "#3b82f6"
}

function CustomTooltip({ active, payload }: { active?: boolean; payload?: Array<{ payload: { fullDate: string; sleep_hours: number } }> }) {
  if (!active || !payload?.[0]) return null
  const data = payload[0].payload
  return (
    <div className="rounded-lg border bg-white px-3 py-2 shadow-sm text-sm">
      <p className="font-medium">{data.fullDate}</p>
      <p className="text-muted-foreground">{data.sleep_hours} hours of sleep</p>
    </div>
  )
}

interface Props {
  logs: DailyLog[]
}

export function SleepChart({ logs }: Props) {
  const data = logs.map((l) => ({
    date: format(parseISO(l.log_date), "EEE"),
    fullDate: format(parseISO(l.log_date), "EEEE, MMM d"),
    sleep_hours: l.sleep_hours,
  }))

  return (
    <Card>
      <CardHeader className="pb-2">
        <CardTitle className="text-base">Sleep patterns</CardTitle>
      </CardHeader>
      <CardContent>
        {data.length === 0 ? (
          <p className="text-center text-muted-foreground py-10 text-sm">No sleep data yet.</p>
        ) : (
          <ResponsiveContainer width="100%" height={220}>
            <BarChart data={data} margin={{ top: 5, right: 10, bottom: 5, left: 10 }}>
              <CartesianGrid strokeDasharray="3 3" vertical={false} />
              <XAxis dataKey="date" fontSize={12} tickLine={false} />
              <YAxis domain={[0, 12]} fontSize={12} width={30} tickLine={false} />
              <Tooltip content={<CustomTooltip />} />
              <ReferenceLine y={6} stroke="#f59e0b" strokeDasharray="4 4" label={{ value: "Min", position: "insideTopRight", fontSize: 10, fill: "#f59e0b" }} />
              <ReferenceLine y={9} stroke="#22c55e" strokeDasharray="4 4" label={{ value: "Ideal", position: "insideTopRight", fontSize: 10, fill: "#22c55e" }} />
              <Bar dataKey="sleep_hours" radius={[4, 4, 0, 0]} barSize={24}>
                {data.map((entry, i) => (
                  <Cell key={i} fill={barColor(entry.sleep_hours)} />
                ))}
              </Bar>
            </BarChart>
          </ResponsiveContainer>
        )}
      </CardContent>
    </Card>
  )
}
