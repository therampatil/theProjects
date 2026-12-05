import { useState } from "react"
import { Link, useNavigate, useSearchParams, useParams } from "react-router-dom"
import {
  Plus,
  Search,
  Motorbike,
  ChevronLeft,
  Pencil,
  Power,
  Mail,
  Phone,
  MapPin,
  User,
  Upload,
  EyeOff,
  Archive,
  Globe,
  CheckCircle2,
  Circle,
  Film,
  ImageIcon,
  ShieldCheck,
  Zap,
} from "lucide-react"
import {
  Badge,
  Button,
  Card,
  Confirm,
  Empty,
  Input,
  Loading,
  PageHeader,
  Photo,
  Select,
  VerBadge,
  PubBadge,
  useLoading,
  type ConfirmSpec,
} from "../components/ui"
import { DriverListing } from "../components/Preview"
import {
  VERIFICATIONS,
  coverOf,
  displayName,
  fmtDate,
  parkingRateSummary,
  publishBlockers,
  useStore,
  type PubStatus,
  type BikeParking,
} from "../store"

const ActiveBadge = ({ a }: { a: boolean }) => (
  <Badge t={a ? "ok" : "neutral"}>{a ? "Active" : "Inactive"}</Badge>
)
const STATUSES: PubStatus[] = ["Draft", "Published", "Unpublished", "Archived"]

