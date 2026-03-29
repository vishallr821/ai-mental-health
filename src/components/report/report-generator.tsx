"use client"

import { useState } from "react"
import dynamic from "next/dynamic"
import { pdf } from "@react-pdf/renderer"
import { Loader2, Download, Share2, FileText, CalendarDays } from "lucide-react"
import { toast } from "sonner"

import { MentalHealthReport } from "@/components/report/report-pdf"
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import type { DailyLog, Profile } from "@/types"
import type { RiskResult } from "@/lib/risk-engine/calculator"

// Dynamic import PDFViewer (only works client-side)
const PDFViewer = dynamic(
  () => import("@react-pdf/renderer").then((mod) => mod.PDFViewer),
  { ssr: false, loading: () => <div className="h-[600px] rounded-lg bg-gray-100 animate-pulse" /> }
)

interface ReportData {
  profile: Profile | null
  logs: DailyLog[]
  stats: {
    avgSleep: number
    dominantMood: string | null
    streakDays: number
    riskCounts: { low: number; moderate: number; high: number }
  }
  riskResult: RiskResult | null
  startDate: string
  endDate: string
}

interface Props {
  weekData: ReportData
  monthData: ReportData
}

type PeriodType = "week" | "month"

export function ReportGenerator({ weekData, monthData }: Props) {
  const [generating, setGenerating] = useState<PeriodType | null>(null)
  const [generated, setGenerated] = useState<PeriodType | null>(null)

  const activeData = generated === "month" ? monthData : weekData

  async function handleGenerate(period: PeriodType) {
    setGenerating(period)
    // Small delay to let spinner show
    await new Promise((r) => setTimeout(r, 500))
    setGenerated(period)
    setGenerating(null)
    toast.success(`${period === "week" ? "Weekly" : "Monthly"} report generated!`)
  }

  async function handleDownload() {
    if (!generated) return
    const data = generated === "month" ? monthData : weekData
    const blob = await pdf(<MentalHealthReport data={data} />).toBlob()
    const url = URL.createObjectURL(blob)
    const a = document.createElement("a")
    a.href = url
    a.download = `da14et-${generated}-report-${data.endDate}.pdf`
    a.click()
    URL.revokeObjectURL(url)
  }

  async function handleShare() {
    if (!generated) return
    const data = generated === "month" ? monthData : weekData

    if (navigator.share) {
      try {
        const blob = await pdf(<MentalHealthReport data={data} />).toBlob()
        const file = new File([blob], `da14et-${generated}-report.pdf`, { type: "application/pdf" })
        await navigator.share({ title: "DA14ET Mental Health Report", files: [file] })
      } catch {
        toast.info("Share cancelled")
      }
    } else {
      // Fallback: copy a message
      await navigator.clipboard.writeText(
        `Check out my DA14ET Mental Health Report for ${data.startDate} to ${data.endDate}`
      )
      toast.success("Link copied to clipboard!")
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold">Reports</h1>
        <p className="text-muted-foreground">Generate and download your mental health reports.</p>
      </div>

      {/* Report option cards */}
      <div className="grid gap-4 md:grid-cols-2">
        <Card className={generated === "week" ? "ring-2 ring-primary" : ""}>
          <CardHeader>
            <div className="flex items-center gap-2 mb-1">
              <FileText className="h-5 w-5 text-primary" />
              <CardTitle className="text-base">Weekly Report</CardTitle>
            </div>
            <CardDescription>7-day summary with mood &amp; sleep trends</CardDescription>
          </CardHeader>
          <CardContent>
            <Button
              className="w-full"
              onClick={() => handleGenerate("week")}
              disabled={generating !== null}
            >
              {generating === "week" && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
              Generate PDF
            </Button>
          </CardContent>
        </Card>

        <Card className={generated === "month" ? "ring-2 ring-primary" : ""}>
          <CardHeader>
            <div className="flex items-center gap-2 mb-1">
              <CalendarDays className="h-5 w-5 text-primary" />
              <CardTitle className="text-base">Monthly Report</CardTitle>
            </div>
            <CardDescription>30-day deep-dive with all metrics</CardDescription>
          </CardHeader>
          <CardContent>
            <Button
              className="w-full"
              onClick={() => handleGenerate("month")}
              disabled={generating !== null}
            >
              {generating === "month" && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
              Generate PDF
            </Button>
          </CardContent>
        </Card>
      </div>

      {/* PDF Preview + Download/Share */}
      {generated && (
        <div className="space-y-4">
          <div className="flex gap-3">
            <Button onClick={handleDownload} className="flex-1">
              <Download className="mr-2 h-4 w-4" /> Download PDF
            </Button>
            <Button variant="outline" onClick={handleShare} className="flex-1">
              <Share2 className="mr-2 h-4 w-4" /> Share
            </Button>
          </div>
          <div className="rounded-lg overflow-hidden border">
            <PDFViewer width="100%" height={600} showToolbar={false}>
              <MentalHealthReport data={activeData} />
            </PDFViewer>
          </div>
        </div>
      )}
    </div>
  )
}
