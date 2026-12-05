import {
  useEffect,
  useState,
  type ReactNode,
  type ButtonHTMLAttributes,
} from "react"
import { X, CheckCircle2, AlertCircle, Loader2, ImageOff } from "lucide-react"
import { useStore, type PubStatus, type Verification } from "../store"

export const cx = (...c: (string | false | undefined | null)[]) =>
  c.filter(Boolean).join(" ")

type BtnProps = ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: "primary" | "secondary" | "ghost" | "danger"
  size?: "sm" | "md"
}
export function Button({
  variant = "secondary",
  size = "md",
  className,
  ...p
}: BtnProps) {
  const v = {
    primary: "bg-brand text-white hover:bg-brand-dark disabled:bg-dusk",
    secondary:
      "bg-white text-ink border border-line hover:bg-brand-soft disabled:text-muted disabled:hover:bg-white",
    ghost: "text-brand hover:bg-brand-soft",
    danger: "bg-white text-bad border border-bad/30 hover:bg-bad-soft",
  }[variant]
  return (
    <button
      {...p}
      className={cx(
        "inline-flex items-center justify-center gap-2 rounded-lg font-semibold transition-colors whitespace-nowrap",
        size === "sm" ? "h-8 px-3 text-[13px]" : "h-10 px-4 text-sm",
        v,
        className,
      )}
    />
  )
}

const tone = {
  ok: "bg-ok-soft text-ok",
  warn: "bg-warn-soft text-warn",
  bad: "bg-bad-soft text-bad",
  neutral: "bg-[#e8eaf2] text-[#4a4f63]",
  brand: "bg-brand-soft text-brand",
}
export function Badge({
  t = "neutral",
  children,
}: {
  t?: keyof typeof tone
  children: ReactNode
}) {
  return (
    <span
      className={cx(
        "inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 text-xs font-semibold whitespace-nowrap",
        tone[t],
      )}
    >
      <span className="size-1.5 rounded-full bg-current" />
      {children}
    </span>
  )
}
export const VerBadge = ({ v }: { v: Verification }) => (
  <Badge t={v === "Verified" ? "ok" : v === "Pending" ? "warn" : "bad"}>
    {v}
  </Badge>
)
export const PubBadge = ({ s }: { s: PubStatus }) => (
  <Badge
    t={
      s === "Published"
        ? "brand"
        : s === "Draft"
          ? "neutral"
          : s === "Unpublished"
            ? "warn"
            : "neutral"
    }
  >
    {s}
  </Badge>
)

export function Card({
  title,
  desc,
  action,
  children,
  className,
}: {
  title?: string
  desc?: string
  action?: ReactNode
  children: ReactNode
  className?: string
}) {
  return (
    <section
      className={cx("rounded-xl border border-line bg-surface", className)}
    >
      {title && (
        <header className="flex items-start justify-between gap-3 border-b border-line px-5 py-4">
          <div>
            <h2 className="text-base font-semibold">{title}</h2>
            {desc && <p className="mt-0.5 text-[13px] text-muted">{desc}</p>}
          </div>
          {action}
        </header>
      )}
      <div className="p-5">{children}</div>
    </section>
  )
}

export function PageHeader({
  title,
  sub,
  actions,
  back,
}: {
  title: string
  sub?: string
  actions?: ReactNode
  back?: ReactNode
}) {
  return (
    <div className="mb-6">
      {back}
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h1 className="text-[28px] font-bold leading-tight">{title}</h1>
          {sub && <p className="mt-1 text-sm text-muted">{sub}</p>}
        </div>
        <div className="flex flex-wrap gap-2">{actions}</div>
      </div>
    </div>
  )
}

export function Field({
  label,
  hint,
  error,
  required,
  children,
  className,
}: {
  label: string
  hint?: string
  error?: string
  required?: boolean
  children: ReactNode
  className?: string
}) {
  return (
    <label className={cx("block", className)}>
      <span className="mb-1.5 block text-[13px] font-semibold">
        {label}
        {required && <span className="text-bad"> *</span>}
      </span>
      {children}
      {error ? (
        <span
          role="alert"
          className="mt-1.5 flex items-center gap-1 text-xs font-medium text-bad"
        >
          <AlertCircle size={13} />
          {error}
        </span>
      ) : (
        hint && <span className="mt-1.5 block text-xs text-muted">{hint}</span>
      )}
    </label>
  )
}
export const inputCls =
  "h-10 w-full rounded-lg border border-line bg-white px-3 text-sm placeholder:text-[#9096ab] hover:border-dusk focus:border-brand"
