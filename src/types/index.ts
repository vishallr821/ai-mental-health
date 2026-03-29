export interface Profile {
  id: string; // uuid
  name: string;
  age: number;
  default_sleep_hours: number;
  work_study_type: 'student' | 'professional' | 'other' | null;
  onboarding_complete: boolean;
  ai_suggestions_enabled: boolean;
  created_at: string;
  updated_at: string;
}

export interface DailyLog {
  id: string; // uuid
  user_id: string; // uuid
  log_date: string; // YYYY-MM-DD
  mood: 'happy' | 'neutral' | 'stressed' | 'sad';
  notes: string | null;
  sleep_hours: number;
  screen_time_hours: number;
  social_level: number; // 0-10
  risk_score: number | null;
  risk_level: 'low' | 'moderate' | 'high' | null;
  created_at: string;
}

export interface RiskResult {
  score: number;
  level: 'low' | 'moderate' | 'high';
  alertMessage: string;
  suggestions: string[];
  contributingFactors: Record<string, number>;
}

export interface WellnessSuggestion {
  id: string;
  title: string;
  description: string;
  category: string;
  icon: string;
  durationMinutes: number;
  difficulty: 'easy' | 'medium';
}
