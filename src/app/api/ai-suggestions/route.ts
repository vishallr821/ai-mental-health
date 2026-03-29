import { NextResponse } from "next/server"
import { createClient } from "@/lib/supabase/server"

export async function POST(request: Request) {
  const supabase = await createClient()
  const {
    data: { user },
  } = await supabase.auth.getUser()

  if (!user) {
    return NextResponse.json({ error: "Unauthorized" }, { status: 401 })
  }

  const apiKey = process.env.GROQ_API_KEY
  if (!apiKey || apiKey === "your_groq_api_key_here") {
    return NextResponse.json(
      { suggestions: null, error: "AI unavailable — GROQ_API_KEY not configured" },
      { status: 200 }
    )
  }

  try {
    const body = await request.json()
    const { mood, sleepHours, socialLevel, screenTimeHours, riskLevel, userName } = body

    const systemMessage = `You are a compassionate mental wellness assistant. Return ONLY a valid JSON object with a single key 'suggestions' containing an array of exactly 4 strings. Each string must be under 15 words, offering a short, warm, actionable wellness suggestion. No preamble, no explanation, no markdown outside of the JSON block.`

    const userMessage = `The user is named ${userName || "User"}. Today's data:
Mood: ${mood || "neutral"}
Sleep last night: ${sleepHours || 7} hours
Social interaction level: ${socialLevel || 5}/10
Screen time: ${screenTimeHours || 4} hours
Calculated risk level: ${riskLevel || "low"}

Provide 4 personalized suggestions based on this data in the requested JSON format.`

    const res = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: "llama-3.1-8b-instant",
        messages: [
          { role: "system", content: systemMessage },
          { role: "user", content: userMessage },
        ],
        response_format: { type: "json_object" },
        temperature: 0.6,
      }),
    })

    if (!res.ok) {
      const errText = await res.text()
      console.error("Groq API error:", res.status, errText)
      return NextResponse.json(
        { suggestions: null, error: "AI unavailable" },
        { status: 200 }
      )
    }

    const data = await res.json()
    const content = data.choices?.[0]?.message?.content

    if (!content) {
      return NextResponse.json(
        { suggestions: null, error: "AI returned empty response" },
        { status: 200 }
      )
    }

    const parsed = JSON.parse(content)

    if (!Array.isArray(parsed.suggestions)) {
      return NextResponse.json(
        { suggestions: null, error: "AI returned invalid format" },
        { status: 200 }
      )
    }

    return NextResponse.json({ suggestions: parsed.suggestions.slice(0, 4) })
  } catch (err) {
    console.error("AI suggestion error:", err)
    return NextResponse.json(
      { suggestions: null, error: "AI unavailable" },
      { status: 200 }
    )
  }
}
