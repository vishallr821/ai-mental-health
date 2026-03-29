import { create } from 'zustand'
import { Profile } from '@/types'

interface UserState {
  profile: Profile | null
  setProfile: (profile: Profile | null) => void
  updateProfile: (profile: Partial<Profile>) => void
}

export const useUserStore = create<UserState>((set) => ({
  profile: null,
  setProfile: (profile) => set({ profile }),
  updateProfile: (updates) => set((state) => ({
    profile: state.profile ? { ...state.profile, ...updates } : null
  })),
}))