export const Input = (p: React.InputHTMLAttributes<HTMLInputElement>) => (
  <input {...p} className={cx(inputCls, p.className)} />
)
export const Select = (p: React.SelectHTMLAttributes<HTMLSelectElement>) => (
  <select {...p} className={cx(inputCls, "pr-8", p.className)} />
)
export const Textarea = (
  p: React.TextareaHTMLAttributes<HTMLTextAreaElement>,
) => (
  <textarea
    {...p}
    className={cx(inputCls, "h-auto min-h-20 py-2", p.className)}
  />
)

export function Chip({
  on,
  onClick,
  children,
}: {
  on: boolean
  onClick: () => void
  children: ReactNode
}) {
  return (
    <button
      type="button"
      aria-pressed={on}
      onClick={onClick}
      className={cx(
        "h-9 rounded-lg border px-3 text-[13px] font-semibold transition-colors",
        on
          ? "border-brand bg-brand-soft text-brand"
          : "border-line bg-white text-muted hover:border-dusk",
      )}
    >
      {on ? "✓ " : ""}
      {children}
    </button>
  )
}

export function Modal({
  open,
  onClose,
  title,
  children,
  footer,
  wide,
}: {
  open: boolean
  onClose: () => void
  title: string
  children: ReactNode
  footer?: ReactNode
  wide?: boolean
}) {
  useEffect(() => {
    if (!open) return
    const h = (e: KeyboardEvent) => e.key === "Escape" && onClose()
    window.addEventListener("keydown", h)
    return () => window.removeEventListener("keydown", h)
  }, [open, onClose])
  if (!open) return null
  return (
    <div
      className="fixed inset-0 z-50 flex items-end justify-center bg-ink/50 p-0 sm:items-center sm:p-4"
      onMouseDown={onClose}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-label={title}
        onMouseDown={(e) => e.stopPropagation()}
        className={cx(
          "flex max-h-[92vh] w-full flex-col rounded-t-2xl bg-white sm:rounded-2xl",
          wide ? "sm:max-w-3xl" : "sm:max-w-md",
        )}
      >
        <header className="flex items-center justify-between border-b border-line px-5 py-4">
          <h2 className="text-lg font-semibold">{title}</h2>
          <button
            onClick={onClose}
            aria-label="Close"
            className="rounded-md p-1 text-muted hover:bg-brand-soft"
          >
            <X size={18} />
          </button>
        </header>
        <div className="overflow-y-auto p-5">{children}</div>
        {footer && (
          <footer className="flex justify-end gap-2 border-t border-line px-5 py-3">
            {footer}
          </footer>
        )}
      </div>
    </div>
  )
}

export interface ConfirmSpec {
  title: string
  body: ReactNode
  confirm: string
  danger?: boolean
  run: () => void | Promise<void>
}
export function Confirm({
  spec,
  onClose,
}: {
  spec: ConfirmSpec | null
  onClose: () => void
}) {
  return (
    <Modal
      open={!!spec}
      onClose={onClose}
      title={spec?.title ?? ""}
      footer={
        <>
          <Button onClick={onClose}>Cancel</Button>
          <Button
            variant="primary"
            className={spec?.danger ? "bg-bad hover:bg-[#8e1d17]" : ""}
            onClick={() => {
              spec?.run()
              onClose()
            }}
          >
            {spec?.confirm}
          </Button>
        </>
      }
    >
      <div className="text-sm leading-relaxed text-muted">{spec?.body}</div>
    </Modal>
  )
}

export function Toasts() {
  const { toasts } = useStore()
  return (
    <div
      className="pointer-events-none fixed right-4 bottom-4 z-[60] flex flex-col gap-2"
      aria-live="polite"
    >
      {toasts.map((t) => (
        <div
          key={t.id}
          className={cx(
            "pointer-events-auto flex max-w-sm items-center gap-2 rounded-lg px-4 py-3 text-sm font-medium text-white shadow-lg",
            t.kind === "success" ? "bg-ink" : "bg-bad",
          )}
        >
          {t.kind === "success" ? (
            <CheckCircle2 size={18} className="text-[#7fe0aa]" />
          ) : (
            <AlertCircle size={18} />
          )}
          {t.text}
        </div>
      ))}
    </div>
  )
}

