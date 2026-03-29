"use client"

import { useState } from "react"
import { toast } from "sonner"
import { Check, Clock } from "lucide-react"
import { cn } from "@/lib/utils"
import type { WellnessSuggestion } from "@/types"

interface Props {
  suggestion: WellnessSuggestion
  completed: boolean
  date: string
  onComplete: (id: string) => void
}

export function SuggestionCard({ suggestion, completed, date, onComplete }: Props) {
  const [saving, setSaving] = useState(false)
  const [done, setDone] = useState(completed)

  async function handleComplete() {
    if (done) return
    setSaving(true)
    try {
      const res = await fetch("/api/wellness", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ suggestionId: suggestion.id, date }),
      })
      if (!res.ok) throw new Error("Failed")
      setDone(true)
      onComplete(suggestion.id)
      toast.success("Activity completed! 🎉")
    } catch {
      toast.error("Could not save completion")
    } finally {
      setSaving(false)
    }
  }

  return (
    <div
      className={cn(
        "relative rounded-xl border bg-white p-4 transition-all duration-300",
        done ? "opacity-60 bg-gray-50" : "hover:shadow-md"
      )}
    >
      <div className="flex items-start gap-4">
        {/* Icon */}
        <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-full bg-primary/10 text-2xl">
          {suggestion.icon}
        </div>

        {/* Content */}
        <div className="flex-1 min-w-0">
          <p className={cn("font-semibold text-sm", done && "line-through text-muted-foreground")}>
            {suggestion.title}
          </p>
          <p className="text-xs text-muted-foreground mt-1 line-clamp-2">
            {suggestion.description}
          </p>
        </div>

        {/* Duration + Check */}
        <div className="flex flex-col items-end gap-2 shrink-0">
          {suggestion.durationMinutes > 0 && (
            <span className="inline-flex items-center gap-1 rounded-full bg-muted px-2 py-0.5 text-[10px] font-medium text-muted-foreground">
              <Clock className="h-3 w-3" />
              {suggestion.durationMinutes} min
            </span>
          )}
          <button
            type="button"
            onClick={handleComplete}
            disabled={done || saving}
            className={cn(
              "flex h-7 w-7 items-center justify-center rounded-full border-2 transition-all duration-200",
              done
                ? "border-green-500 bg-green-500 text-white"
                : "border-gray-300 hover:border-primary hover:bg-primary/5"
            )}
          >
            {done && <Check className="h-4 w-4" />}
          </button>
        </div>
      </div>
    </div>
  )
}
