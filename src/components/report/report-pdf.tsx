import React from "react"
import {
  Document, Page, Text, View, StyleSheet,
} from "@react-pdf/renderer"
import type { DailyLog, Profile } from "@/types"
import type { RiskResult } from "@/lib/risk-engine/calculator"

const COLORS = {
  primary: "#6C63FF",
  low: "#22c55e",
  moderate: "#f59e0b",
  high: "#ef4444",
  muted: "#6B7280",
  border: "#E5E7EB",
  bgLight: "#F9FAFB",
}

const MOOD_LABEL: Record<string, string> = {
  happy: "😊 Happy",
  neutral: "😐 Neutral",
  stressed: "😰 Stressed",
  sad: "😔 Sad",
}

const RISK_COLOR: Record<string, string> = {
  low: COLORS.low,
  moderate: COLORS.moderate,
  high: COLORS.high,
}

const styles = StyleSheet.create({
  page: { padding: 40, fontSize: 10, fontFamily: "Helvetica", color: "#111827" },
  topBar: { width: "100%", height: 6, backgroundColor: COLORS.primary, marginBottom: 24 },
  title: { fontSize: 22, fontWeight: "bold", color: COLORS.primary, marginBottom: 4 },
  subtitle: { fontSize: 11, color: COLORS.muted, marginBottom: 16 },
  meta: { fontSize: 9, color: COLORS.muted, marginBottom: 4 },
  section: { marginTop: 20, marginBottom: 8 },
  sectionTitle: { fontSize: 13, fontWeight: "bold", marginBottom: 8, color: "#1F2937" },
  hr: { borderBottomWidth: 1, borderBottomColor: COLORS.border, borderBottomStyle: "solid" as const, marginVertical: 12 },
  riskBox: { padding: 12, borderRadius: 4, marginBottom: 8 },
  riskLabel: { fontSize: 16, fontWeight: "bold", color: "#fff" },
  riskScore: { fontSize: 10, color: COLORS.muted, marginTop: 4 },
  alertMsg: { fontSize: 10, marginTop: 6, lineHeight: 1.5 },
  // Table
  tableHeader: { flexDirection: "row" as const, backgroundColor: COLORS.primary, padding: 6 },
  tableHeaderCell: { flex: 1, fontSize: 8, fontWeight: "bold", color: "#fff" },
  tableRow: { flexDirection: "row" as const, padding: 6, borderBottomWidth: 0.5, borderBottomColor: COLORS.border },
  tableRowAlt: { flexDirection: "row" as const, padding: 6, borderBottomWidth: 0.5, borderBottomColor: COLORS.border, backgroundColor: COLORS.bgLight },
  tableCell: { flex: 1, fontSize: 8 },
  // Insights
  insightRow: { flexDirection: "row" as const, marginBottom: 4 },
  insightLabel: { width: 140, fontSize: 9, color: COLORS.muted },
  insightValue: { fontSize: 9, fontWeight: "bold" },
  // Suggestions
  suggestionItem: { marginBottom: 6, fontSize: 9, lineHeight: 1.5 },
  // Footer
  footer: { position: "absolute" as const, bottom: 30, left: 40, right: 40 },
  footerText: { fontSize: 7, color: COLORS.muted, textAlign: "center" as const, lineHeight: 1.6 },
})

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

