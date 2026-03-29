"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { X, Phone } from "lucide-react"
import { useTodayRisk } from "@/hooks/use-today-risk"
import { Button } from "@/components/ui/button"
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from "@/components/ui/dialog"
import { cn } from "@/lib/utils"

// Wrap shadcn dialog — base-ui uses different API
function SimpleDialog({
  open,
  onClose,
  children,
}: {
  open: boolean
  onClose: () => void
  children: React.ReactNode
}) {
  if (!open) return null
  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center">
      <div className="fixed inset-0 bg-black/40" onClick={onClose} />
      <div className="relative z-50 w-full max-w-sm rounded-xl bg-white p-6 shadow-2xl mx-4">
        {children}
      </div>
    </div>
  )
}

export function RiskAlertBanner() {
  const { riskResult, isLoading } = useTodayRisk()
  const [dismissed, setDismissed] = useState(false)
  const [helpOpen, setHelpOpen] = useState(false)

  // Check sessionStorage for dismissal
  useEffect(() => {
    if (typeof window !== "undefined") {
      const key = `risk_banner_dismissed_${new Date().toISOString().split("T")[0]}`
      if (sessionStorage.getItem(key) === "true") {
        setDismissed(true)
      }
    }
  }, [])

  function dismiss() {
    setDismissed(true)
    const key = `risk_banner_dismissed_${new Date().toISOString().split("T")[0]}`
    sessionStorage.setItem(key, "true")
  }

  if (isLoading || !riskResult) return null

  // High risk — persistent red banner
  if (riskResult.level === "high") {
    return (
      <>
        <div className="bg-red-600 text-white px-4 py-2.5 flex items-center gap-3 text-sm">
          <span>🚨</span>
          <p className="flex-1 font-medium">{riskResult.alertMessage}</p>
          <Button
            size="sm"
            variant="secondary"
            className="bg-white/20 text-white hover:bg-white/30 border-0"
            onClick={() => setHelpOpen(true)}
          >
            <Phone className="mr-1.5 h-3.5 w-3.5" /> Seek Help
          </Button>
        </div>

        <SimpleDialog open={helpOpen} onClose={() => setHelpOpen(false)}>
          <div className="space-y-4">
            <div className="text-center space-y-2">
              <Phone className="h-8 w-8 mx-auto text-red-500" />
              <h3 className="text-lg font-bold">You&apos;re not alone</h3>
              <p className="text-sm text-muted-foreground">
                If you&apos;re in distress, please reach out.
              </p>
            </div>
            <div className="space-y-2">
              <a
                href="tel:9152987821"
                className="flex items-center gap-3 rounded-lg border p-3 hover:bg-gray-50 transition"
              >
                <Phone className="h-5 w-5 text-primary" />
                <div>
                  <p className="font-semibold text-sm">iCall India Helpline</p>
                  <p className="text-xs text-muted-foreground">9152987821</p>
                </div>
              </a>
            </div>
            <Button
              variant="outline"
              className="w-full"
              onClick={() => setHelpOpen(false)}
            >
              Close
            </Button>
          </div>
        </SimpleDialog>
      </>
    )
  }

  // Moderate — dismissible amber banner
  if (riskResult.level === "moderate" && !dismissed) {
    return (
      <div className="bg-amber-500 text-white px-4 py-2.5 flex items-center gap-3 text-sm">
        <span>⚠️</span>
        <p className="flex-1 font-medium">{riskResult.alertMessage}</p>
        <button onClick={dismiss} className="p-1 hover:bg-amber-600 rounded">
          <X className="h-4 w-4" />
        </button>
      </div>
    )
  }

  return null
}
