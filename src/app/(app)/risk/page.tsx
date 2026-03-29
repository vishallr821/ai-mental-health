"use client"

import { useState, useEffect } from "react"
import { format } from "date-fns"
import Link from "next/link"
import { useRouter } from "next/navigation"
import { ArrowRight } from "lucide-react"
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Cell,
} from "recharts"

import { RiskScoreDial } from "@/components/risk/risk-score-dial"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { cn } from "@/lib/utils"
import type { RiskResult } from "@/lib/risk-engine/calculator"

const FACTOR_META: Record<string, { label: string; color: string }> = {
  sleep: { label: "Sleep", color: "#3b82f6" },
  mood: { label: "Mood", color: "#a855f7" },
  social: { label: "Social", color: "#14b8a6" },
  screen: { label: "Screen Time", color: "#f97316" },
  streak: { label: "Negative Streak", color: "#6366f1" },
}

const ALERT_STYLES: Record<string, { border: string; icon: string; text: string }> = {
  low: { border: "border-l-green-500", icon: "✅", text: "text-green-700" },
  moderate: { border: "border-l-amber-500", icon: "⚠️", text: "text-amber-700" },
  high: { border: "border-l-red-500", icon: "🚨", text: "text-red-700" },
}

export default function RiskPage() {
  const router = useRouter()
  const [risk, setRisk] = useState<RiskResult | null>(null)
  const [loading, setLoading] = useState(true)
  const [visible, setVisible] = useState(false)

  useEffect(() => {
    async function fetchRisk() {
      try {
        const today = format(new Date(), "yyyy-MM-dd")
        const res = await fetch(`/api/risk?date=${today}`)
        if (res.ok) {
          const data = await res.json()
          setRisk(data.risk)
        }
      } finally {
        setLoading(false)
        setTimeout(() => setVisible(true), 50)
      }
    }
    fetchRisk()
  }, [])

  if (loading) {
    return (
      <div className="max-w-lg mx-auto space-y-6 py-4">
        <div className="h-8 w-48 mx-auto rounded bg-gray-200 animate-pulse" />
        <div className="h-52 rounded-xl bg-gray-200 animate-pulse" />
        <div className="h-40 rounded-xl bg-gray-200 animate-pulse" />
        <div className="h-24 rounded-xl bg-gray-200 animate-pulse" />
      </div>
    )
  }

  if (!risk) {
    return (
      <div className="max-w-lg mx-auto text-center py-16 space-y-4">
        <p className="text-muted-foreground">No risk data for today. Complete your check-in first.</p>
        <Button onClick={() => router.push("/checkin")}>Go to Check-in</Button>
      </div>
    )
  }

  const chartData = Object.entries(risk.contributingFactors)
    .filter(([, val]) => val > 0)
    .map(([key, val]) => ({
      name: FACTOR_META[key]?.label ?? key,
      value: val,
      color: FACTOR_META[key]?.color ?? "#94a3b8",
    }))

  const alertStyle = ALERT_STYLES[risk.level]

  return (
    <div
      className={cn(
        "max-w-lg mx-auto space-y-6 py-4 transition-opacity duration-500",
        visible ? "opacity-100" : "opacity-0"
      )}
    >
      <h1 className="text-2xl font-bold text-center">Your Risk Assessment</h1>

      {/* Section 1: Dial */}
      <Card className="shadow-md">
        <CardContent className="flex justify-center py-8">
          <RiskScoreDial score={risk.score} level={risk.level} size={200} />
        </CardContent>
      </Card>

      {/* Section 2: Contributing Factors */}
      {chartData.length > 0 && (
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-base">What contributed to this score?</CardTitle>
          </CardHeader>
          <CardContent>
            <ResponsiveContainer width="100%" height={chartData.length * 48 + 20}>
              <BarChart data={chartData} layout="vertical" margin={{ left: 10, right: 20, top: 5, bottom: 5 }}>
                <CartesianGrid strokeDasharray="3 3" horizontal={false} />
                <XAxis type="number" domain={[0, 30]} tickCount={4} fontSize={12} />
                <YAxis type="category" dataKey="name" width={100} fontSize={12} />
                <Tooltip />
                <Bar dataKey="value" radius={[0, 4, 4, 0]} barSize={18}>
                  {chartData.map((entry, i) => (
                    <Cell key={i} fill={entry.color} />
                  ))}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          </CardContent>
        </Card>
      )}

      {/* Section 3: Alert Message */}
      <Card className={cn("border-l-4", alertStyle.border)}>
        <CardContent className="flex items-start gap-3 py-4">
          <span className="text-xl">{alertStyle.icon}</span>
          <p className={cn("text-sm font-medium", alertStyle.text)}>{risk.alertMessage}</p>
        </CardContent>
      </Card>

      {/* Section 4: Top 2 suggestions */}
      {risk.suggestions.length > 0 && (
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="text-base">Suggestions for you</CardTitle>
          </CardHeader>
          <CardContent className="space-y-3">
            {risk.suggestions.slice(0, 2).map((s, i) => (
              <div key={i} className="flex items-start gap-3 text-sm">
                <span className="text-base">💡</span>
                <p>{s}</p>
              </div>
            ))}
            <Link
              href="/wellness"
              className="inline-flex items-center text-sm font-medium text-primary hover:underline"
            >
              View all suggestions <ArrowRight className="ml-1 h-3.5 w-3.5" />
            </Link>
          </CardContent>
        </Card>
      )}

      {/* Bottom actions */}
      <div className="flex gap-3">
        <Button className="flex-1" onClick={() => router.push("/dashboard")}>
          Save &amp; Go to Dashboard
        </Button>
        <Link
          href="/history"
          className="flex-1 inline-flex items-center justify-center rounded-md border border-input bg-background px-4 py-2.5 text-sm font-medium hover:bg-accent"
        >
          View Full History
        </Link>
      </div>
    </div>
  )
}
