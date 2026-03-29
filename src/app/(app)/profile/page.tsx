import { createClient } from "@/lib/supabase/server"
import { ProfileForm } from "@/components/profile/profile-form"

export const metadata = {
  title: "Profile — DA14ET",
  description: "Manage your profile settings and preferences.",
}

export default async function ProfilePage() {
  const supabase = await createClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) return null

  const { data: profile } = await supabase
    .from("profiles")
    .select("name, age, work_study_type, default_sleep_hours, ai_suggestions_enabled")
    .eq("id", user.id)
    .single()

  return (
    <ProfileForm
      profile={{
        name: profile?.name || "",
        age: profile?.age || 18,
        work_study_type: profile?.work_study_type || null,
        default_sleep_hours: profile?.default_sleep_hours || 7.5,
        ai_suggestions_enabled: profile?.ai_suggestions_enabled || false,
      }}
    />
  )
}
