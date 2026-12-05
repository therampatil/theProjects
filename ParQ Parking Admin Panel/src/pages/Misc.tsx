import { useEffect, useState } from "react"
import { Navigate, useLocation, useNavigate } from "react-router-dom"
import { Button, Card, Field, Input, PageHeader } from "../components/ui"
import { useStore } from "../store"
import logo from "../assets/parq-logo.png"
import { supabase } from "../lib/supabase"
import { useAuth } from "../auth"

export function Settings() {
  const { notify } = useStore()
  return (
    <>
      <PageHeader title="Admin Settings" sub="Your administrator profile." />
      <Card title="Profile" className="max-w-2xl">
        <form
          className="grid gap-5 sm:grid-cols-2"
          onSubmit={(e) => {
            e.preventDefault()
            notify("success", "Profile saved")
          }}
        >
          <Field label="Full name">
            <Input defaultValue="Aarav Mehta" />
          </Field>
          <Field label="Role">
            <Input defaultValue="ParQ administrator" disabled />
          </Field>
          <Field label="Email" className="sm:col-span-2">
            <Input type="email" defaultValue="aarav@myparq.in" />
          </Field>
          <div className="sm:col-span-2">
            <Button variant="primary" type="submit">
              Save profile
            </Button>
          </div>
        </form>
      </Card>
    </>
  )
}

export function Login() {
  const go = useNavigate()
  const location = useLocation()
  const { session, loading } = useAuth()
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")
  const [error, setError] = useState("")
  const [submitting, setSubmitting] = useState(false)
  const destination = (location.state as { from?: string } | null)?.from ?? "/"

  useEffect(() => {
    if (session) go(destination, { replace: true })
  }, [destination, go, session])

  if (!loading && session) return <Navigate to={destination} replace />

  const submit = async (event: React.FormEvent) => {
    event.preventDefault()
    setError("")
    setSubmitting(true)
    const { error: signInError } = await supabase.auth.signInWithPassword({
      email: email.trim(),
      password,
    })
    if (signInError) {
      setError(
        signInError.message === "Invalid login credentials"
          ? "The email or password is incorrect."
          : signInError.message,
      )
      setSubmitting(false)
    }
  }

  return (
    <div className="grid min-h-screen place-items-center bg-gradient-to-br from-white via-periwinkle to-dusk p-4">
      <div className="w-full max-w-sm rounded-2xl bg-white p-8 shadow-xl">
        <img src={logo} alt="ParQ" className="mb-1 h-10" />
        <p className="mb-6 text-sm text-muted">
          Admin panel · authorised ParQ administrators only
        </p>
        <form className="space-y-4" onSubmit={submit}>
          <Field label="Email">
            <Input
              type="email"
              autoComplete="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
          </Field>
          <Field label="Password">
            <Input
              type="password"
              autoComplete="current-password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
          </Field>
          {error && (
            <p
              role="alert"
              className="rounded-lg bg-bad-soft px-3 py-2 text-sm font-medium text-bad"
            >
              {error}
            </p>
          )}
          <Button
            variant="primary"
            type="submit"
            className="w-full"
            disabled={submitting}
          >
            {submitting ? "Signing in…" : "Sign in"}
          </Button>
        </form>
      </div>
    </div>
  )
}
