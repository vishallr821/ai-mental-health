"use client"

import { useState } from "react"
import { useRouter } from "next/navigation"
import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import { z } from "zod"
import { toast } from "sonner"
import {
  Loader2,
  Brain,
  ClipboardCheck,
  ShieldAlert,
  Lightbulb,
  ArrowRight,
  ArrowLeft,
  CheckCircle2,
  User,
  Briefcase,
  Moon,
} from "lucide-react"

import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Slider } from "@/components/ui/slider"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"

const profileSchema = z.object({
  name: z.string().min(2, "Name must be at least 2 characters"),
  age: z.coerce.number().min(10, "Minimum age is 10").max(100, "Maximum age is 100"),
  work_study_type: z.enum(["student", "professional", "other"], {
    message: "Please select a type",
  }),
  default_sleep_hours: z.number().min(4).max(12),
})

type ProfileFormInput = {
  name: string
  age: number
  work_study_type: "student" | "professional" | "other"
  default_sleep_hours: number
}

type ProfileFormValues = z.infer<typeof profileSchema>

const STEPS = [
  { label: "Welcome" },
  { label: "About you" },
  { label: "All set" },
]

export default function OnboardingPage() {
  const router = useRouter()
  const [step, setStep] = useState(0)
  const [isSubmitting, setIsSubmitting] = useState(false)

  const form = useForm<ProfileFormInput>({
    resolver: zodResolver(profileSchema) as any,
    defaultValues: {
      name: "",
      age: undefined as unknown as number,
      work_study_type: undefined as unknown as "student" | "professional" | "other",
      default_sleep_hours: 7.5,
    },
  })

  const { register, handleSubmit, formState: { errors }, watch, setValue, trigger } = form

  const sleepHours = watch("default_sleep_hours")
  const formValues = watch()

  async function goToStep2() {
    setStep(1)
  }

  async function goToStep3() {
    const valid = await trigger(["name", "age", "work_study_type", "default_sleep_hours"])
    if (valid) {
      setStep(2)
    }
  }

  async function finishOnboarding() {
    setIsSubmitting(true)
    try {
      const data = form.getValues()
      const res = await fetch("/api/profile", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: data.name,
          age: data.age,
          work_study_type: data.work_study_type,
          default_sleep_hours: data.default_sleep_hours,
          onboarding_complete: true,
        }),
      })

      if (!res.ok) {
        const err = await res.json()
        throw new Error(err.error || "Failed to save profile")
      }

      router.push("/dashboard")
    } catch (err: unknown) {
      toast.error(err instanceof Error ? err.message : "Something went wrong")
      setIsSubmitting(false)
    }
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-gray-50 p-4">
      <div className="w-full max-w-lg">
        {/* Step indicator */}
        <div className="flex items-center justify-center gap-2 mb-8">
          {STEPS.map((s, i) => (
            <div
              key={s.label}
              className={`flex items-center gap-2 ${i < STEPS.length - 1 ? "" : ""}`}
            >
              <div
                className={`h-3 w-3 rounded-full transition-colors ${
                  i <= step ? "bg-primary" : "bg-gray-300"
                }`}
              />
              {i < STEPS.length - 1 && (
                <div
                  className={`h-0.5 w-8 transition-colors ${
                    i < step ? "bg-primary" : "bg-gray-300"
                  }`}
                />
              )}
            </div>
          ))}
        </div>

        {/* Step 1: Welcome */}
        {step === 0 && (
          <div className="space-y-6 text-center">
            <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-primary/10">
              <Brain className="h-8 w-8 text-primary" />
            </div>
            <h1 className="text-3xl font-bold tracking-tight">Welcome to DA14ET</h1>
            <p className="text-muted-foreground text-lg">Your smart mental wellness companion</p>

            <div className="grid gap-4 pt-4">
              <Card className="text-left">
                <CardContent className="flex items-start gap-4 p-4">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-blue-100">
                    <ClipboardCheck className="h-5 w-5 text-blue-600" />
                  </div>
                  <div>
                    <p className="font-semibold">Check-in daily</p>
                    <p className="text-sm text-muted-foreground">Log your mood, sleep, and habits in seconds.</p>
                  </div>
                </CardContent>
              </Card>
              <Card className="text-left">
                <CardContent className="flex items-start gap-4 p-4">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-amber-100">
                    <ShieldAlert className="h-5 w-5 text-amber-600" />
                  </div>
                  <div>
                    <p className="font-semibold">Track your risk</p>
                    <p className="text-sm text-muted-foreground">Get automated mental-health risk scores over time.</p>
                  </div>
                </CardContent>
              </Card>
              <Card className="text-left">
                <CardContent className="flex items-start gap-4 p-4">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-green-100">
                    <Lightbulb className="h-5 w-5 text-green-600" />
                  </div>
                  <div>
                    <p className="font-semibold">Get suggestions</p>
                    <p className="text-sm text-muted-foreground">Receive personalized wellness activities.</p>
                  </div>
                </CardContent>
              </Card>
            </div>

            <Button size="lg" className="w-full" onClick={goToStep2}>
              Get Started <ArrowRight className="ml-2 h-4 w-4" />
            </Button>
          </div>
        )}

        {/* Step 2: Profile form */}
        {step === 1 && (
          <Card className="shadow-lg">
            <CardHeader className="text-center">
              <CardTitle className="text-xl">Tell us about yourself</CardTitle>
              <CardDescription>This helps us personalize your experience.</CardDescription>
            </CardHeader>
            <CardContent className="space-y-5">
              <div className="space-y-2">
                <Label htmlFor="name">Name</Label>
                <Input id="name" placeholder="Your name" {...register("name")} />
                {errors.name && <p className="text-sm text-destructive">{errors.name.message}</p>}
              </div>

              <div className="space-y-2">
                <Label htmlFor="age">Age</Label>
                <Input id="age" type="number" placeholder="25" {...register("age")} />
                {errors.age && <p className="text-sm text-destructive">{errors.age.message}</p>}
              </div>

              <div className="space-y-2">
                <Label>Work / Study Type</Label>
                <Select
                  onValueChange={(val) =>
                    setValue("work_study_type", val as "student" | "professional" | "other")
                  }
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Select type" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="student">Student</SelectItem>
                    <SelectItem value="professional">Professional</SelectItem>
                    <SelectItem value="other">Other</SelectItem>
                  </SelectContent>
                </Select>
                {errors.work_study_type && (
                  <p className="text-sm text-destructive">{errors.work_study_type.message}</p>
                )}
              </div>

              <div className="space-y-3">
                <Label>Default Sleep Hours</Label>
                <div className="flex items-center gap-4">
                  <Slider
                    min={4}
                    max={12}
                    step={0.5}
                    value={[sleepHours]}
                    onValueChange={(val) => setValue("default_sleep_hours", Array.isArray(val) ? val[0] : val)}
                    className="flex-1"
                  />
                  <span className="text-sm font-medium w-20 text-right tabular-nums">
                    {sleepHours} hours
                  </span>
                </div>
              </div>

              <div className="flex gap-3 pt-2">
                <Button variant="outline" className="flex-1" onClick={() => setStep(0)}>
                  <ArrowLeft className="mr-2 h-4 w-4" /> Back
                </Button>
                <Button className="flex-1" onClick={goToStep3}>
                  Next <ArrowRight className="ml-2 h-4 w-4" />
                </Button>
              </div>
            </CardContent>
          </Card>
        )}

        {/* Step 3: Summary */}
        {step === 2 && (
          <div className="space-y-6 text-center">
            <div className="mx-auto flex h-16 w-16 items-center justify-center rounded-full bg-green-100">
              <CheckCircle2 className="h-8 w-8 text-green-600" />
            </div>
            <h1 className="text-2xl font-bold">You&apos;re all set!</h1>
            <p className="text-muted-foreground">Here&apos;s a summary of your profile.</p>

            <Card className="text-left shadow-md">
              <CardContent className="divide-y p-0">
                <div className="flex items-center gap-3 p-4">
                  <User className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm text-muted-foreground">Name</span>
                  <span className="ml-auto font-medium">{formValues.name || "—"}</span>
                </div>
                <div className="flex items-center gap-3 p-4">
                  <span className="text-muted-foreground text-sm font-medium w-4 text-center">
                    {formValues.age || "—"}
                  </span>
                  <span className="text-sm text-muted-foreground">Age</span>
                  <span className="ml-auto font-medium">{formValues.age || "—"}</span>
                </div>
                <div className="flex items-center gap-3 p-4">
                  <Briefcase className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm text-muted-foreground">Type</span>
                  <span className="ml-auto font-medium capitalize">
                    {formValues.work_study_type || "—"}
                  </span>
                </div>
                <div className="flex items-center gap-3 p-4">
                  <Moon className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm text-muted-foreground">Sleep</span>
                  <span className="ml-auto font-medium">{formValues.default_sleep_hours} hours</span>
                </div>
              </CardContent>
            </Card>

            <div className="flex gap-3">
              <Button variant="outline" className="flex-1" onClick={() => setStep(1)}>
                <ArrowLeft className="mr-2 h-4 w-4" /> Back
              </Button>
              <Button className="flex-1" onClick={finishOnboarding} disabled={isSubmitting}>
                {isSubmitting && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
                Start tracking <ArrowRight className="ml-2 h-4 w-4" />
              </Button>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}
