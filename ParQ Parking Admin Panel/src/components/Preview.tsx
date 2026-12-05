import { useState } from "react"
import {
  Clock,
  MapPin,
  ShieldAlert,
  Navigation,
  Check,
  Phone,
  Play,
  BadgeCheck,
  Info,
  Film,
  Motorbike,
  Car,
} from "lucide-react"
import { Modal, Photo, Badge, cx } from "./ui"
import {
  coverOf,
  displayName,
  fmtDate,
  fmtDuration,
  hasCoords,
  priceSummary,
  type Authority,
} from "../store"

const mapsUrl = (a: Authority) =>
  `https://www.google.com/maps/dir/?api=1&destination=${a.lat},${a.lng}`
const nz = (s: string) => s.trim()

function Sec({ title, children }: { title: string children: React.ReactNode }) {
  return (
    <section className="border-t border-line px-4 py-4">
      <h4 className="mb-2 font-display text-[15px] font-bold">{title}</h4>
      {children}
    </section>
  )
}
const Unconfirmed = ({ children }: { children: React.ReactNode }) => (
  <p className="text-[13px] text-muted italic">{children}</p>
)

export function DriverCard({ a }: { a: Authority }) {
  const c = coverOf(a)
  return (
    <div className="overflow-hidden rounded-2xl border border-line bg-white shadow-sm">
      <Photo src={c?.src} className="h-36 w-full" />
      <div className="space-y-1.5 p-3.5">
        <div className="flex flex-wrap items-center gap-1.5">
          {a.vehicles.includes("Two-wheelers") && (
            <span className="inline-flex items-center gap-1 rounded bg-brand-soft px-1.5 py-0.5 text-[11px] font-semibold text-brand">
              <Motorbike size={11} /> 2W{a.cap2w ? ` · ${a.cap2w}` : ""}
            </span>
          )}
          {a.vehicles.includes("Cars") && (
            <span className="inline-flex items-center gap-1 rounded bg-slate-100 px-1.5 py-0.5 text-[11px] font-semibold text-slate-700">
              <Car size={11} /> Car{a.capCar ? ` · ${a.capCar}` : ""}
            </span>
          )}
        </div>
        <h3 className="text-base leading-tight font-bold">{displayName(a)}</h3>
        <p className="flex items-center gap-1 text-[13px] text-muted">
          <MapPin size={13} />
          {[a.pLocality, a.pCity].filter(Boolean).join(", ") || "Locality"}
        </p>
        <p className="text-[13px] font-semibold text-brand">
          {priceSummary(a)}
        </p>
      </div>
    </div>
  )
}

