import { useState } from "react"
import { Link, useNavigate, useSearchParams, useParams } from "react-router-dom"
import {
  Plus,
  Search,
  Car,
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
  type CarParking,
} from "../store"

const ActiveBadge = ({ a }: { a: boolean }) => (
  <Badge t={a ? "ok" : "neutral"}>{a ? "Active" : "Inactive"}</Badge>
)
const STATUSES: PubStatus[] = ["Draft", "Published", "Unpublished", "Archived"]

export function CarParkingList() {
  const { carParkings } = useStore()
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

  const list = carParkings.filter((a) => {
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
        title="Car Parkings"
        sub="Directory and registration table for car, sedan, SUV and four-wheeler parking facilities."
        actions={
          <div className="flex items-center gap-2">
            <Link to="/bike-parkings">
              <Button variant="secondary">Go to Bike Parkings</Button>
            </Link>
            <Link to="/car-parkings/new">
              <Button variant="primary">
                <Plus size={16} />
                Register Car Parking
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
              aria-label="Search car parkings"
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
            icon={<Car />}
            title="No car parkings found"
            body={
              q || status || ver
                ? "Nothing matches the current search or filters."
                : "Register your first car parking to begin."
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
                    "Car Parking & Location",
                    "Operator / Category",
                    "Car Capacity",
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
                            to={`/car-parkings/${a.id}`}
                            className="font-semibold text-charcoal hover:text-brand flex items-center gap-1.5"
                          >
                            <Car size={14} className="text-brand shrink-0" />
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
                      <span className="inline-flex items-center gap-1 rounded bg-slate-100 px-2 py-0.5 text-xs font-semibold text-slate-800">
                        <Car size={12} />{" "}
                        {a.carCapacity ? `${a.carCapacity} bays` : "Unknown"}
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
                        {a.evCarCharging && (
                          <span className="inline-flex items-center gap-0.5 rounded bg-emerald-50 px-1.5 py-0.5 text-[11px] font-medium text-emerald-700">
                            <Zap size={11} />
                            EV
                          </span>
                        )}
                        {a.valetAvailable && (
                          <span className="rounded bg-purple-50 px-1.5 py-0.5 text-[11px] font-medium text-purple-700">
                            Valet
                          </span>
                        )}
                        {a.maxHeight && (
                          <span className="text-[11px] text-muted">
                            {a.maxHeight}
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
                      <Link to={`/car-parkings/${a.id}/edit`}>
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

export function CarParkingDetail() {
  const { id } = useParams()
  const { carParkings, toggleCarParking, setCarParkingStatus, notify } =
    useStore()
  const go = useNavigate()
  const [confirm, setConfirm] = useState<ConfirmSpec | null>(null)
  const a = carParkings.find((x) => x.id === id)

  if (!a) {
    return (
      <Empty
        icon={<Car />}
        title="Car parking not found"
        body="It may have been removed or registered in bike parkings."
        action={
          <Link to="/car-parkings">
            <Button>Back to car parkings</Button>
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
          title: "Publish car parking listing?",
          confirm: "Publish",
          body: "This car parking location becomes visible to drivers in the ParQ app. Availability is shown as unconfirmed.",
          run: () => {
            setCarParkingStatus(a.id, "Published")
            notify("success", "Car parking published")
          },
        })
      : notify("error", `Cannot publish: ${blockers[0].toLowerCase()}`)

  const unpublish = () =>
    setConfirm({
      title: "Unpublish car listing?",
      confirm: "Unpublish",
      danger: true,
      body: "Drivers will no longer see this car parking listing.",
      run: () => {
        setCarParkingStatus(a.id, "Unpublished")
        notify("success", "Listing unpublished")
      },
    })

  const archive = () =>
    setConfirm({
      title: "Archive car listing?",
      confirm: "Archive",
      danger: true,
      body: "Archived records are hidden from drivers and active views.",
      run: () => {
        setCarParkingStatus(a.id, "Archived")
        notify("success", "Listing archived")
      },
    })

  const toggle = () =>
    setConfirm(
      a.active
        ? {
            title: "Deactivate car parking?",
            danger: true,
            confirm: "Deactivate",
            body: (
              <>
                Deactivating <b>{displayName(a)}</b>{" "}
                {a.status === "Published"
                  ? "will unpublish its listing so drivers no longer see it."
                  : "keeps its listing hidden from drivers."}
              </>
            ),
            run: () => {
              toggleCarParking(a.id)
              notify("success", "Car parking deactivated")
            },
          }
        : {
            title: "Activate car parking?",
            confirm: "Activate",
            body: "The listing stays unpublished until you publish it again.",
            run: () => {
              toggleCarParking(a.id)
              notify("success", "Car parking activated")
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
    ["Car capacity entered", !!a.carCapacity],
    ["Map coordinates set", !!a.lat && !!a.lng],
    ["At least one image uploaded", a.images.length > 0],
    ["Information & media verified", a.listingVerified],
    ["Account active", a.active],
  ] as const

  return (
    <>
      <PageHeader
        title={displayName(a)}
        sub={`🚗 Car Parking · ${a.category} · Updated ${fmtDate(a.updatedAt)}`}
        back={
          <Link
            to="/car-parkings"
            className="mb-3 inline-flex items-center gap-1 text-sm font-semibold text-brand"
          >
            <ChevronLeft size={16} />
            Car Parkings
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
            <Button onClick={() => go(`/car-parkings/${a.id}/edit`)}>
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
          <Badge t="brand">🚗 Car Parking</Badge>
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
            ? "Visible to drivers in ParQ app."
            : "Not visible to drivers."}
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
                <Link to={`/car-parkings/${a.id}/edit`}>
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

          <Card title="Car Parking Facility">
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
              <Row l="Car bays / capacity">
                <span className="inline-flex items-center gap-1.5 rounded bg-slate-100 px-2.5 py-1 text-sm font-bold text-slate-800">
                  <Car size={15} />{" "}
                  {a.carCapacity
                    ? `${a.carCapacity} car bays`
                    : "Not specified"}
                </span>
                {a.floors && (
                  <span className="text-xs text-muted ml-2">
                    across {a.floors} levels
                  </span>
                )}
              </Row>
              <Row l="Vehicle clearance">
                {a.maxHeight ? `Max height: ${a.maxHeight}` : "Standard height"}
                {a.suvAllowed ? " · SUVs permitted" : " · No SUVs"}
              </Row>
              <Row l="EV & Valet">
                {[
                  a.evCarCharging &&
                    `EV Car Charging (${a.evChargingSpots || "available"})`,
                  a.valetAvailable && "Valet parking",
                ]
                  .filter(Boolean)
                  .join(" · ") || "Not available"}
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
                vehicles: ["Cars", ...(a.suvAllowed ? ["SUVs"] : [])],
                capTotal: a.carCapacity,
                capCar: a.carCapacity,
                cap2w: "",
                otherVehicle: "",
                accessConditions: a.sizeLimits || "",
              } as any
            }
          />
        </div>
      </div>
      <Confirm spec={confirm} onClose={() => setConfirm(null)} />
    </>
  )
}
