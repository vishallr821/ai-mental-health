import type { WellnessSuggestion } from '@/types'
import type { RiskResult } from '@/lib/risk-engine/calculator'

export const WELLNESS_SUGGESTIONS: WellnessSuggestion[] = [
  // Sleep category (6)
  { id: 'sleep-1', title: 'Try the 4-7-8 breathing technique', description: 'Inhale for 4 seconds, hold for 7, exhale for 8. Repeat 3 times before bed. Proven to reduce anxiety and improve sleep onset.', category: 'sleep', icon: '🌙', durationMinutes: 5, difficulty: 'easy' },
  { id: 'sleep-2', title: 'Set a consistent sleep alarm', description: 'Wake up at the same time every day — even weekends. This anchors your circadian rhythm and improves sleep quality within a week.', category: 'sleep', icon: '⏰', durationMinutes: 1, difficulty: 'easy' },
  { id: 'sleep-3', title: 'Avoid screens 1 hour before bed', description: 'Blue light from phones suppresses melatonin. Switch to a book, light stretching, or a conversation instead.', category: 'sleep', icon: '📵', durationMinutes: 60, difficulty: 'medium' },
  { id: 'sleep-4', title: 'Keep your room cool and dark', description: 'The ideal sleep temperature is 18–20°C. Use blackout curtains or an eye mask if needed.', category: 'sleep', icon: '❄️', durationMinutes: 5, difficulty: 'easy' },
  { id: 'sleep-5', title: 'Avoid caffeine after 2 PM', description: 'Caffeine has a 5–6 hour half-life. A 4 PM coffee is still 50% active at 10 PM, disrupting your sleep.', category: 'sleep', icon: '☕', durationMinutes: 0, difficulty: 'easy' },
  { id: 'sleep-6', title: 'Write a to-do list before bed', description: "Externalizing tomorrow's tasks offloads mental load and reduces bedtime rumination.", category: 'sleep', icon: '📝', durationMinutes: 5, difficulty: 'easy' },

  // Mood category (6)
  { id: 'mood-1', title: "Write 3 things you're grateful for", description: 'Gratitude journaling for 5 minutes daily is clinically shown to reduce depressive symptoms and increase life satisfaction.', category: 'mood', icon: '🙏', durationMinutes: 5, difficulty: 'easy' },
  { id: 'mood-2', title: 'Take a 10-minute walk outside', description: 'Natural light and movement release serotonin and dopamine. Even a short walk significantly improves mood.', category: 'mood', icon: '🚶', durationMinutes: 10, difficulty: 'easy' },
  { id: 'mood-3', title: 'Practice box breathing', description: 'Inhale 4s → hold 4s → exhale 4s → hold 4s. Repeat 4 cycles. Activates the parasympathetic nervous system.', category: 'mood', icon: '🫁', durationMinutes: 5, difficulty: 'easy' },
  { id: 'mood-4', title: 'Listen to music that uplifts you', description: 'Create a 20-minute playlist of songs that have positive associations. Music directly affects the limbic system.', category: 'mood', icon: '🎵', durationMinutes: 20, difficulty: 'easy' },
  { id: 'mood-5', title: 'Do one small act of self-care', description: 'A warm shower, a favorite meal, or tidying your space — small acts signal self-worth to your brain.', category: 'mood', icon: '💆', durationMinutes: 15, difficulty: 'easy' },
  { id: 'mood-6', title: 'Identify and name your emotion', description: 'Simply naming an emotion ("I feel anxious") reduces its intensity by 50%, a process called affect labeling.', category: 'mood', icon: '🧠', durationMinutes: 2, difficulty: 'easy' },

  // Social category (5)
  { id: 'social-1', title: 'Send a voice message to a friend', description: "Voice messages feel more personal than text. Reconnect with someone you haven't spoken to recently.", category: 'social', icon: '🎙️', durationMinutes: 5, difficulty: 'easy' },
  { id: 'social-2', title: 'Join a study group or club', description: 'Structured social settings reduce the pressure of initiating contact. Find a group around a shared interest.', category: 'social', icon: '👥', durationMinutes: 60, difficulty: 'medium' },
  { id: 'social-3', title: 'Have a meal with someone today', description: 'Shared meals are one of the strongest social bonding rituals. Invite a roommate, classmate, or family member.', category: 'social', icon: '🍽️', durationMinutes: 30, difficulty: 'easy' },
  { id: 'social-4', title: 'Smile and greet three people', description: 'Small positive interactions (smiling, brief greetings) trigger the same reward pathways as deeper social connection.', category: 'social', icon: '😊', durationMinutes: 5, difficulty: 'easy' },
  { id: 'social-5', title: 'Call a family member today', description: 'Phone calls feel more emotionally connective than messaging. A 10-minute call can significantly lift mood.', category: 'social', icon: '📞', durationMinutes: 10, difficulty: 'easy' },

  // Screen time category (5)
  { id: 'screen-1', title: 'Use the 20-20-20 eye rule', description: 'Every 20 minutes, look at something 20 feet away for 20 seconds. Reduces digital eye strain significantly.', category: 'screen', icon: '👁️', durationMinutes: 1, difficulty: 'easy' },
  { id: 'screen-2', title: 'Enable grayscale mode for 1 hour', description: 'Grayscale removes the dopamine triggers from colorful apps. Try it for one hour and notice the difference.', category: 'screen', icon: '⬛', durationMinutes: 60, difficulty: 'easy' },
  { id: 'screen-3', title: 'Schedule phone-free meals', description: 'No phone at the table for your next meal. This simple rule improves digestion and presence.', category: 'screen', icon: '🍱', durationMinutes: 20, difficulty: 'easy' },
  { id: 'screen-4', title: 'Delete one social media app for a day', description: 'A 24-hour break from one platform reduces anxiety and FOMO. Reinstall tomorrow if you want to.', category: 'screen', icon: '🗑️', durationMinutes: 1, difficulty: 'medium' },
  { id: 'screen-5', title: 'Use app timers on distracting apps', description: "Set a 30-minute daily limit on your top two time-sink apps using your phone's built-in screen time settings.", category: 'screen', icon: '⏱️', durationMinutes: 5, difficulty: 'easy' },

  // General category (4)
  { id: 'gen-1', title: 'Drink a glass of water right now', description: 'Dehydration contributes to fatigue and low mood. Even mild dehydration (1-2%) impairs cognitive function.', category: 'general', icon: '💧', durationMinutes: 1, difficulty: 'easy' },
  { id: 'gen-2', title: 'Step outside for 5 minutes of fresh air', description: 'A brief outdoor break resets attention and reduces cortisol levels.', category: 'general', icon: '🌿', durationMinutes: 5, difficulty: 'easy' },
  { id: 'gen-3', title: 'Do 10 minutes of light stretching', description: 'Stretching releases muscle tension and increases blood flow to the brain, improving focus and mood.', category: 'general', icon: '🧘', durationMinutes: 10, difficulty: 'easy' },
  { id: 'gen-4', title: 'Write one sentence about your day', description: 'Micro-journaling (one sentence) is low-barrier and builds self-awareness over time.', category: 'general', icon: '✏️', durationMinutes: 2, difficulty: 'easy' },
]

