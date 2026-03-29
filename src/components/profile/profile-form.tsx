"use client"

import { useState, useEffect } from "react"
import { toast } from "sonner"
import { Loader2, Save, Sparkles } from "lucide-react"

import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Button } from "@/components/ui/button"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { Separator } from "@/components/ui/separator"
import { Switch } from "@/components/ui/switch"

interface ProfileData {
  name: string
  age: number
  work_study_type: string | null
  default_sleep_hours: number
  ai_suggestions_enabled: boolean
}

export function ProfileForm({ profile }: { profile: ProfileData }) {
  const [name, setName] = useState(profile.name)
  const [age, setAge] = useState(profile.age)
  const [workType, setWorkType] = useState(profile.work_study_type || "")
  const [sleepHours, setSleepHours] = useState(profile.default_sleep_hours)
  const [aiEnabled, setAiEnabled] = useState(profile.ai_suggestions_enabled)
  const [saving, setSaving] = useState(false)

  async function handleSave() {
    setSaving(true)
    try {
      const res = await fetch("/api/profile", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name,
          age,
          work_study_type: workType || null,
          default_sleep_hours: sleepHours,
          ai_suggestions_enabled: aiEnabled,
        }),
      })
      if (!res.ok) throw new Error("Failed to save")
      toast.success("Profile updated!")
    } catch {
      toast.error("Could not save profile")
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="space-y-6 max-w-lg">
      <div>
        <h1 className="text-3xl font-bold">Profile Settings</h1>
        <p className="text-muted-foreground">Manage your account settings and preferences.</p>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="text-base">Personal Information</CardTitle>
          <CardDescription>Update your profile details.</CardDescription>
        </CardHeader>
        <CardContent className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name">Name</Label>
            <Input id="name" value={name} onChange={(e) => setName(e.target.value)} />
          </div>
          <div className="space-y-2">
            <Label htmlFor="age">Age</Label>
            <Input
              id="age"
              type="number"
              value={age}
              onChange={(e) => setAge(Number(e.target.value))}
            />
          </div>
          <div className="space-y-2">
            <Label>Work / Study Type</Label>
            <Select value={workType} onValueChange={(val) => setWorkType(val ?? "")}>
              <SelectTrigger>
                <SelectValue placeholder="Select type" />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="student">Student</SelectItem>
                <SelectItem value="professional">Professional</SelectItem>
                <SelectItem value="other">Other</SelectItem>
              </SelectContent>
            </Select>
          </div>
          <div className="space-y-2">
            <Label>Default Sleep Hours</Label>
            <Input
              type="number"
              step="0.5"
              min="4"
              max="12"
              value={sleepHours}
              onChange={(e) => setSleepHours(Number(e.target.value))}
            />
          </div>
        </CardContent>
      </Card>

      {/* Experimental Features */}
      <Card>
        <CardHeader>
          <CardTitle className="text-base flex items-center gap-2">
            <Sparkles className="h-4 w-4 text-primary" />
            Experimental Features
          </CardTitle>
          <CardDescription>Optional features powered by AI.</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="flex items-center justify-between">
            <div className="space-y-0.5">
              <Label htmlFor="ai-toggle" className="text-sm font-medium">
                ✨ AI-Personalized Suggestions
              </Label>
              <p className="text-xs text-muted-foreground">
                Get AI-generated wellness tips tailored to your daily data.
              </p>
            </div>
            <Switch
              id="ai-toggle"
              checked={aiEnabled}
              onCheckedChange={setAiEnabled}
            />
          </div>
        </CardContent>
      </Card>

      <Button onClick={handleSave} disabled={saving} className="w-full">
        {saving && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
        <Save className="mr-2 h-4 w-4" />
        Save Changes
      </Button>
    </div>
  )
}
