import { Link, useNavigate } from "react-router-dom"
import {
  CheckCircle2,
  FileEdit,
  ShieldQuestion,
  Plus,
  ArrowRight,
  Motorbike,
  Car,
  Zap,
  ShieldCheck,
} from "lucide-react"
import {
  Button,
  Card,
  PageHeader,
  Loading,
  useLoading,
  VerBadge,
  PubBadge,
  Photo,
} from "../components/ui"
import {
  useStore,
  timeAgo,
  coverOf,
  displayName,
  parkingRateSummary,
} from "../store"

export default function Dashboard() {
  const { carParkings, bikeParkings, activity } = useStore()
  const go = useNavigate()
  const loading = useLoading(350)

  const publishedCars = carParkings.filter(
    (p) => p.status === "Published",
  ).length
  const publishedBikes = bikeParkings.filter(
    (p) => p.status === "Published",
  ).length
  const pendingCars = carParkings.filter(
    (p) => p.verification === "Pending" || p.verification === "Unverified",
  ).length
  const pendingBikes = bikeParkings.filter(
    (p) => p.verification === "Pending" || p.verification === "Unverified",
  ).length

  const totalCarBays = carParkings.reduce(
    (sum, c) => sum + (Number(c.carCapacity) || 0),
    0,
  )
  const totalBikeBays = bikeParkings.reduce(
    (sum, b) => sum + (Number(b.bikeCapacity) || 0),
    0,
  )

  const stats = [
    {
      label: "Car Parkings (4W)",
      v: carParkings.length,
      icon: Car,
      to: "/car-parkings",
      sub: `${totalCarBays.toLocaleString()} car bays`,
    },
    {
      label: "Bike Parkings (2W)",
      v: bikeParkings.length,
      icon: Motorbike,
      to: "/bike-parkings",
      sub: `${totalBikeBays.toLocaleString()} bike bays`,
    },
    {
      label: "Published Locations",
      v: publishedCars + publishedBikes,
      icon: CheckCircle2,
      to: "/car-parkings?status=Published",
      sub: `${publishedCars} cars · ${publishedBikes} bikes`,
    },
    {
      label: "Pending Verification",
      v: pendingCars + pendingBikes,
      icon: ShieldQuestion,
      to: "/car-parkings?ver=Pending",
      sub: `${pendingCars} cars · ${pendingBikes} bikes`,
    },
  ]

  return (
    <>
      <PageHeader
        title="Dashboard"
        sub="ParQ Parking Registry overview with separated Car & Bike registries."
        actions={
          <div className="flex flex-wrap items-center gap-2">
            <Button variant="primary" onClick={() => go("/car-parkings/new")}>
              <Car size={16} />
              <Plus size={14} className="-ml-1" />
              Register Car Parking
            </Button>
            <Button
              variant="secondary"
              onClick={() => go("/bike-parkings/new")}
            >
              <Motorbike size={16} />
              <Plus size={14} className="-ml-1" />
              Register Bike Parking
            </Button>
          </div>
        }
      />

      {/* Top Level Key Statistics */}
      <div className="grid grid-cols-2 gap-3 lg:grid-cols-4">
        {stats.map((s) => (
          <Link
            key={s.label}
            to={s.to}
            className="group rounded-xl border border-line bg-white p-4 transition-colors hover:border-brand"
          >
            <div className="flex items-center justify-between text-muted">
              <s.icon size={20} className="text-brand" />
              <ArrowRight
                size={14}
                className="opacity-0 group-hover:opacity-100 transition-opacity"
              />
            </div>
            <p className="mt-3 font-display text-4xl font-bold text-ink">
              {s.v}
            </p>
            <p className="mt-1 text-sm font-semibold text-charcoal">
              {s.label}
            </p>
            <p className="text-xs text-muted mt-0.5">{s.sub}</p>
          </Link>
        ))}
      </div>

      {/* Two Distinct Parking Registry Tables: Car vs Bike */}
      <div className="mt-8 grid gap-6 xl:grid-cols-2">
        {/* Table 1: Car Parkings Table */}
        <div className="rounded-2xl border border-line bg-white shadow-sm overflow-hidden flex flex-col">
          <div className="p-4 border-b border-line flex items-center justify-between bg-slate-50/60">
            <div className="flex items-center gap-2.5">
              <span className="grid size-9 place-items-center rounded-lg bg-slate-800 text-white">
                <Car size={18} />
              </span>
              <div>
                <h3 className="font-display font-bold text-base text-ink">
                  Car Parkings Table
                </h3>
                <p className="text-xs text-muted">
                  Table:{" "}
                  <code className="text-slate-600 bg-slate-200/60 px-1 py-0.5 rounded">
                    car_parkings
                  </code>{" "}
                  ({carParkings.length} records · {totalCarBays} bays)
                </p>
              </div>
            </div>
            <div className="flex items-center gap-1.5">
              <Link to="/car-parkings/new">
                <Button size="sm" variant="ghost">
                  <Plus size={14} />
                  Add Car
                </Button>
              </Link>
              <Link to="/car-parkings">
                <Button size="sm">View Table</Button>
              </Link>
            </div>
          </div>

          <div className="p-0 divide-y divide-line flex-1">
            {loading ? (
              <Loading rows={3} />
            ) : carParkings.length === 0 ? (
              <p className="p-6 text-sm text-center text-muted">
                No car parkings registered yet.
              </p>
            ) : (
              carParkings.slice(0, 4).map((p) => (
                <div
                  key={p.id}
                  className="p-3.5 flex items-center justify-between gap-3 hover:bg-canvas/60"
                >
                  <div className="flex items-center gap-3 min-w-0">
                    <Photo
                      src={coverOf(p)?.src}
                      className="size-10 shrink-0 rounded-lg"
                    />
                    <div className="min-w-0">
                      <Link
                        to={`/car-parkings/${p.id}`}
                        className="font-semibold text-sm text-charcoal truncate block hover:text-brand"
                      >
                        {displayName(p)}
                      </Link>
                      <p className="text-xs text-muted truncate">
                        {p.pLocality || p.locality} ·{" "}
                        {p.carCapacity
                          ? `${p.carCapacity} car bays`
                          : "Capacity unknown"}{" "}
                        · {parkingRateSummary(p)}
                      </p>
                    </div>
                  </div>
                  <div className="flex shrink-0 items-center gap-2">
                    {p.evCarCharging && (
                      <span className="rounded bg-emerald-50 px-1.5 py-0.5 text-[11px] font-semibold text-emerald-700 flex items-center gap-0.5">
                        <Zap size={11} />
                        EV
                      </span>
                    )}
                    <PubBadge s={p.status} />
                  </div>
                </div>
              ))
            )}
          </div>
          <div className="p-3 bg-canvas/40 border-t border-line text-right">
            <Link
              to="/car-parkings"
              className="text-xs font-semibold text-brand hover:underline inline-flex items-center gap-1"
            >
              Browse all {carParkings.length} car parkings{" "}
              <ArrowRight size={13} />
            </Link>
          </div>
        </div>

        {/* Table 2: Bike Parkings Table */}
        <div className="rounded-2xl border border-line bg-white shadow-sm overflow-hidden flex flex-col">
          <div className="p-4 border-b border-line flex items-center justify-between bg-blue-50/50">
            <div className="flex items-center gap-2.5">
              <span className="grid size-9 place-items-center rounded-lg bg-brand text-white">
                <Motorbike size={18} />
              </span>
              <div>
                <h3 className="font-display font-bold text-base text-ink">
                  Bike Parkings Table
                </h3>
                <p className="text-xs text-muted">
                  Table:{" "}
                  <code className="text-brand bg-brand-soft px-1 py-0.5 rounded">
                    bike_parkings
                  </code>{" "}
                  ({bikeParkings.length} records · {totalBikeBays} bays)
                </p>
              </div>
            </div>
            <div className="flex items-center gap-1.5">
              <Link to="/bike-parkings/new">
                <Button size="sm" variant="ghost">
                  <Plus size={14} />
                  Add Bike
                </Button>
              </Link>
              <Link to="/bike-parkings">
                <Button size="sm">View Table</Button>
              </Link>
            </div>
          </div>

          <div className="p-0 divide-y divide-line flex-1">
            {loading ? (
              <Loading rows={3} />
            ) : bikeParkings.length === 0 ? (
              <p className="p-6 text-sm text-center text-muted">
                No bike parkings registered yet.
              </p>
            ) : (
              bikeParkings.slice(0, 4).map((p) => (
                <div
                  key={p.id}
                  className="p-3.5 flex items-center justify-between gap-3 hover:bg-canvas/60"
                >
                  <div className="flex items-center gap-3 min-w-0">
                    <Photo
                      src={coverOf(p)?.src}
                      className="size-10 shrink-0 rounded-lg"
                    />
                    <div className="min-w-0">
                      <Link
                        to={`/bike-parkings/${p.id}`}
                        className="font-semibold text-sm text-charcoal truncate block hover:text-brand"
                      >
                        {displayName(p)}
                      </Link>
                      <p className="text-xs text-muted truncate">
                        {p.pLocality || p.locality} ·{" "}
                        {p.bikeCapacity
                          ? `${p.bikeCapacity} bike bays`
                          : "Capacity unknown"}{" "}
                        · {parkingRateSummary(p)}
                      </p>
                    </div>
                  </div>
                  <div className="flex shrink-0 items-center gap-2">
                    {p.helmetStorage && (
                      <span className="rounded bg-blue-50 px-1.5 py-0.5 text-[11px] font-semibold text-blue-700 flex items-center gap-0.5">
                        <ShieldCheck size={11} />
                        Lockers
                      </span>
                    )}
                    <PubBadge s={p.status} />
                  </div>
                </div>
              ))
            )}
          </div>
          <div className="p-3 bg-canvas/40 border-t border-line text-right">
            <Link
              to="/bike-parkings"
              className="text-xs font-semibold text-brand hover:underline inline-flex items-center gap-1"
            >
              Browse all {bikeParkings.length} bike parkings{" "}
              <ArrowRight size={13} />
            </Link>
          </div>
        </div>
      </div>

      {/* Activity and Verification */}
      <div className="mt-8 grid gap-6 lg:grid-cols-[1.4fr_1fr]">
        <Card
          title="Recent Activity"
          desc="Audit trail of parking records across Car and Bike tables"
        >
          {loading ? (
            <Loading rows={4} />
          ) : (
            <ul className="-my-2 divide-y divide-line">
              {activity.slice(0, 6).map((a) => (
                <li key={a.id}>
                  <Link
                    to={a.link}
                    className="flex items-center gap-3 py-3 hover:text-brand"
                  >
                    <span className="grid size-8 shrink-0 place-items-center rounded-lg bg-brand-soft text-brand">
                      {a.link.includes("bike") ? (
                        <Motorbike size={15} />
                      ) : (
                        <Car size={15} />
                      )}
                    </span>
                    <span className="min-w-0 flex-1 text-sm font-medium">
                      {a.text}
                    </span>
                    <span className="shrink-0 text-xs text-muted">
                      {timeAgo(a.at)}
                    </span>
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </Card>

        <div className="space-y-6">
          <Card
            title="Needs Verification"
            desc="Listings waiting for agreement confirmation before publish"
          >
            <ul className="space-y-3">
              {[...carParkings, ...bikeParkings]
                .filter(
                  (p) =>
                    (!p.listingVerified || p.verification !== "Verified") &&
                    p.status !== "Archived",
                )
                .slice(0, 4)
                .map((p) => (
                  <li key={p.id}>
                    <Link
                      to={
                        p.id.startsWith("bike_")
                          ? `/bike-parkings/${p.id}`
                          : `/car-parkings/${p.id}`
                      }
                      className="flex items-center justify-between gap-2 hover:text-brand"
                    >
                      <span className="min-w-0">
                        <span className="block truncate text-sm font-semibold flex items-center gap-1">
                          {p.id.startsWith("bike_") ? (
                            <Motorbike
                              size={13}
                              className="text-brand shrink-0"
                            />
                          ) : (
                            <Car
                              size={13}
                              className="text-slate-700 shrink-0"
                            />
                          )}
                          {displayName(p)}
                        </span>
                        <span className="text-xs text-muted">
                          {p.pLocality || p.locality}
                        </span>
                      </span>
                      <span className="flex shrink-0 flex-col items-end gap-1">
                        <VerBadge v={p.verification} />
                        <PubBadge s={p.status} />
                      </span>
                    </Link>
                  </li>
                ))}
              {[...carParkings, ...bikeParkings].filter(
                (p) =>
                  (!p.listingVerified || p.verification !== "Verified") &&
                  p.status !== "Archived",
              ).length === 0 && (
                <p className="text-sm text-muted">
                  All active car and bike parkings are verified.
                </p>
              )}
            </ul>
          </Card>
        </div>
      </div>
    </>
  )
}