export function Empty({
  icon,
  title,
  body,
  action,
}: {
  icon: ReactNode
  title: string
  body: string
  action?: ReactNode
}) {
  return (
    <div className="flex flex-col items-center px-6 py-14 text-center">
      <div className="mb-3 grid size-12 place-items-center rounded-full bg-brand-soft text-brand">
        {icon}
      </div>
      <h3 className="text-base font-semibold">{title}</h3>
      <p className="mt-1 max-w-sm text-sm text-muted">{body}</p>
      {action && <div className="mt-4">{action}</div>}
    </div>
  )
}

export function Loading({ rows = 5 }: { rows?: number }) {
  return (
    <div className="space-y-3 p-5" aria-busy="true" aria-label="Loading">
      <div className="flex items-center gap-2 text-sm text-muted">
        <Loader2 size={16} className="animate-spin" />
        Loading…
      </div>
      {Array.from({ length: rows }).map((_, i) => (
        <div key={i} className="h-11 animate-pulse rounded-lg bg-[#eceff8]" />
      ))}
    </div>
  )
}
export function useLoading(ms = 450) {
  const [l, setL] = useState(true)
  useEffect(() => {
    const t = setTimeout(() => setL(false), ms)
    return () => clearTimeout(t)
  }, [ms])
  return l
}

export function Photo({ src, className }: { src?: string className?: string }) {
  const [bad, setBad] = useState(false)
  if (!src || bad)
    return (
      <div
        className={cx(
          "grid place-items-center bg-[#e6eaf6] text-dusk",
          className,
        )}
      >
        <ImageOff size={22} />
      </div>
    )
  return (
    <img
      src={src}
      alt=""
      onError={() => setBad(true)}
      className={cx("bg-[#e6eaf6] object-cover", className)}
    />
  )
}

export function MiniMap({
  lat,
  lng,
  className,
}: {
  lat: string
  lng: string
  className?: string
}) {
  const has = lat && lng
  return (
    <div
      className={cx(
        "relative overflow-hidden rounded-lg border border-line bg-[#e9eefb]",
        className,
      )}
      role="img"
      aria-label={has ? `Map location ${lat}, ${lng}` : "Map location not set"}
    >
      <svg
        className="absolute inset-0 size-full"
        preserveAspectRatio="none"
        viewBox="0 0 200 120"
      >
        <path
          d="M0 80 Q60 60 110 85 T200 60"
          stroke="#fff"
          strokeWidth="7"
          fill="none"
        />
        <path
          d="M70 0 Q80 50 60 120"
          stroke="#fff"
          strokeWidth="5"
          fill="none"
        />
        <path d="M140 0 L150 120" stroke="#fff" strokeWidth="3" fill="none" />
        <path d="M0 30 L200 40" stroke="#fff" strokeWidth="3" fill="none" />
        <rect x="150" y="70" width="40" height="30" rx="4" fill="#d3dcf5" />
        <rect x="8" y="88" width="46" height="26" rx="4" fill="#d3dcf5" />
      </svg>
      {has ? (
        <>
          <div className="absolute top-[42%] left-[52%] -translate-x-1/2 -translate-y-full">
            <svg width="30" height="38" viewBox="0 0 24 30">
              <path
                d="M12 0C5.4 0 0 5.2 0 11.7 0 20 12 30 12 30s12-10 12-18.3C24 5.2 18.6 0 12 0z"
                fill="#3d4b94"
              />
              <circle cx="12" cy="11.5" r="4.5" fill="#fff" />
            </svg>
          </div>
          <span className="absolute bottom-2 left-2 rounded bg-white/90 px-2 py-0.5 text-[11px] font-semibold text-muted">
            {lat}, {lng}
          </span>
        </>
      ) : (
        <span className="absolute inset-0 grid place-items-center text-xs font-semibold text-muted">
          Coordinates not set
        </span>
      )}
    </div>
  )
}