export function BikeParkingList() {
  const { bikeParkings } = useStore()
  const [params, setParams] = useSearchParams()
  const [q, setQ] = useState("")
  const loading = useLoading()
  const status = params.get("status") ?? ""
  const ver = params.get("ver") ?? ""
  const setP = (k: string, v: string) => {
    const n = new URLSearchParams(params)
    v ? n.set(k, v) : n.delete(k)
    setParams(n, { replace: true })
  }

  const list = bikeParkings.filter((a) => {
    const matchesQ = (displayName(a) + a.name + a.pLocality)
      .toLowerCase()
      .includes(q.toLowerCase())
    const matchesStatus = !status || a.status === status
    const matchesVer = !ver || a.verification === ver
    return matchesQ && matchesStatus && matchesVer
  })

  return (
    <>
      <PageHeader
        title="Bike Parkings"
        sub="Directory and registration table for two-wheelers, motorcycles, and electric scooter parking facilities."
        actions={
          <div className="flex items-center gap-2">
            <Link to="/car-parkings">
              <Button variant="secondary">Go to Car Parkings</Button>
            </Link>
            <Link to="/bike-parkings/new">
              <Button variant="primary">
                <Plus size={16} />
                Register Bike Parking
              </Button>
            </Link>
          </div>
        }
      />
      <Card className="overflow-hidden [&>div]:p-0">
        <div className="flex flex-wrap gap-3 border-b border-line p-4">
          <div className="relative min-w-60 flex-1 sm:max-w-sm">
            <Search size={16} className="absolute top-3 left-3 text-muted" />
            <Input
              aria-label="Search bike parkings"
              placeholder="Search by parking name, authority or locality"
              className="pl-9"
              value={q}
              onChange={(e) => setQ(e.target.value)}
            />
          </div>
          <Select
            aria-label="Filter by publication status"
            className="w-44"
            value={status}
            onChange={(e) => setP("status", e.target.value)}
          >
            <option value="">All statuses</option>
            {STATUSES.map((s) => (
              <option key={s}>{s}</option>
            ))}
          </Select>
          <Select
            aria-label="Filter by verification"
            className="w-44"
            value={ver}
            onChange={(e) => setP("ver", e.target.value)}
          >
            <option value="">All verification</option>
            {VERIFICATIONS.map((s) => (
              <option key={s}>{s}</option>
            ))}
          </Select>
        </div>
        {loading ? (
          <Loading />
        ) : list.length === 0 ? (
          <Empty
            icon={<Motorbike />}
            title="No bike parkings found"
            body={
              q || status || ver
                ? "Nothing matches the current search or filters."
                : "Register your first bike parking to begin."
            }
            action={
              <Button
                onClick={() => {
                  setQ("")
                  setParams({})
                }}
              >
                Clear filters
              </Button>
            }
          />
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full min-w-[960px] text-left text-sm">
              <thead className="bg-canvas text-xs tracking-wide text-muted uppercase">
                <tr>
                  {[
                    "Bike Parking & Location",
                    "Operator / Category",
                    "2W Capacity",
                    "Tariff",
                    "Features",
                    "Verification",
                    "Listing",
                    "Account",
                    "",
                  ].map((h) => (
                    <th key={h} className="px-4 py-3 font-semibold">
                      {h}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-line">
                {list.map((a) => (
                  <tr key={a.id} className="hover:bg-canvas/70">
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-3">
                        <Photo
                          src={coverOf(a)?.src}
                          className="size-11 shrink-0 rounded-lg"
                        />
                        <div className="min-w-0">
                          <Link
                            to={`/bike-parkings/${a.id}`}
                            className="font-semibold text-charcoal hover:text-brand flex items-center gap-1.5"
                          >
                            <Motorbike
                              size={14}
                              className="text-brand shrink-0"
                            />
                            <span className="truncate">{displayName(a)}</span>
                          </Link>
                          <p className="truncate text-xs text-muted">
                            {displayName(a) !== a.name && `${a.name} · `}
                            {a.pLocality || a.locality}, {a.pCity || a.city}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-muted">{a.category}</td>
                    <td className="px-4 py-3">
                      <span className="inline-flex items-center gap-1 rounded bg-brand-soft px-2 py-0.5 text-xs font-semibold text-brand">
                        <Motorbike size={12} />{" "}
                        {a.bikeCapacity
                          ? `${a.bikeCapacity} bike bays`
                          : "Unknown"}
                      </span>
                      {a.floors && (
                        <span className="block text-[11px] text-muted mt-0.5">
                          {a.floors} level{a.floors === "1" ? "" : "s"}
                        </span>
                      )}
                    </td>
                    <td className="px-4 py-3 text-xs font-medium text-charcoal">
                      {parkingRateSummary(a)}
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex flex-wrap gap-1">
                        {a.helmetStorage && (
                          <span className="inline-flex items-center gap-0.5 rounded bg-blue-50 px-1.5 py-0.5 text-[11px] font-medium text-blue-700">
                            <ShieldCheck size={11} />
                            Lockers
                          </span>
                        )}
                        {a.evBikeCharging && (
                          <span className="inline-flex items-center gap-0.5 rounded bg-emerald-50 px-1.5 py-0.5 text-[11px] font-medium text-emerald-700">
                            <Zap size={11} />
                            2W EV
                          </span>
                        )}
                        {a.coveredShed && (
                          <span className="rounded bg-slate-100 px-1.5 py-0.5 text-[11px] text-slate-700">
                            Covered
                          </span>
                        )}
                      </div>
                    </td>
                    <td className="px-4 py-3">
                      <VerBadge v={a.verification} />
                    </td>
                    <td className="px-4 py-3">
                      <PubBadge s={a.status} />
                    </td>
                    <td className="px-4 py-3">
                      <ActiveBadge a={a.active} />
                    </td>
                    <td className="px-4 py-3 text-right">
                      <Link to={`/bike-parkings/${a.id}/edit`}>
                        <Button size="sm" variant="ghost">
                          Edit
                        </Button>
                      </Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </>
  )
}

const Row = ({ l, children }: { l: string children: React.ReactNode }) => (
  <div className="grid gap-1 py-3 sm:grid-cols-[160px_1fr] sm:gap-4">
    <dt className="text-[13px] text-muted">{l}</dt>
    <dd className="text-sm font-medium break-words">
      {children || <span className="font-normal text-muted">—</span>}
    </dd>
  </div>
)

export function BikeParkingDetail() {
  const { id } = useParams()
  const { bikeParkings, toggleBikeParking, setBikeParkingStatus, notify } =
    useStore()
  const go = useNavigate()
  const [confirm, setConfirm] = useState<ConfirmSpec | null>(null)
  const a = bikeParkings.find((x) => x.id === id)

  if (!a) {
    return (
      <Empty
        icon={<Motorbike />}
        title="Bike parking not found"
        body="It may have been removed or registered in car parkings."
        action={
          <Link to="/bike-parkings">
            <Button>Back to bike parkings</Button>
          </Link>
        }
      />
    )
  }

  const blockers = publishBlockers(a)
  const ready = blockers.length === 0

  const publish = () =>
    ready
      ? setConfirm({
          title: "Publish bike parking listing?",
          confirm: "Publish",
          body: "This two-wheeler parking location becomes visible to riders in the ParQ app. Availability is shown as unconfirmed.",
          run: () => {
            setBikeParkingStatus(a.id, "Published")
            notify("success", "Bike parking published")
          },
        })
      : notify("error", `Cannot publish: ${blockers[0].toLowerCase()}`)

  const unpublish = () =>
    setConfirm({
      title: "Unpublish bike listing?",
      confirm: "Unpublish",
      danger: true,
      body: "Riders will no longer see this bike parking listing.",
      run: () => {
        setBikeParkingStatus(a.id, "Unpublished")
        notify("success", "Listing unpublished")
      },
    })

  const archive = () =>
    setConfirm({
      title: "Archive bike listing?",
      confirm: "Archive",
      danger: true,
      body: "Archived records are hidden from riders and active views.",
      run: () => {
        setBikeParkingStatus(a.id, "Archived")
        notify("success", "Listing archived")
      },
    })

  const toggle = () =>
    setConfirm(
      a.active
        ? {
            title: "Deactivate bike parking?",
            danger: true,
            confirm: "Deactivate",
            body: (
              <>
                Deactivating <b>{displayName(a)}</b>{" "}
                {a.status === "Published"
                  ? "will unpublish its listing so riders no longer see it."
                  : "keeps its listing hidden from riders."}
              </>
            ),
            run: () => {
              toggleBikeParking(a.id)
              notify("success", "Bike parking deactivated")
            },
          }
        : {
            title: "Activate bike parking?",
            confirm: "Activate",
            body: "The listing stays unpublished until you publish it again.",
            run: () => {
              toggleBikeParking(a.id)
              notify("success", "Bike parking activated")
            },
          },
    )

  const steps = [
    ["Authority verified", a.verification === "Verified"],
    ["Permission to publish confirmed", a.permissionToPublish],
    [
      "Parking details complete (name, address)",
      !!a.pName.trim() && !!a.pAddress.trim() && !!a.pLocality.trim(),
    ],
    ["Two-wheeler capacity entered", !!a.bikeCapacity],
    ["Map coordinates set", !!a.lat && !!a.lng],
    ["At least one image uploaded", a.images.length > 0],
    ["Information & media verified", a.listingVerified],
    ["Account active", a.active],
  ] as const

  return (
    <>
      <PageHeader
        title={displayName(a)}
        sub={`🏍️ Bike Parking · ${a.category} · Updated ${fmtDate(a.updatedAt)}`}
        back={
          <Link
            to="/bike-parkings"
            className="mb-3 inline-flex items-center gap-1 text-sm font-semibold text-brand"
          >
            <ChevronLeft size={16} />
            Bike Parkings
          </Link>
        }
        actions={
          <>
            <Button
              variant={a.active ? "danger" : "secondary"}
              onClick={toggle}
            >
              <Power size={16} />
              {a.active ? "Deactivate" : "Activate"}
            </Button>
            <Button onClick={() => go(`/bike-parkings/${a.id}/edit`)}>
              <Pencil size={16} />
              Edit
            </Button>
            {a.status === "Published" ? (
              <Button variant="danger" onClick={unpublish}>
                <EyeOff size={16} />
                Unpublish
              </Button>
            ) : (
              a.status !== "Archived" && (
                <Button variant="primary" onClick={publish}>
                  <Upload size={16} />
                  Publish
                </Button>
              )
            )}
            {a.status !== "Archived" && (
              <Button variant="danger" onClick={archive}>
                <Archive size={16} />
                Archive
              </Button>
            )}
          </>
        }
      />

      <div className="mb-6 flex flex-wrap items-center gap-x-6 gap-y-2 rounded-xl border border-line bg-white px-5 py-3.5">
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Type:</span>
          <Badge t="brand">🏍️ Bike Parking</Badge>
        </div>
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Verification:</span>
          <VerBadge v={a.verification} />
        </div>
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Listing:</span>
          <PubBadge s={a.status} />
        </div>
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Account:</span>
          <ActiveBadge a={a.active} />
        </div>
        <p className="text-[13px] text-muted">
          {a.status === "Published"
            ? "Visible to riders in ParQ app."
            : "Not visible to riders."}
        </p>
      </div>

      <div className="grid items-start gap-6 xl:grid-cols-[1.35fr_1fr]">
        <div className="space-y-6">
          {a.status !== "Published" && a.status !== "Archived" && (
            <Card
              title="Publish readiness"
              desc={
                ready
                  ? "Everything is in place — you can publish."
                  : `${blockers.length} item${
                      blockers.length > 1 ? "s" : ""
                    } to resolve before publishing`
              }
              action={
                <Link to={`/bike-parkings/${a.id}/edit`}>
                  <Button size="sm">Edit record</Button>
                </Link>
              }
            >
              <ul className="grid gap-2 sm:grid-cols-2">
                {steps.map(([l, ok]) => (
                  <li key={l} className="flex items-start gap-2 text-sm">
                    {ok ? (
                      <CheckCircle2
                        size={17}
                        className="mt-0.5 shrink-0 text-ok"
                      />
                    ) : (
                      <Circle size={17} className="mt-0.5 shrink-0 text-dusk" />
                    )}
                    <span className={ok ? "text-muted" : "font-medium"}>
                      {l}
                    </span>
                  </li>
                ))}
              </ul>
            </Card>
          )}

          <Card title="Two-Wheeler Parking Facility">
            <dl className="-my-3 divide-y divide-line">
              <Row l="Parking name">{a.pName}</Row>
              <Row l="Category & Access">
                {[a.pCategory, a.access].filter(Boolean).join(" · ")}
              </Row>
              <Row l="Address">{a.pAddress}</Row>
              <Row l="Coordinates">
                {a.lat && a.lng ? (
                  <a
                    href={`https://www.google.com/maps/dir/?api=1&destination=${a.lat},${a.lng}`}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1.5 text-brand hover:underline font-semibold"
                    title="Open coordinates in Google Maps"
                  >
                    <MapPin size={14} className="shrink-0" />
                    <span>
                      {a.lat}, {a.lng}
                    </span>
                    <span className="text-xs font-normal text-muted">
                      (Open Directions in Google Maps ↗)
                    </span>
                  </a>
                ) : (
                  <span className="text-bad font-normal">
                    Missing coordinates
                  </span>
                )}
              </Row>
              <Row l="Two-wheeler bays">
                <span className="inline-flex items-center gap-1.5 rounded bg-brand-soft px-2.5 py-1 text-sm font-bold text-brand">
                  <Motorbike size={15} />{" "}
                  {a.bikeCapacity
                    ? `${a.bikeCapacity} bike bays`
                    : "Not specified"}
                </span>
                {a.floors && (
                  <span className="text-xs text-muted ml-2">
                    across {a.floors} levels
                  </span>
                )}
              </Row>
              <Row l="Helmet storage & Lockers">
                {a.helmetStorage ? (
                  <span className="inline-flex items-center gap-1 text-ok font-medium">
                    <ShieldCheck size={14} /> Available{" "}
                    {a.helmetLockerCount ? `(${a.helmetLockerCount})` : ""}
                  </span>
                ) : (
                  "Not available"
                )}
              </Row>
              <Row l="EV 2W Charging">
                {a.evBikeCharging
                  ? `Available (${a.evBikeSpots || "dedicated charging spots"})`
                  : "Not available"}
              </Row>
              <Row l="Pricing">{parkingRateSummary(a)}</Row>
              <Row l="Operating hours">
                {a.open24
                  ? "Open 24 hours"
                  : a.open && a.close && `${a.open} – ${a.close}`}
                {a.days.length > 0 && (
                  <span className="font-normal text-muted">
                    {" "}
                    · {a.days.length === 7 ? "Every day" : a.days.join(", ")}
                  </span>
                )}
              </Row>
              <Row l="Facilities">{a.facilities.join(", ")}</Row>
              <Row l="Media">
                <span className="flex gap-4">
                  <span className="flex items-center gap-1.5">
                    <ImageIcon size={14} />
                    {a.images.length} image{a.images.length === 1 ? "" : "s"}
                  </span>
                  <span className="flex items-center gap-1.5">
                    <Film size={14} />
                    {a.videos.length} video{a.videos.length === 1 ? "" : "s"}
                  </span>
                </span>
              </Row>
            </dl>
          </Card>

          <Card title="Operating Authority & Contact">
            <dl className="-my-3 divide-y divide-line">
              <Row l="Organisation">{a.name}</Row>
              <Row l="Category">{a.category}</Row>
              <Row l="Description">{a.description}</Row>
              <Row l="Contact">
                <span className="flex flex-col gap-1">
                  <span className="flex items-center gap-2">
                    <User size={14} className="text-brand" />
                    {a.contact}
                    {a.designation && (
                      <span className="font-normal text-muted">
                        {" "}
                        · {a.designation}
                      </span>
                    )}
                  </span>
                  <span className="flex items-center gap-2">
                    <Phone size={14} className="text-brand" />
                    {a.phone}
                    {a.altPhone && (
                      <span className="font-normal text-muted">
                        {" "}
                        / {a.altPhone}
                      </span>
                    )}
                  </span>
                  {a.email && (
                    <span className="flex items-center gap-2">
                      <Mail size={14} className="text-brand" />
                      {a.email}
                    </span>
                  )}
                </span>
              </Row>
              <Row l="Registered address">
                <span className="flex gap-2">
                  <MapPin size={14} className="mt-0.5 shrink-0 text-brand" />
                  {[a.address, a.locality, a.city, a.state, a.pin]
                    .filter(Boolean)
                    .join(", ")}
                </span>
              </Row>
              <Row l="Verification">
                {a.verification}
                {a.verifiedOn && (
                  <span className="font-normal text-muted">
                    {" "}
                    · {fmtDate(a.verifiedOn)}
                  </span>
                )}
              </Row>
            </dl>
          </Card>
        </div>

        <div className="xl:sticky xl:top-6">
          <p className="mb-2 text-xs font-bold tracking-wider text-muted uppercase">
            Driver app card preview
          </p>
          <DriverListing
            a={
              {
                ...a,
                vehicles: ["Two-wheelers"],
                capTotal: a.bikeCapacity,
                capCar: "",
                cap2w: a.bikeCapacity,
                otherVehicle: "",
                accessConditions: a.helmetStorage
                  ? `Helmet lockers: ${a.helmetLockerCount || "available"}`
                  : "",
              } as any
            }
          />
        </div>
      </div>
      <Confirm spec={confirm} onClose={() => setConfirm(null)} />
    </>
  )
}
