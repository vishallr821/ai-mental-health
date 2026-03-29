import { z } from "zod"

export const checkinSchema = z.object({
  mood: z.enum(['happy', 'neutral', 'stressed', 'sad']),
  notes: z.string().optional(),
  sleep_hours: z.number().min(0).max(24),
  screen_time_hours: z.number().min(0).max(24),
  social_level: z.number().min(0).max(10),
})

export type CheckinFormValues = z.infer<typeof checkinSchema>
