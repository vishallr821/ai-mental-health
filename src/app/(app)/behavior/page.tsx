"use client"

import { useEffect } from "react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { Loader2, ArrowRight, Moon, Monitor, Users } from "lucide-react"
import { useState } from "react"

import { useCheckinStore } from "@/stores/checkin.store"
import { Button } from "@/components/ui/button"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Slider } from "@/components/ui/slider"
import { cn } from "@/lib/utils"

const SOCIAL_OPTIONS = [
  { label: "None", value: 0 },
  { label: "Very Low", value: 2 },
  { label: "Low", value: 4 },
  { label: "Moderate", value: 7 },
  { label: "High", value: 10 },
]

function sleepLabel(h: number) {
  if (h < 6) return { text: "Sleep deprived ⚠️", color: "text-red-600" }
  if (h < 7) return { text: "Slightly low", color: "text-orange-500" }
  if (h <= 9) return { text: "Healthy range ✓", color: "text-green-600" }
  return { text: "Oversleeping", color: "text-blue-500" }
}

function sleepBarColor(h: number) {
  if (h < 6) return "bg-red-500"
  if (h < 7) return "bg-orange-400"
  if (h <= 9) return "bg-green-500"
  return "bg-blue-400"
}

function screenLabel(h: number) {
  if (h <= 4) return { text: "Minimal", color: "text-green-600" }
  if (h <= 8) return { text: "Moderate", color: "text-amber-500" }
  return { text: "High — consider a break", color: "text-red-600" }
}

export default function BehaviorPage() {
  const router = useRouter()
  const { selectedMood, sleepHours, screenTimeHours, socialLevel, setSleep, setScreenTime, setSocialLevel } = useCheckinStore()
  const [isSaving, setIsSaving] = useState(false)

  // Redirect if no mood selected
  useEffect(() => {
    if (!selectedMood) {
      router.replace("/checkin")
    }
  }, [selectedMood, router])

  if (!selectedMood) return null

  const sleepInfo = sleepLabel(sleepHours)
  const screenInfo = screenLabel(screenTimeHours)

  async function handleAnalyze() {
    setIsSaving(true)
    try {
      const today = new Date().toISOString().split("T")[0]
      const res = await fetch("/api/behavior", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          sleepHours,
          screenTimeHours,
          socialLevel,
          date: today,
        }),
      })

      if (!res.ok) {
        const err = await res.json()
        throw new Error(err.error || "Failed to save behavior data")
      }

      const { risk } = await res.json()

      // Risk-level-based toast
      if (risk?.level === "high") {
        toast.error("High stress detected. Your wellbeing matters. 🚨", { duration: 8000 })
      } else if (risk?.level === "moderate") {
        toast.warning("Consider taking a break today. ⚠️")
      } else {
        toast.success("You're doing well today! Keep it up.")
      }

      router.push("/risk")
    } catch (err: unknown) {
      toast.error(err instanceof Error ? err.message : "Something went wrong")
    } finally {
      setIsSaving(false)
    }
  }

  return (
    <div className="max-w-lg mx-auto space-y-6 py-4">
      <div className="text-center space-y-1">
        <h1 className="text-2xl font-bold">Today&apos;s Activity Log</h1>
        <p className="text-sm text-muted-foreground">Step 2 of 2 — Behavior &amp; Sleep</p>
      </div>

      {/* Card 1: Sleep */}
      <Card>
        <CardHeader className="pb-3">
          <CardTitle className="text-base flex items-center gap-2">
            <Moon className="h-4 w-4" /> How long did you sleep last night?
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="text-center">
            <span className={cn("text-3xl font-bold tabular-nums", sleepInfo.color)}>
              {sleepHours}
            </span>
            <span className={cn("text-lg ml-1", sleepInfo.color)}>hours</span>
            <p className={cn("text-sm mt-1", sleepInfo.color)}>{sleepInfo.text}</p>
          </div>
          <Slider
            min={0}
            max={12}
            step={0.5}
            value={[sleepHours]}
            onValueChange={(val) => setSleep(Array.isArray(val) ? val[0] : val)}
          />
          <div className="h-1.5 rounded-full bg-gray-100 overflow-hidden">
            <div
              className={cn("h-full rounded-full transition-all", sleepBarColor(sleepHours))}
              style={{ width: `${(sleepHours / 12) * 100}%` }}
            />
          </div>
        </CardContent>
      </Card>

      {/* Card 2: Screen time */}
      <Card>
        <CardHeader className="pb-3">
          <CardTitle className="text-base flex items-center gap-2">
            <Monitor className="h-4 w-4" /> Total screen time today?
          </CardTitle>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="text-center">
            <span className={cn("text-3xl font-bold tabular-nums", screenInfo.color)}>
              {screenTimeHours}
            </span>
            <span className={cn("text-lg ml-1", screenInfo.color)}>hours</span>
            <p className={cn("text-sm mt-1", screenInfo.color)}>{screenInfo.text}</p>
          </div>
          <Slider
            min={0}
            max={16}
            step={0.5}
            value={[screenTimeHours]}
            onValueChange={(val) => setScreenTime(Array.isArray(val) ? val[0] : val)}
          />
        </CardContent>
      </Card>

      {/* Card 3: Social */}
      <Card>
        <CardHeader className="pb-3">
          <CardTitle className="text-base flex items-center gap-2">
            <Users className="h-4 w-4" /> How much did you interact with others today?
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="flex gap-2">
            {SOCIAL_OPTIONS.map(({ label, value }) => (
              <button
                key={value}
                type="button"
                onClick={() => setSocialLevel(value)}
                className={cn(
                  "flex-1 rounded-lg border px-2 py-2.5 text-xs font-medium transition-colors",
                  socialLevel === value
                    ? "bg-primary text-primary-foreground border-primary"
                    : "bg-white text-muted-foreground border-gray-200 hover:bg-gray-50"
                )}
              >
                {label}
              </button>
            ))}
          </div>
        </CardContent>
      </Card>

      {/* Submit */}
      <Button
        className="w-full"
        size="lg"
        onClick={handleAnalyze}
        disabled={isSaving}
      >
        {isSaving && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
        Analyze My Wellbeing <ArrowRight className="ml-2 h-4 w-4" />
      </Button>
    </div>
  )
}