export function DriverListing({ a }: { a: Authority }) {
  const [open, setOpen] = useState(0)
  const [vid, setVid] = useState<string | null>(null)
  const img = a.images[open] ?? a.images[0]
  const videos = [...a.videos].sort((x, y) =>
    x.id === a.featuredVideoId ? -1 : y.id === a.featuredVideoId ? 1 : 0,
  )
  const playing = videos.find((v) => v.id === vid)
  const confirmedPrice = a.priceType === "paid" && a.priceConfirmed
  const closed = a.open24 ? [] : DAYS_ALL.filter((d) => !a.days.includes(d))
  const caps = [
    a.capTotal && `${a.capTotal} total`,
    a.cap2w && `${a.cap2w} two-wheeler`,
    a.capCar && `${a.capCar} car`,
  ].filter(Boolean)
  const rules = [
    ["Entry & exit", a.entryExit],
    ["Rules", a.rules],
    ["Max duration", a.maxDuration],
    ["Overnight", a.overnightRestrictions],
    [
      "Size / height",
      [a.maxHeight && `Max height ${a.maxHeight}`, a.sizeLimits]
        .filter(Boolean)
        .join(". "),
    ],
    ["Security", a.securityInstructions],
    ["Not allowed", a.prohibited],
  ].filter(([, v]) => nz(v))

  return (
    <div className="overflow-hidden rounded-[22px] border border-line bg-white shadow-sm">
      <div className="relative">
        <Photo src={img?.src} className="h-52 w-full" />
        {a.images.length > 1 && (
          <span className="absolute right-3 bottom-3 rounded-full bg-ink/75 px-2.5 py-1 text-xs font-semibold text-white">
            {open + 1} / {a.images.length}
          </span>
        )}
      </div>
      {a.images.length > 1 && (
        <div className="flex gap-1.5 overflow-x-auto px-4 pt-3">
          {a.images.map((im, i) => (
            <button
              key={im.id}
              type="button"
              aria-label={`Photo ${i + 1}`}
              onClick={() => setOpen(i)}
              className={cx(
                "shrink-0 overflow-hidden rounded-lg border-2",
                i === open ? "border-brand" : "border-transparent",
              )}
            >
              <Photo src={im.src} className="h-12 w-16" />
            </button>
          ))}
        </div>
      )}
      {img && (img.caption || img.category) && (
        <p className="px-4 pt-2 text-xs text-muted">
          {[img.category, img.caption].filter(Boolean).join(" — ")}
        </p>
      )}

      <div className="space-y-2 px-4 pt-4 pb-4">
        <div className="flex flex-wrap gap-1.5">
          {a.pCategory && <Badge t="brand">{a.pCategory}</Badge>}
          {a.access && <Badge>{a.access}</Badge>}
        </div>
        <h3 className="text-xl leading-tight font-bold">{displayName(a)}</h3>
        {a.pDescription && (
          <p className="text-sm text-charcoal">{a.pDescription}</p>
        )}
        <a
          href={hasCoords(a) ? mapsUrl(a) : undefined}
          target="_blank"
          rel="noreferrer"
          aria-disabled={!hasCoords(a)}
          className={cx(
            "mt-2 flex h-11 items-center justify-center gap-2 rounded-lg text-sm font-semibold",
            hasCoords(a)
              ? "bg-brand text-white hover:bg-brand-dark"
              : "bg-line text-muted",
          )}
        >
          <Navigation size={16} />
          {hasCoords(a)
            ? "Navigate to entrance"
            : "Navigation unavailable — no coordinates"}
        </a>
      </div>

      <div className="mx-4 mb-4 flex gap-2 rounded-lg bg-warn-soft p-3 text-[13px] leading-snug text-warn">
        <ShieldAlert size={16} className="mt-0.5 shrink-0" />
        <p>
          <b>Current availability has not been confirmed.</b> Spaces may be full
          when you arrive.
        </p>
      </div>

      <Sec title="Location & entrance">
        <p className="flex gap-1.5 text-sm">
          <MapPin size={15} className="mt-0.5 shrink-0 text-brand" />
          {[
            a.pAddress,
            a.pLocality && !a.pAddress.includes(a.pLocality) && a.pLocality,
          ]
            .filter(Boolean)
            .join(", ") || "Address not added"}
        </p>
        {nz(a.landmark) && (
          <p className="mt-1.5 text-[13px] text-muted">Near {a.landmark}</p>
        )}
        {(nz(a.entranceLocation) || nz(a.directions)) && (
          <div className="mt-2.5 rounded-lg bg-brand-soft p-3 text-[13px] text-brand-dark">
            {nz(a.entranceLocation) && (
              <p>
                <b>Entrance:</b> {a.entranceLocation}
              </p>
            )}
            {nz(a.directions) && <p className="mt-1">{a.directions}</p>}
          </div>
        )}
      </Sec>

      {videos.length > 0 && (
        <Sec title="Videos">
          <ul className="space-y-2.5">
            {videos.map((v) => (
              <li key={v.id}>
                <button
                  type="button"
                  onClick={() => setVid(v.id)}
                  className="flex w-full items-center gap-3 text-left"
                >
                  <span className="relative grid h-16 w-28 shrink-0 place-items-center overflow-hidden rounded-lg bg-ink">
                    {v.thumb ? (
                      <img
                        src={v.thumb}
                        alt=""
                        className="absolute inset-0 size-full object-cover"
                      />
                    ) : (
                      <Film size={20} className="text-white/60" />
                    )}
                    <span className="relative grid size-8 place-items-center rounded-full bg-white/95 text-brand">
                      <Play size={13} fill="currentColor" />
                    </span>
                  </span>
                  <span className="min-w-0">
                    <span className="block truncate text-sm font-semibold">
                      {v.title || "Parking video"}
                    </span>
                    <span className="block text-xs text-muted">
                      {v.duration > 0 && fmtDuration(v.duration)}
                      {v.description && ` · ${v.description}`}
                    </span>
                  </span>
                </button>
              </li>
            ))}
          </ul>
        </Sec>
      )}

      <Sec title="Vehicles supported">
        {a.vehicles.length ? (
          <div className="flex flex-wrap gap-2">
            {a.vehicles.map((v) => (
              <span
                key={v}
                className={cx(
                  "inline-flex items-center gap-1.5 rounded-lg px-2.5 py-1 text-xs font-semibold",
                  v === "Two-wheelers"
                    ? "bg-brand-soft text-brand"
                    : "bg-canvas text-charcoal",
                )}
              >
                {v === "Two-wheelers" ? (
                  <Motorbike size={14} className="text-brand" />
                ) : v === "Cars" || v === "SUVs" ? (
                  <Car size={14} className="text-slate-600" />
                ) : null}
                {v}
              </span>
            ))}
            {a.vehicles.includes("Other") && nz(a.otherVehicle) && (
              <Badge>{a.otherVehicle}</Badge>
            )}
          </div>
        ) : (
          <Unconfirmed>Not confirmed</Unconfirmed>
        )}
        {nz(a.accessConditions) && (
          <p className="mt-2 text-[13px] text-muted">{a.accessConditions}</p>
        )}
      </Sec>

      <Sec title="Capacity">
        {caps.length ? (
          <div className="space-y-2">
            <div className="grid grid-cols-2 gap-2 sm:grid-cols-3">
              {a.cap2w && (
                <div className="rounded-lg border border-line bg-brand-soft/40 p-2 text-center">
                  <span className="flex items-center justify-center gap-1 text-[11px] font-bold text-brand uppercase">
                    <Motorbike size={13} /> 2-Wheeler
                  </span>
                  <p className="mt-1 font-display text-lg font-bold text-ink">
                    {a.cap2w}
                    <span className="text-xs font-normal text-muted">
                      {" "}
                      bays
                    </span>
                  </p>
                </div>
              )}
              {a.capCar && (
                <div className="rounded-lg border border-line bg-slate-50 p-2 text-center">
                  <span className="flex items-center justify-center gap-1 text-[11px] font-bold text-slate-700 uppercase">
                    <Car size={13} /> Four-Wheeler
                  </span>
                  <p className="mt-1 font-display text-lg font-bold text-ink">
                    {a.capCar}
                    <span className="text-xs font-normal text-muted">
                      {" "}
                      bays
                    </span>
                  </p>
                </div>
              )}
              {a.capTotal && (
                <div className="rounded-lg border border-line bg-canvas p-2 text-center">
                  <span className="text-[11px] font-bold text-muted uppercase">
                    Total Capacity
                  </span>
                  <p className="mt-1 font-display text-lg font-bold text-ink">
                    {a.capTotal}
                    <span className="text-xs font-normal text-muted">
                      {" "}
                      bays
                    </span>
                  </p>
                </div>
              )}
            </div>
            {a.floors && (
              <p className="text-xs text-muted">
                Spread across {a.floors} level{a.floors === "1" ? "" : "s"}
              </p>
            )}
          </div>
        ) : (
          <Unconfirmed>Capacity not confirmed</Unconfirmed>
        )}
        {(nz(a.accessibleSpaces) || nz(a.reservedSpaces)) && (
          <p className="mt-1 text-[13px] text-muted">
            {[
              a.accessibleSpaces && `${a.accessibleSpaces} accessible`,
              a.reservedSpaces && `${a.reservedSpaces} reserved`,
            ]
              .filter(Boolean)
              .join(" · ")}
          </p>
        )}
      </Sec>

      <Sec title="Pricing & payment">
        {a.priceType === "unspecified" ? (
          <Unconfirmed>
            Pricing has not been confirmed. Charges may apply.
          </Unconfirmed>
        ) : a.priceType === "free" ? (
          <p className="text-sm font-semibold text-ok">Free parking</p>
        ) : (
          <>
            {a.prices.filter((p) => nz(p.amount)).length ? (
              <ul className="divide-y divide-line rounded-lg border border-line text-sm">
                {a.prices
                  .filter((p) => nz(p.amount))
                  .map((p) => (
                    <li
                      key={p.id}
                      className="flex items-center justify-between px-3 py-2"
                    >
                      <span className="flex items-center gap-1.5 font-medium">
                        {p.vehicle.toLowerCase().includes("two") ? (
                          <Motorbike size={14} className="text-brand" />
                        ) : p.vehicle.toLowerCase().includes("car") ? (
                          <Car size={14} className="text-slate-600" />
                        ) : null}
                        <span>
                          {p.vehicle}
                          {p.period && (
                            <span className="font-normal text-muted">
                              {" "}
                              · {p.period}
                            </span>
                          )}
                        </span>
                      </span>
                      <b className="font-semibold text-ink">₹{p.amount}</b>
                    </li>
                  ))}
              </ul>
            ) : (
              <Unconfirmed>Paid — rates not confirmed</Unconfirmed>
            )}
            {!confirmedPrice && a.prices.length > 0 && (
              <p className="mt-2 text-xs font-medium text-warn">
                Indicative rates — not confirmed by the operator. Actual charges
                may differ.
              </p>
            )}
          </>
        )}
        {nz(a.freeDuration) && (
          <p className="mt-2 text-[13px]">Free: {a.freeDuration}</p>
        )}
        {nz(a.extraCharges) && (
          <p className="mt-1 text-[13px] text-muted">{a.extraCharges}</p>
        )}
        {a.payments.length > 0 && (
          <p className="mt-2 text-[13px] text-muted">
            Accepts: {a.payments.join(", ")}
          </p>
        )}
        {nz(a.priceNotes) && (
          <p className="mt-1 text-[13px] text-muted">{a.priceNotes}</p>
        )}
      </Sec>

      <Sec title="Operating hours">
        <p className="flex items-center gap-1.5 text-sm font-medium">
          <Clock size={14} className="text-brand" />
          {a.open24 ? (
            "Open 24 hours"
          ) : a.open && a.close ? (
            `${a.open} – ${a.close}`
          ) : (
            <span className="font-normal text-muted italic">
              Hours not confirmed
            </span>
          )}
        </p>
        {a.days.length > 0 && (
          <p className="mt-1 text-[13px] text-muted">
            {a.days.length === 7 ? "Every day" : a.days.join(", ")}
            {closed.length > 0 &&
              a.days.length < 7 &&
              ` · Closed ${closed.join(", ")}`}
          </p>
        )}
        {a.overnight !== "unspecified" && (
          <p className="mt-1 text-[13px] text-muted">
            Overnight parking{" "}
            {a.overnight === "yes" ? "permitted" : "not permitted"}
          </p>
        )}
        {nz(a.entryRestrictions) && (
          <p className="mt-1 text-[13px] text-muted">{a.entryRestrictions}</p>
        )}
        {nz(a.holidayTimings) && (
          <p className="mt-1 text-[13px] text-muted">
            Holidays: {a.holidayTimings}
          </p>
        )}
      </Sec>

      {(a.facilities.length > 0 || nz(a.otherFacilities)) && (
        <Sec title="Facilities">
          <ul className="grid grid-cols-2 gap-x-3 gap-y-1.5 text-[13px]">
            {[
              ...a.facilities,
              ...(nz(a.otherFacilities) ? [a.otherFacilities] : []),
            ].map((f) => (
              <li key={f} className="flex items-start gap-1.5">
                <Check size={14} className="mt-0.5 shrink-0 text-ok" />
                {f}
              </li>
            ))}
          </ul>
        </Sec>
      )}

      {rules.length > 0 && (
        <Sec title="Rules & restrictions">
          <dl className="space-y-2 text-[13px]">
            {rules.map(([k, v]) => (
              <div key={k}>
                <dt className="font-semibold">{k}</dt>
                <dd className="text-charcoal">{v}</dd>
              </div>
            ))}
          </dl>
          {nz(a.disclaimer) && (
            <p className="mt-3 flex gap-1.5 rounded-lg bg-canvas p-2.5 text-xs text-muted">
              <Info size={13} className="mt-0.5 shrink-0" />
              {a.disclaimer}
            </p>
          )}
        </Sec>
      )}

      {a.showContactPublicly && (
        <Sec title="Operator">
          <p className="text-sm font-semibold">{a.name}</p>
          <p className="text-[13px] text-muted">
            {a.contact}
            {a.designation && `, ${a.designation}`}
          </p>
          <p className="mt-1.5 flex items-center gap-1.5 text-sm text-brand">
            <Phone size={14} />
            {a.phone}
          </p>
        </Sec>
      )}

      <div className="border-t border-line bg-canvas px-4 py-3 text-xs text-muted">
        {a.listingVerified ? (
          <p className="flex items-center gap-1.5 font-medium text-ok">
            <BadgeCheck size={14} />
            Information verified on {fmtDate(a.listingVerifiedOn)}
          </p>
        ) : (
          <p>Information not yet verified by ParQ.</p>
        )}
      </div>

      <Modal
        open={!!playing}
        onClose={() => setVid(null)}
        title={playing?.title || "Parking video"}
      >
        {playing && (
          <video
            src={playing.src}
            controls
            autoPlay
            playsInline
            className="w-full rounded-lg bg-ink"
          />
        )}
      </Modal>
    </div>
  )
}
const DAYS_ALL = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

export function PreviewModal({
  a,
  open,
  onClose,
}: {
  a: Authority
  open: boolean
  onClose: () => void
}) {
  return (
    <Modal open={open} onClose={onClose} title="Driver app preview">
      <p className="mb-3 text-[13px] text-muted">
        How this listing appears on the parking details page
        {a.status !== "Published" &&
          ` (currently ${a.status.toLowerCase()} — not visible to drivers)`}
        . Only confirmed information is shown.
      </p>
      <div className="mx-auto max-w-sm">
        <DriverListing a={a} />
      </div>
    </Modal>
  )
}
