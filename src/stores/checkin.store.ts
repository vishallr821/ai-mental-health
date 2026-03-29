import { create } from 'zustand'
import { DailyLog } from '@/types'

interface CheckinState {
  selectedMood: string | null
  notes: string
  sleepHours: number
  screenTimeHours: number
  socialLevel: number
  todayLog: DailyLog | null
  setMood: (mood: string) => void
  setNotes: (notes: string) => void
  setSleep: (h: number) => void
  setScreenTime: (h: number) => void
  setSocialLevel: (l: number) => void
  setTodayLog: (log: DailyLog | null) => void
  reset: () => void
}

const initialState = {
  selectedMood: null,
  notes: '',
  sleepHours: 7.5,
  screenTimeHours: 2,
  socialLevel: 5,
  todayLog: null,
}

export const useCheckinStore = create<CheckinState>((set) => ({
  ...initialState,
  setMood: (mood) => set({ selectedMood: mood }),
  setNotes: (notes) => set({ notes }),
  setSleep: (h) => set({ sleepHours: h }),
  setScreenTime: (h) => set({ screenTimeHours: h }),
  setSocialLevel: (l) => set({ socialLevel: l }),
  setTodayLog: (log) => set({ todayLog: log }),
  reset: () => set(initialState),
}))
