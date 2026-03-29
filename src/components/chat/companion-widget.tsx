"use client"

import { useState, useRef, useEffect } from "react"
import { MessageCircle, X, Send, Loader2, Maximize2, Minimize2 } from "lucide-react"
import { Button } from "@/components/ui/button"
import { Card, CardHeader, CardTitle, CardContent, CardFooter } from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { cn } from "@/lib/utils"

interface Message {
  role: "user" | "assistant"
  content: string
}

interface Props {
  userName: string
}

export function CompanionWidget({ userName }: Props) {
  const [isOpen, setIsOpen] = useState(false)
  const [isExpanded, setIsExpanded] = useState(false)
  const [input, setInput] = useState("")
  const [isLoading, setIsLoading] = useState(false)
  const [messages, setMessages] = useState<Message[]>([
    {
      role: "assistant",
      content: `Hi ${userName ? userName.split(" ")[0] : "there"}! I'm your wellness companion ✨ How are you feeling today?`,
    },
  ])

  const scrollRef = useRef<HTMLDivElement>(null)
  const inputRef = useRef<HTMLInputElement>(null)

  // Auto-scroll to bottom when messages change
  useEffect(() => {
    if (scrollRef.current) {
      scrollRef.current.scrollTop = scrollRef.current.scrollHeight
    }
  }, [messages, isLoading])

  // Focus input when opened
  useEffect(() => {
    if (isOpen && inputRef.current) {
      inputRef.current.focus()
    }
  }, [isOpen])

  async function handleSend(e?: React.FormEvent) {
    e?.preventDefault()

    const trimmed = input.trim()
    if (!trimmed || isLoading) return

    const newMsgs = [...messages, { role: "user" as const, content: trimmed }]
    setMessages(newMsgs)
    setInput("")
    setIsLoading(true)

    try {
      const res = await fetch("/api/chat", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          messages: newMsgs,
          userName,
        }),
      })

      const data = await res.json()

      if (!res.ok) {
        throw new Error(data.error || "Failed to fetch")
      }

      setMessages((prev) => [...prev, { role: "assistant", content: data.content }])
    } catch (err: any) {
      setMessages((prev) => [
        ...prev,
        {
          role: "assistant",
          content: err.message || "I'm having trouble connecting right now. Please try again later.",
        },
      ])
    } finally {
      setIsLoading(false)
    }
  }

  // Formatting helper for very basic line breaks
  const formatContent = (text: string) => {
    return text.split("\n").map((line, i) => (
      <span key={i}>
        {line}
        <br />
      </span>
    ))
  }

  // Floating Action Button
  if (!isOpen) {
    return (
      <button
        onClick={() => setIsOpen(true)}
        className="fixed bottom-24 right-6 md:bottom-8 md:right-8 z-50 flex h-14 w-14 items-center justify-center rounded-full bg-primary text-white shadow-xl hover:scale-105 transition-transform hover:shadow-primary/30"
        aria-label="Open Chat Companion"
      >
        <MessageCircle className="h-6 w-6" />
      </button>
    )
  }

  return (
    <Card
      className={cn(
        "fixed z-50 flex flex-col shadow-2xl transition-all duration-300 overflow-hidden",
        isExpanded
          ? "inset-0 md:inset-x-auto md:right-8 md:bottom-8 md:h-[600px] md:w-[450px] md:rounded-xl rounded-none"
          : "inset-0 md:inset-x-auto md:right-8 md:bottom-8 md:h-[500px] md:w-[350px] md:rounded-xl rounded-none"
      )}
    >
      <CardHeader className="flex flex-row items-center justify-between space-y-0 border-b bg-primary/5 px-4 py-3 shrink-0">
        <CardTitle className="text-sm font-semibold flex items-center gap-2">
          ✨ Wellness Companion
        </CardTitle>
        <div className="flex items-center gap-1">
          <Button
            variant="ghost"
            size="icon"
            className="h-8 w-8 hidden md:inline-flex text-muted-foreground hover:text-foreground"
            onClick={() => setIsExpanded(!isExpanded)}
          >
            {isExpanded ? <Minimize2 className="h-4 w-4" /> : <Maximize2 className="h-4 w-4" />}
          </Button>
          <Button
            variant="ghost"
            size="icon"
            className="h-8 w-8 text-muted-foreground hover:text-foreground"
            onClick={() => setIsOpen(false)}
          >
            <X className="h-4 w-4" />
          </Button>
        </div>
      </CardHeader>

      <CardContent
        ref={scrollRef}
        className="flex-1 overflow-y-auto p-4 space-y-4 bg-muted/20"
      >
        {messages.map((m, i) => (
          <div
            key={i}
            className={cn(
              "flex w-max max-w-[85%] flex-col gap-2 rounded-2xl px-4 py-2.5 text-sm my-1",
              m.role === "user"
                ? "ml-auto bg-primary text-primary-foreground rounded-br-none"
                : "bg-white border rounded-bl-none text-foreground shadow-sm"
            )}
          >
            {formatContent(m.content)}
          </div>
        ))}
        {isLoading && (
          <div className="flex w-max max-w-[85%] flex-col gap-2 rounded-2xl px-4 py-3 text-sm bg-white border rounded-bl-none shadow-sm">
            <span className="flex items-center gap-1 text-muted-foreground">
              <span className="animate-bounce delay-75">.</span>
              <span className="animate-bounce delay-150">.</span>
              <span className="animate-bounce delay-200">.</span>
            </span>
          </div>
        )}
      </CardContent>

      <CardFooter className="p-3 border-t bg-white shrink-0 pb-6 md:pb-3">
        <form
          onSubmit={handleSend}
          className="flex w-full items-center gap-2 relative shadow-sm rounded-full bg-muted/30 p-1"
        >
          <Input
            ref={inputRef}
            placeholder="Type a message..."
            value={input}
            onChange={(e) => setInput(e.target.value)}
            disabled={isLoading}
            className="flex-1 border-0 bg-transparent focus-visible:ring-0 focus-visible:ring-offset-0 px-4 h-10"
            autoComplete="off"
          />
          <Button
            type="submit"
            size="icon"
            disabled={!input.trim() || isLoading}
            className="h-10 w-10 shrink-0 rounded-full transition-transform active:scale-95 disabled:hover:scale-100"
          >
            {isLoading ? (
              <Loader2 className="h-4 w-4 text-white animate-spin" />
            ) : (
              <Send className="h-4 w-4 ml-0.5 text-white" />
            )}
            <span className="sr-only">Send message</span>
          </Button>
        </form>
      </CardFooter>
    </Card>
  )
}