export function MentalHealthReport({ data }: { data: ReportData }) {
  const { profile, logs, stats, riskResult, startDate, endDate } = data
  const userName = profile?.name || "User"
  const periodStr = `${startDate} to ${endDate}`
  const generatedStr = new Date().toLocaleDateString("en-IN", {
    year: "numeric", month: "long", day: "numeric",
  })

  return (
    <Document>
      {/* Page 1 — Cover + Risk Summary */}
      <Page size="A4" style={styles.page}>
        <View style={styles.topBar} />
        <Text style={styles.title}>DA14ET Mental Health Report</Text>
        <Text style={styles.subtitle}>Smart Mental Health Early Detection System</Text>
        <Text style={styles.meta}>Prepared for: {userName}</Text>
        <Text style={styles.meta}>Period: {periodStr}</Text>
        <Text style={styles.meta}>Generated on: {generatedStr}</Text>

        <View style={styles.hr} />

        {/* Risk Summary */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Current Risk Assessment</Text>
          {riskResult ? (
            <>
              <View style={[styles.riskBox, { backgroundColor: RISK_COLOR[riskResult.level] || COLORS.muted }]}>
                <Text style={styles.riskLabel}>{riskResult.levelLabel || riskResult.level.toUpperCase()}</Text>
              </View>
              <Text style={styles.riskScore}>Score: {riskResult.score} / 100</Text>
              <Text style={styles.alertMsg}>{riskResult.alertMessage}</Text>
            </>
          ) : (
            <Text style={{ fontSize: 10, color: COLORS.muted }}>No risk assessment data for today.</Text>
          )}
        </View>

        <View style={styles.hr} />

        {/* Insights */}
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Your Insights</Text>
          <View style={styles.insightRow}>
            <Text style={styles.insightLabel}>Average Sleep</Text>
            <Text style={styles.insightValue}>{stats.avgSleep} hours</Text>
          </View>
          <View style={styles.insightRow}>
            <Text style={styles.insightLabel}>Most Frequent Mood</Text>
            <Text style={styles.insightValue}>{stats.dominantMood ? MOOD_LABEL[stats.dominantMood] || stats.dominantMood : "—"}</Text>
          </View>
          <View style={styles.insightRow}>
            <Text style={styles.insightLabel}>Check-in Streak</Text>
            <Text style={styles.insightValue}>{stats.streakDays} days</Text>
          </View>
          <View style={styles.insightRow}>
            <Text style={styles.insightLabel}>Risk Distribution</Text>
            <Text style={styles.insightValue}>
              Low: {stats.riskCounts.low} / Moderate: {stats.riskCounts.moderate} / High: {stats.riskCounts.high}
            </Text>
          </View>
        </View>

        {/* Footer */}
        <View style={styles.footer}>
          <Text style={styles.footerText}>
            This report is for personal wellness tracking only and does not constitute medical advice.{"\n"}
            If you are in distress, please contact a mental health professional.{"\n"}
            iCall India Helpline: 9152987821
          </Text>
        </View>
      </Page>

      {/* Page 2 — Data Table + Recommendations */}
      <Page size="A4" style={styles.page}>
        <Text style={styles.sectionTitle}>Mood Trend This Period</Text>

        {/* Table header */}
        <View style={styles.tableHeader}>
          <Text style={styles.tableHeaderCell}>Date</Text>
          <Text style={styles.tableHeaderCell}>Mood</Text>
          <Text style={styles.tableHeaderCell}>Sleep</Text>
          <Text style={styles.tableHeaderCell}>Screen</Text>
          <Text style={styles.tableHeaderCell}>Social</Text>
          <Text style={styles.tableHeaderCell}>Risk</Text>
        </View>

        {/* Table rows */}
        {logs.map((log, i) => (
          <View key={log.id} style={i % 2 === 0 ? styles.tableRow : styles.tableRowAlt}>
            <Text style={styles.tableCell}>{log.log_date}</Text>
            <Text style={[styles.tableCell, { color: RISK_COLOR[log.mood === "happy" ? "low" : log.mood === "sad" ? "high" : "moderate"] || COLORS.muted }]}>
              {MOOD_LABEL[log.mood] || log.mood}
            </Text>
            <Text style={styles.tableCell}>{log.sleep_hours}h</Text>
            <Text style={styles.tableCell}>{log.screen_time_hours}h</Text>
            <Text style={styles.tableCell}>{log.social_level}/10</Text>
            <Text style={[styles.tableCell, { color: RISK_COLOR[log.risk_level || ""] || COLORS.muted }]}>
              {log.risk_level || "—"}
            </Text>
          </View>
        ))}

        {logs.length === 0 && (
          <Text style={{ fontSize: 9, color: COLORS.muted, marginTop: 8 }}>No log data for this period.</Text>
        )}

        <View style={styles.hr} />

        {/* Recommendations */}
        {riskResult && riskResult.suggestions.length > 0 && (
          <View style={styles.section}>
            <Text style={styles.sectionTitle}>Personalized Recommendations</Text>
            {riskResult.suggestions.map((s, i) => (
              <Text key={i} style={styles.suggestionItem}>• {s}</Text>
            ))}
          </View>
        )}

        {/* Footer */}
        <View style={styles.footer}>
          <Text style={styles.footerText}>
            This report is for personal wellness tracking only and does not constitute medical advice.{"\n"}
            If you are in distress, please contact a mental health professional.{"\n"}
            iCall India Helpline: 9152987821
          </Text>
        </View>
      </Page>
    </Document>
  )
}
