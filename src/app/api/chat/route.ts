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
      { error: "AI Companion is currently unavailable." },
      { status: 500 }
    )
  }

  try {
    const body = await request.json()
    const { messages, userName } = body

    if (!Array.isArray(messages)) {
      return NextResponse.json({ error: "Invalid messages format" }, { status: 400 })
    }

    const systemMessage = {
      role: "system",
      content: `You are an empathetic, warm, and supportive conversational companion for a mental wellness app. The user's name is ${userName || "User"}. Keep responses short (1-3 sentences). Ask gentle follow-up questions. Validate feelings. DO NOT give medical advice. EMERGENCY PROTOCOL: If the user mentions extreme distress or self-harm, immediately provide the iCall India helpline: 9152987821 and encourage them to seek professional help.`,
    }

    const groqPayload = {
      model: "llama-3.3-70b-versatile",
      messages: [systemMessage, ...messages],
      temperature: 0.7,
    }

    const res = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(groqPayload),
    })

    if (!res.ok) {
      const errText = await res.text()
      console.error("Groq Chat API Error:", res.status, errText)
      return NextResponse.json(
        { error: "I'm having trouble connecting right now. Please try again later." },
        { status: 500 }
      )
    }

    const data = await res.json()
    const content = data.choices?.[0]?.message?.content

    if (!content) {
      return NextResponse.json(
        { error: "Received empty response from AI." },
        { status: 500 }
      )
    }

    return NextResponse.json({
      role: "assistant",
      content: content,
    })
  } catch (err) {
    console.error("Chat API Exception:", err)
    return NextResponse.json(
      { error: "Something went wrong. Please try again later." },
      { status: 500 }
    )
  }
}
