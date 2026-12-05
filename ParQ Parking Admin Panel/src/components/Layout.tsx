import { useState } from "react"
import { NavLink, Outlet, useNavigate } from "react-router-dom"
import {
  LayoutDashboard,
  Car,
  Motorbike,
  Settings,
  LogOut,
  Menu,
  X,
} from "lucide-react"
import logo from "../assets/parq-logo.png"
import { Confirm, Toasts, cx, type ConfirmSpec } from "./ui"
import { useAuth } from "../auth"

const nav = [
  { to: "/", label: "Dashboard", icon: LayoutDashboard, end: true },
  { to: "/car-parkings", label: "Car Parkings", icon: Car },
  { to: "/bike-parkings", label: "Bike Parkings", icon: Motorbike },
  { to: "/settings", label: "Admin Settings", icon: Settings },
]

export default function Layout() {
  const [open, setOpen] = useState(false)
  const [confirm, setConfirm] = useState<ConfirmSpec | null>(null)
  const go = useNavigate()
  const { session, signOut } = useAuth()
  const email = session?.user.email ?? "ParQ administrator"
  const initials = email.slice(0, 2).toUpperCase()
  const logout = () =>
    setConfirm({
      title: "Log out?",
      body: "You will be signed out of the ParQ admin panel.",
      confirm: "Log out",
      run: async () => {
        await signOut()
        go("/login", { replace: true })
      },
    })

  const side = (
    <div className="flex h-full flex-col bg-gradient-to-b from-white via-[#e4ebfc] to-periwinkle px-4 py-5">
      <div className="mb-8 flex items-center justify-between px-2">
        <div>
          <img src={logo} alt="ParQ" className="h-9" />
          <p className="mt-1 text-[11px] font-semibold tracking-wider text-brand uppercase">
            Admin panel
          </p>
        </div>
        <button
          className="lg:hidden"
          onClick={() => setOpen(false)}
          aria-label="Close menu"
        >
          <X size={20} />
        </button>
      </div>
      <nav className="flex flex-col gap-1">
        {nav.map(({ to, label, icon: I, end }) => (
          <NavLink
            key={to}
            to={to}
            end={end}
            onClick={() => setOpen(false)}
            className={({ isActive }) =>
              cx(
                "flex h-11 items-center gap-3 rounded-lg px-3 text-sm font-semibold transition-colors",
                isActive
                  ? "bg-brand text-white"
                  : "text-charcoal hover:bg-white/70",
              )
            }
          >
            <I size={18} />
            {label}
          </NavLink>
        ))}
      </nav>
      <div className="mt-auto">
        <div className="mb-3 flex items-center gap-3 rounded-lg bg-white/70 p-3">
          <div className="grid size-9 place-items-center rounded-full bg-brand font-display text-sm font-bold text-white">
            {initials}
          </div>
          <div className="min-w-0">
            <p className="truncate text-sm font-semibold">{email}</p>
            <p className="truncate text-xs text-muted">ParQ administrator</p>
          </div>
        </div>
        <button
          onClick={logout}
          className="flex h-11 w-full items-center gap-3 rounded-lg px-3 text-sm font-semibold text-charcoal hover:bg-white/70"
        >
          <LogOut size={18} />
          Logout
        </button>
      </div>
    </div>
  )

  return (
    <div className="min-h-screen lg:grid lg:grid-cols-[256px_1fr]">
      <aside className="sticky top-0 hidden h-screen lg:block">{side}</aside>
      {open && (
        <div
          className="fixed inset-0 z-40 bg-ink/50 lg:hidden"
          onClick={() => setOpen(false)}
        >
          <aside className="h-full w-72" onClick={(e) => e.stopPropagation()}>
            {side}
          </aside>
        </div>
      )}
      <div className="min-w-0">
        <header className="sticky top-0 z-30 flex h-14 items-center gap-3 border-b border-line bg-white/90 px-4 backdrop-blur lg:hidden">
          <button
            onClick={() => setOpen(true)}
            aria-label="Open menu"
            className="rounded-md p-1.5 hover:bg-brand-soft"
          >
            <Menu size={20} />
          </button>
          <img src={logo} alt="ParQ" className="h-7" />
        </header>
        <main className="mx-auto max-w-[1200px] px-4 py-6 sm:px-8 sm:py-8">
          <Outlet />
        </main>
      </div>
      <Confirm spec={confirm} onClose={() => setConfirm(null)} />
      <Toasts />
    </div>
  )
}
