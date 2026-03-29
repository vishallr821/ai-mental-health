"use client"

import { useState, useMemo } from "react"
import { toast } from "sonner"
import { RefreshCw, Sparkles } from "lucide-react"
import { Badge } from "@/components/ui/badge"
import { Card, CardContent } from "@/components/ui/card"
import { Progress } from "@/components/ui/progress"
import { Tabs, TabsList, TabsTrigger, TabsContent } from "@/components/ui/tabs"
import { Button } from "@/components/ui/button"
import { SuggestionCard } from "@/components/wellness/suggestion-card"
import { cn } from "@/lib/utils"
import type { WellnessSuggestion } from "@/types"

const RISK_COLORS: Record<string, string> = {
  low: "bg-green-100 text-green-700",
  moderate: "bg-amber-100 text-amber-700",
  high: "bg-red-100 text-red-700",
}

const CATEGORIES = [
  { value: "all", label: "All" },
  { value: "sleep", label: "Sleep" },
  { value: "mood", label: "Mood" },
  { value: "social", label: "Social" },
  { value: "screen", label: "Screen" },
  { value: "general", label: "General" },
]

interface Props {
  suggestions: WellnessSuggestion[]
  completedIds: string[]
  riskLevel: string | null
  date: string
  aiEnabled: boolean
  todayData: {
    mood: string | null
    sleepHours: number | null
    socialLevel: number | null
    screenTimeHours: number | null
    userName: string
  }
}

export function WellnessDashboard({
  suggestions,
  completedIds: initialCompleted,
  riskLevel,
  date,
  aiEnabled,
  todayData,
}: Props) {
  const [completedIds, setCompletedIds] = useState<string[]>(initialCompleted)
  const [activeTab, setActiveTab] = useState("all")

  // AI state
  const [aiSuggestions, setAiSuggestions] = useState<string[] | null>(null)
  const [aiLoading, setAiLoading] = useState(false)
  const [aiFallback, setAiFallback] = useState(false)

  const filtered = useMemo(() => {
    if (activeTab === "all") return suggestions
    if (activeTab === "ai") return [] // handled separately
    return suggestions.filter((s) => s.category === activeTab)
  }, [activeTab, suggestions])

  const completedCount = completedIds.length
  const totalCount = suggestions.length
  const progressPercent = totalCount > 0 ? (completedCount / totalCount) * 100 : 0

  function handleComplete(id: string) {
    setCompletedIds((prev) => [...prev, id])
  }

  async function fetchAiSuggestions() {
    setAiLoading(true)
    setAiFallback(false)
    try {
      const res = await fetch("/api/ai-suggestions", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          mood: todayData.mood || "neutral",
          sleepHours: todayData.sleepHours || 7,
          socialLevel: todayData.socialLevel || 5,
          screenTimeHours: todayData.screenTimeHours || 4,
          riskLevel: riskLevel || "low",
          userName: todayData.userName,
        }),
      })
      const data = await res.json()
      if (data.suggestions && Array.isArray(data.suggestions)) {
        setAiSuggestions(data.suggestions)
      } else {
        setAiFallback(true)
      }
    } catch {
      setAiFallback(true)
    } finally {
      setAiLoading(false)
    }
  }

  function handleTabChange(tab: string) {
    setActiveTab(tab)
    if (tab === "ai" && !aiSuggestions && !aiLoading) {
      fetchAiSuggestions()
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold">Wellness Suggestions</h1>
        <p className="text-muted-foreground">Personalized activities based on your check-in.</p>
      </div>

      {/* Risk level + progress */}
      <Card>
        <CardContent className="flex items-center gap-4 py-4">
          {riskLevel && (
            <Badge className={cn("text-xs capitalize", RISK_COLORS[riskLevel])}>
              {riskLevel} risk
            </Badge>
          )}
          <div className="flex-1 space-y-1.5">
            <div className="flex items-center justify-between text-xs text-muted-foreground">
              <span>{completedCount} of {totalCount} completed today</span>
              <span>{Math.round(progressPercent)}%</span>
            </div>
            <Progress value={progressPercent} className="h-2" />
          </div>
        </CardContent>
      </Card>

      {/* Filter tabs */}
      <Tabs value={activeTab} onValueChange={handleTabChange}>
        <TabsList className="w-full justify-start overflow-x-auto">
          {CATEGORIES.map(({ value, label }) => (
            <TabsTrigger key={value} value={value} className="text-xs">
              {label}
            </TabsTrigger>
          ))}
          {aiEnabled && (
            <TabsTrigger value="ai" className="text-xs gap-1">
              <Sparkles className="h-3 w-3" /> AI-Personalized
            </TabsTrigger>
          )}
        </TabsList>

        {/* Category content */}
        {CATEGORIES.map(({ value }) => (
          <TabsContent key={value} value={value} className="mt-4">
            <div className="grid gap-4 md:grid-cols-2">
              {(value === "all" ? suggestions : suggestions.filter((s) => s.category === value)).map((s) => (
                <SuggestionCard
                  key={s.id}
                  suggestion={s}
                  completed={completedIds.includes(s.id)}
                  date={date}
                  onComplete={handleComplete}
                />
              ))}
            </div>
            {(value === "all" ? suggestions : suggestions.filter((s) => s.category === value)).length === 0 && (
              <p className="text-center text-muted-foreground py-8">No suggestions in this category.</p>
            )}
          </TabsContent>
        ))}

        {/* AI tab content */}
        {aiEnabled && (
          <TabsContent value="ai" className="mt-4">
            {aiLoading && (
              <div className="grid gap-4 md:grid-cols-2">
                {[1, 2, 3, 4].map((i) => (
                  <div
                    key={i}
                    className="rounded-xl border bg-white p-4 animate-pulse"
                  >
                    <div className="flex items-start gap-4">
                      <div className="h-12 w-12 rounded-full bg-gray-200" />
                      <div className="flex-1 space-y-2">
                        <div className="h-4 bg-gray-200 rounded w-3/4" />
                        <div className="h-3 bg-gray-100 rounded w-full" />
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}

            {!aiLoading && aiSuggestions && (
              <div className="space-y-4">
                <div className="flex justify-end">
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={fetchAiSuggestions}
                    className="gap-1.5 text-xs"
                  >
                    <RefreshCw className="h-3 w-3" /> Refresh
                  </Button>
                </div>
                <div className="grid gap-4 md:grid-cols-2">
                  {aiSuggestions.map((text, i) => (
                    <div
                      key={i}
                      className="rounded-xl border-2 border-primary/30 bg-white p-4 hover:shadow-md transition-shadow"
                    >
                      <div className="flex items-start gap-3">
                        <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-primary/10 text-lg">
                          ✨
                        </div>
                        <div className="flex-1">
                          <p className="text-sm font-medium">{text}</p>
                          <p className="text-[10px] text-primary mt-1 flex items-center gap-1">
                            <Sparkles className="h-3 w-3" /> AI-generated
                          </p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {!aiLoading && aiFallback && (
              <div className="text-center py-8 space-y-2">
                <p className="text-muted-foreground text-sm">
                  AI is temporarily unavailable. Showing curated suggestions instead.
                </p>
                <div className="grid gap-4 md:grid-cols-2 mt-4">
                  {suggestions.slice(0, 4).map((s) => (
                    <SuggestionCard
                      key={s.id}
                      suggestion={s}
                      completed={completedIds.includes(s.id)}
                      date={date}
                      onComplete={handleComplete}
                    />
                  ))}
                </div>
              </div>
            )}
          </TabsContent>
        )}
      </Tabs>
    </div>
  )
}
