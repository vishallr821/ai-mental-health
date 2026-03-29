"use client"

import { useState } from "react"
import { useRouter } from "next/navigation"
import { format } from "date-fns"
import { toast } from "sonner"
import { ArrowRight, CheckCircle2, Pencil, Loader2 } from "lucide-react"

import { useCheckinStore } from "@/stores/checkin.store"
import { Button } from "@/components/ui/button"
import { Card, CardContent } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { cn } from "@/lib/utils"
import type { DailyLog } from "@/types"

const MOODS = [
  { value: "happy", emoji: "😊", label: "Happy", selectedBg: "bg-green-50", selectedBorder: "border-green-500" },
  { value: "neutral", emoji: "😐", label: "Neutral", selectedBg: "bg-amber-50", selectedBorder: "border-amber-400" },
  { value: "stressed", emoji: "😰", label: "Stressed", selectedBg: "bg-orange-50", selectedBorder: "border-orange-500" },
  { value: "sad", emoji: "😔", label: "Sad", selectedBg: "bg-red-50", selectedBorder: "border-red-500" },
] as const

const RISK_COLORS: Record<string, string> = {
  low: "bg-green-100 text-green-700",
  moderate: "bg-amber-100 text-amber-700",
  high: "bg-red-100 text-red-700",
}

interface Props {
  existingLog: DailyLog | null
}

export function MoodCheckinForm({ existingLog }: Props) {
  const router = useRouter()
  const { selectedMood, notes, setMood, setNotes } = useCheckinStore()
  const [editing, setEditing] = useState(false)
  const [isSaving, setIsSaving] = useState(false)

  const checkedIn = !!existingLog && !editing
  const todayFormatted = format(new Date(), "EEEE, MMMM d yyyy")

  // ── Already checked in state ──
  if (checkedIn) {
    const moodMeta = MOODS.find((m) => m.value === existingLog.mood)

    return (
      <div className="max-w-lg mx-auto space-y-6">
        <Card className="shadow-md">
          <CardContent className="flex flex-col items-center gap-4 py-8">
            <CheckCircle2 className="h-10 w-10 text-green-500" />
            <div className="text-center space-y-1">
              <p className="text-4xl">{moodMeta?.emoji}</p>
              <p className="text-lg font-semibold capitalize">{existingLog.mood}</p>
              <p className="text-sm text-muted-foreground">Checked in today ✓</p>
            </div>
            {existingLog.risk_level && (
              <Badge className={cn("text-xs", RISK_COLORS[existingLog.risk_level])}>
                Risk: {existingLog.risk_level}
              </Badge>
            )}
          </CardContent>
        </Card>

        <div className="flex gap-3">
          <Button variant="outline" className="flex-1" onClick={() => setEditing(true)}>
            <Pencil className="mr-2 h-4 w-4" /> Edit today&apos;s entry
          </Button>
          <Button className="flex-1" onClick={() => router.push("/dashboard")}>
            Go to Dashboard <ArrowRight className="ml-2 h-4 w-4" />
          </Button>
        </div>
      </div>
    )
  }

  // ── Check-in form ──
  const activeMood = selectedMood ?? existingLog?.mood ?? null
  const activeNotes = notes || existingLog?.notes || ""

  async function handleContinue() {
    if (!activeMood) return
    setIsSaving(true)

    try {
      const res = await fetch("/api/checkin", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          mood: activeMood,
          notes: activeNotes || null,
        }),
      })

      if (!res.ok) {
        const err = await res.json()
        throw new Error(err.error || "Failed to save check-in")
      }

      toast.success("Mood saved!")
      router.push("/behavior")
    } catch (err: unknown) {
      toast.error(err instanceof Error ? err.message : "Something went wrong")
    } finally {
      setIsSaving(false)
    }
  }

  return (
    <div className="max-w-lg mx-auto space-y-8">
      <div className="text-center space-y-1">
        <h1 className="text-2xl font-bold">How are you feeling today?</h1>
        <p className="text-muted-foreground">{todayFormatted}</p>
      </div>

      {/* Mood grid */}
      <div className="grid grid-cols-2 gap-4">
        {MOODS.map(({ value, emoji, label, selectedBg, selectedBorder }) => {
          const isSelected = activeMood === value
          return (
            <button
              key={value}
              type="button"
              onClick={() => setMood(value)}
              className={cn(
                "flex flex-col items-center gap-2 rounded-xl border-2 p-6 transition-all duration-200 cursor-pointer",
                isSelected
                  ? `${selectedBg} ${selectedBorder} shadow-md`
                  : "border-gray-200 bg-white hover:bg-gray-50"
              )}
            >
              <span
                className={cn(
                  "text-4xl transition-transform duration-200",
                  isSelected && "scale-110"
                )}
              >
                {emoji}
              </span>
              <span className="text-sm font-medium">{label}</span>
            </button>
          )
        })}
      </div>

      {/* Notes */}
      <div className="space-y-2">
        <label className="text-sm font-medium">
          Anything on your mind? <span className="text-muted-foreground">(optional)</span>
        </label>
        <textarea
          className="w-full rounded-lg border border-gray-200 bg-white px-4 py-3 text-sm placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/30 resize-none"
          rows={3}
          maxLength={300}
          placeholder="How was your day? Any specific stressors?"
          value={activeNotes}
          onChange={(e) => setNotes(e.target.value)}
        />
        <p className="text-xs text-muted-foreground text-right">
          {activeNotes.length} / 300
        </p>
      </div>

      {/* Continue */}
      <Button
        className="w-full"
        size="lg"
        disabled={!activeMood || isSaving}
        onClick={handleContinue}
      >
        {isSaving && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
        Continue to Activity Log <ArrowRight className="ml-2 h-4 w-4" />
      </Button>
    </div>
  )
}
