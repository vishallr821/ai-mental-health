import { z } from "zod"

export const profileSchema = z.object({
  name: z.string().min(2, "Name must be at least 2 characters"),
  age: z.number().min(10).max(100),
  default_sleep_hours: z.number().min(3).max(12),
  work_study_type: z.enum(['student', 'professional', 'other']),
})

export type ProfileFormValues = z.infer<typeof profileSchema>
