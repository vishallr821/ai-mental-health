export interface RiskInput {
  mood: string
  sleepHours: number
  screenTimeHours: number
  socialLevel: number
  consecutiveNegativeDays: number
}

export interface RiskResult {
  score: number
  level: 'low' | 'moderate' | 'high'
  levelLabel: string
  levelColor: string
  alertMessage: string
  suggestions: string[]
  contributingFactors: {
    sleep: number
    mood: number
    social: number
    screen: number
    streak: number
  }
}

// ── Suggestion pools ──
const SLEEP_SUGGESTIONS = [
  "Try a consistent bedtime routine — same time every night.",
  "Avoid screens 30 minutes before bed.",
  "Limit caffeine after 2 PM.",
  "Keep your room cool and dark for better rest.",
]

const MOOD_SUGGESTIONS = [
  "Try a 10-minute guided breathing exercise.",
  "Write down three things you're grateful for today.",
  "Reach out to a friend or family member you trust.",
  "Listen to calming music or nature sounds.",
]

const SOCIAL_SUGGESTIONS = [
  "Send a short message to someone you haven't spoken to in a while.",
  "Join a group activity or study session today.",
  "Schedule a quick coffee chat with a colleague or friend.",
]

const SCREEN_SUGGESTIONS = [
  "Take a 5-minute break every 25 minutes (Pomodoro technique).",
  "Spend 15 minutes outdoors away from screens.",
  "Replace 30 minutes of screen time with reading a physical book.",
]

const GENERAL_SUGGESTIONS = [
  "Take a short walk outside — even 10 minutes helps.",
  "Drink a glass of water and stretch for 2 minutes.",
  "Practice progressive muscle relaxation.",
  "Set one small achievable goal for the rest of the day.",
]

export function calculateRisk(input: RiskInput): RiskResult {
  const factors = { sleep: 0, mood: 0, social: 0, screen: 0, streak: 0 }

  // ── Sleep scoring ──
  if (input.sleepHours < 6) {
    factors.sleep = 30
  } else if (input.sleepHours < 7) {
    factors.sleep = 15
  } else if (input.sleepHours > 9) {
    factors.sleep = 5
  }

  // ── Mood scoring ──
  if (input.mood === 'sad') {
    factors.mood = 30
  } else if (input.mood === 'stressed') {
    factors.mood = 25
  } else if (input.mood === 'neutral') {
    factors.mood = 10
  }

  // ── Negative streak ──
  if (input.consecutiveNegativeDays >= 5) {
    factors.streak = 30
  } else if (input.consecutiveNegativeDays >= 3) {
    factors.streak = 20
  }

  // ── Screen time ──
  if (input.screenTimeHours > 12) {
    factors.screen = 20
  } else if (input.screenTimeHours > 8) {
    factors.screen = 10
  }

  // ── Social ──
  if (input.socialLevel === 0) {
    factors.social = 20
  } else if (input.socialLevel <= 2) {
    factors.social = 15
  }

  const score = factors.sleep + factors.mood + factors.social + factors.screen + factors.streak

  // ── Classify ──
  let level: 'low' | 'moderate' | 'high'
  let levelLabel: string
  let levelColor: string
  let alertMessage: string

  if (score <= 30) {
    level = 'low'
    levelLabel = 'Low Risk'
    levelColor = 'green'
    alertMessage = "You're doing well today. Keep it up! 😊"
  } else if (score <= 60) {
    level = 'moderate'
    levelLabel = 'Moderate Risk'
    levelColor = 'amber'
    alertMessage = "Consider taking a break. You may be feeling the strain. ⚠️"
  } else {
    level = 'high'
    levelLabel = 'High Risk'
    levelColor = 'red'
    alertMessage = "You may be experiencing high stress. Please seek support. 🚨"
  }

  // ── Build suggestions (top 5) ──
  const suggestions: string[] = []
  const ranked = Object.entries(factors).sort((a, b) => b[1] - a[1])

  for (const [key] of ranked) {
    if (suggestions.length >= 5) break
    switch (key) {
      case 'sleep':
        if (factors.sleep > 0) suggestions.push(SLEEP_SUGGESTIONS[suggestions.length % SLEEP_SUGGESTIONS.length])
        break
      case 'mood':
        if (factors.mood > 0) suggestions.push(MOOD_SUGGESTIONS[suggestions.length % MOOD_SUGGESTIONS.length])
        break
      case 'social':
        if (factors.social > 0) suggestions.push(SOCIAL_SUGGESTIONS[suggestions.length % SOCIAL_SUGGESTIONS.length])
        break
      case 'screen':
        if (factors.screen > 0) suggestions.push(SCREEN_SUGGESTIONS[suggestions.length % SCREEN_SUGGESTIONS.length])
        break
      case 'streak':
        if (factors.streak > 0) suggestions.push(GENERAL_SUGGESTIONS[suggestions.length % GENERAL_SUGGESTIONS.length])
        break
    }
  }

  // Ensure at least 1 sleep, 1 mood, 1 general
  if (!suggestions.some(s => SLEEP_SUGGESTIONS.includes(s)) && suggestions.length < 5) {
    suggestions.push(SLEEP_SUGGESTIONS[0])
  }
  if (!suggestions.some(s => MOOD_SUGGESTIONS.includes(s)) && suggestions.length < 5) {
    suggestions.push(MOOD_SUGGESTIONS[0])
  }
  if (suggestions.length < 5) {
    suggestions.push(GENERAL_SUGGESTIONS[0])
  }

  return {
    score,
    level,
    levelLabel,
    levelColor,
    alertMessage,
    suggestions: suggestions.slice(0, 5),
    contributingFactors: factors,
  }
}
