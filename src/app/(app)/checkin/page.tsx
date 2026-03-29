import { createClient } from "@/lib/supabase/server"
import { format } from "date-fns"
import { MoodCheckinForm } from "@/components/mood/mood-checkin-form"

export default async function CheckinPage() {
  const supabase = await createClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()

  let todayLog = null

  if (user) {
    const today = format(new Date(), "yyyy-MM-dd")
    const { data } = await supabase
      .from("daily_logs")
      .select("*")
      .eq("user_id", user.id)
      .eq("log_date", today)
      .maybeSingle()
    todayLog = data
  }

  return (
    <div className="py-4">
      <MoodCheckinForm existingLog={todayLog} />
    </div>
  )
}
