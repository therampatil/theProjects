import { createClient } from "@supabase/supabase-js"
import { projectId, publicAnonKey } from "../../utils/supabase/info"

const supabaseUrl =
  (import.meta.env.VITE_SUPABASE_URL as string | undefined) ||
  `https://${projectId}.supabase.co`
const supabaseAnonKey =
  (import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined) ||
  publicAnonKey
const functionName =
  (import.meta.env.VITE_SUPABASE_FUNCTION_NAME as string | undefined) ||
  "make-server-8e5251cb"

export const supabase = createClient(supabaseUrl, supabaseAnonKey)

export const serverUrl = `${supabaseUrl}/functions/v1/${functionName}`

export async function serverFetch<T = unknown>(
  path: string,
  init: RequestInit = {},
): Promise<T> {
  const { data } = await supabase.auth.getSession()
  const token = data.session?.access_token
  if (!token) throw new Error("Your session has expired. Please sign in again.")

  const response = await fetch(serverUrl + path, {
    ...init,
    headers: {
      Authorization: `Bearer ${token}`,
      ...(init.body && !(init.body instanceof FormData)
        ? { "Content-Type": "application/json" }
        : {}),
      ...init.headers,
    },
  })
  const payload = await response.json().catch(() => ({}))
  if (!response.ok) {
    throw new Error(payload.error || `Request failed (${response.status})`)
  }
  return payload
}
