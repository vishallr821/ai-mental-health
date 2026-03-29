"use client"

import { useEffect, useState } from "react"
import { cn } from "@/lib/utils"
import { Badge } from "@/components/ui/badge"

const CIRCUMFERENCE = 2 * Math.PI * 45 // ~283

const LEVEL_CONFIG = {
  low: { stroke: "#22c55e", badge: "bg-green-100 text-green-700", label: "Low Risk" },
  moderate: { stroke: "#f59e0b", badge: "bg-amber-100 text-amber-700", label: "Moderate Risk" },
  high: { stroke: "#ef4444", badge: "bg-red-100 text-red-700", label: "High Risk" },
}

interface Props {
  score: number
  level: "low" | "moderate" | "high"
  size?: number // width/height in px, default 200
}

export function RiskScoreDial({ score, level, size = 200 }: Props) {
  const [displayScore, setDisplayScore] = useState(0)
  const [offset, setOffset] = useState(CIRCUMFERENCE)

  const config = LEVEL_CONFIG[level]
  const targetOffset = CIRCUMFERENCE - (Math.min(score, 100) / 100) * CIRCUMFERENCE

  // Animate arc
  useEffect(() => {
    const timer = setTimeout(() => setOffset(targetOffset), 50)
    return () => clearTimeout(timer)
  }, [targetOffset])

  // Count-up animation
  useEffect(() => {
    if (score === 0) return
    let current = 0
    const step = Math.max(1, Math.ceil(score / 30))
    const interval = setInterval(() => {
      current += step
      if (current >= score) {
        current = score
        clearInterval(interval)
      }
      setDisplayScore(current)
    }, 40)
    return () => clearInterval(interval)
  }, [score])

  return (
    <div className="flex flex-col items-center gap-3">
      <svg width={size} height={size} viewBox="0 0 100 100">
        {/* Background circle */}
        <circle
          cx="50" cy="50" r="45"
          fill="none"
          stroke="#e5e7eb"
          strokeWidth="8"
          strokeLinecap="round"
        />
        {/* Animated arc */}
        <circle
          cx="50" cy="50" r="45"
          fill="none"
          stroke={config.stroke}
          strokeWidth="8"
          strokeLinecap="round"
          strokeDasharray={CIRCUMFERENCE}
          strokeDashoffset={offset}
          transform="rotate(-90 50 50)"
          style={{ transition: "stroke-dashoffset 1.2s ease-out" }}
        />
        {/* Score text */}
        <text
          x="50" y="46"
          textAnchor="middle"
          dominantBaseline="middle"
          className="fill-foreground"
          fontSize="22"
          fontWeight="700"
        >
          {displayScore}
        </text>
        <text
          x="50" y="60"
          textAnchor="middle"
          dominantBaseline="middle"
          className="fill-muted-foreground"
          fontSize="8"
        >
          / 100
        </text>
      </svg>
      <Badge className={cn("text-xs", config.badge)}>{config.label}</Badge>
    </div>
  )
}