const CATEGORY_PRIORITY: Record<string, string> = {
  sleep: 'sleep',
  mood: 'mood',
  social: 'social',
  screen: 'screen',
}

export function getSuggestionsForRisk(riskResult: RiskResult): WellnessSuggestion[] {
  const { contributingFactors } = riskResult

  // Rank categories by contribution score
  const ranked = Object.entries(contributingFactors)
    .filter(([key]) => key in CATEGORY_PRIORITY)
    .sort((a, b) => b[1] - a[1])
    .map(([key]) => CATEGORY_PRIORITY[key])

  const result: WellnessSuggestion[] = []
  const usedIds = new Set<string>()

  // Pick 1-2 from each top category
  for (const cat of ranked) {
    const pool = WELLNESS_SUGGESTIONS.filter((s) => s.category === cat && !usedIds.has(s.id))
    const pick = pool.slice(0, 2)
    for (const s of pick) {
      result.push(s)
      usedIds.add(s.id)
    }
    if (result.length >= 4) break
  }

  // Always include 1 general suggestion
  const gen = WELLNESS_SUGGESTIONS.find((s) => s.category === 'general' && !usedIds.has(s.id))
  if (gen) {
    result.push(gen)
    usedIds.add(gen.id)
  }

  // Fill up to 5 if needed
  if (result.length < 5) {
    for (const s of WELLNESS_SUGGESTIONS) {
      if (!usedIds.has(s.id)) {
        result.push(s)
        usedIds.add(s.id)
        if (result.length >= 5) break
      }
    }
  }

  return result.slice(0, 5)
}
