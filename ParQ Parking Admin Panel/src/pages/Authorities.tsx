import { useState } from "react"
import { Link, useNavigate, useSearchParams, useParams } from "react-router-dom"
import {
  Plus,
  Search,
  Building2,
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
  Motorbike,
  Car,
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
  priceSummary,
  publishBlockers,
  useStore,
  has2w,
  hasCar,
  type PubStatus,
} from "../store"

const ActiveBadge = ({ a }: { a: boolean }) => (
  <Badge t={a ? "ok" : "neutral"}>{a ? "Active" : "Inactive"}</Badge>
)
const STATUSES: PubStatus[] = ["Draft", "Published", "Unpublished", "Archived"]

export function AuthorityList() {
  const { authorities } = useStore()
  const [params, setParams] = useSearchParams()
  const [q, setQ] = useState("")
  const loading = useLoading()
  const status = params.get("status") ?? ""
  const ver = params.get("ver") ?? ""
  const vehicle = params.get("vehicle") ?? ""
  const setP = (k: string, v: string) => {
    const n = new URLSearchParams(params)
    v ? n.set(k, v) : n.delete(k)
    setParams(n, { replace: true })
  }

  const list = authorities.filter((a) => {
    const matchesQ = (displayName(a) + a.name + a.pLocality)
      .toLowerCase()
      .includes(q.toLowerCase())
    const matchesStatus = !status || a.status === status
    const matchesVer = !ver || a.verification === ver
    const matchesVehicle =
      !vehicle ||
      (vehicle === "Two-wheelers"
        ? has2w(a)
        : vehicle === "Cars"
          ? hasCar(a)
          : a.vehicles.includes(vehicle))
    return matchesQ && matchesStatus && matchesVer && matchesVehicle
  })

  return (
    <>
      <PageHeader
        title="Authorities"
        sub="Each authority and its parking location is one record."
        actions={
          <Link to="/authorities/new">
            <Button variant="primary">
              <Plus size={16} />
              Add Authority
            </Button>
          </Link>
        }
      />
      <Card className="overflow-hidden [&>div]:p-0">
        <div className="flex flex-wrap gap-3 border-b border-line p-4">
          <div className="relative min-w-60 flex-1 sm:max-w-sm">
            <Search size={16} className="absolute top-3 left-3 text-muted" />
            <Input
              aria-label="Search authorities"
              placeholder="Search by authority, parking name or locality"
              className="pl-9"
              value={q}
              onChange={(e) => setQ(e.target.value)}
            />
          </div>
          <Select
            aria-label="Filter by vehicle type"
            className="w-44"
            value={vehicle}
            onChange={(e) => setP("vehicle", e.target.value)}
          >
            <option value="">All vehicle types</option>
            <option value="Two-wheelers">Two-wheelers (2W)</option>
            <option value="Cars">Cars (4W)</option>
            <option value="Electric vehicles">Electric vehicles (EV)</option>
          </Select>
          <Select
            aria-label="Filter by publication status"
            className="w-40"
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
            className="w-40"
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
            icon={<Building2 />}
            title="No authorities found"
            body={
              q || status || ver || vehicle
                ? "Nothing matches the current search or filters."
                : "Add your first authority to begin."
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
                    "Authority & parking",
                    "Category",
                    "Vehicles & bays",
                    "Rates",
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
                            to={`/authorities/${a.id}`}
                            className="font-semibold hover:text-brand"
                          >
                            {a.name}
                          </Link>
                          <p className="truncate text-xs text-muted">
                            {displayName(a) !== a.name &&
                              `${displayName(a)} · `}
                            {a.pLocality || a.locality}, {a.pCity || a.city}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-muted">{a.category}</td>
                    <td className="px-4 py-3">
                      <div className="flex flex-wrap gap-1.5">
                        {has2w(a) && (
                          <span className="inline-flex items-center gap-1 rounded bg-brand-soft px-2 py-0.5 text-xs font-semibold text-brand">
                            <Motorbike size={12} /> 2W
                            {a.cap2w ? `: ${a.cap2w}` : ""}
                          </span>
                        )}
                        {hasCar(a) && (
                          <span className="inline-flex items-center gap-1 rounded bg-slate-100 px-2 py-0.5 text-xs font-semibold text-slate-700">
                            <Car size={12} /> Car
                            {a.capCar ? `: ${a.capCar}` : ""}
                          </span>
                        )}
                        {!has2w(a) && !hasCar(a) && (
                          <span className="text-xs text-muted">
                            Not specified
                          </span>
                        )}
                      </div>
                      {a.capTotal && (
                        <span className="mt-1 block text-[11px] text-muted">
                          Total: {a.capTotal} spaces
                        </span>
                      )}
                    </td>
                    <td className="px-4 py-3 text-xs font-medium text-charcoal">
                      {priceSummary(a)}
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
                      <Link to={`/authorities/${a.id}/edit`}>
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
  <div className="grid gap-1 py-3 sm:grid-cols-[150px_1fr] sm:gap-4">
    <dt className="text-[13px] text-muted">{l}</dt>
    <dd className="text-sm font-medium break-words">
      {children || <span className="font-normal text-muted">—</span>}
    </dd>
  </div>
)

export function AuthorityDetail() {
  const { id } = useParams()
  const { authorities, toggleAuthority, setStatus, notify } = useStore()
  const go = useNavigate()
  const [confirm, setConfirm] = useState<ConfirmSpec | null>(null)
  const a = authorities.find((x) => x.id === id)
  if (!a)
    return (
      <Empty
        icon={<Building2 />}
        title="Authority not found"
        body="It may have been removed."
        action={
          <Link to="/authorities">
            <Button>Back to authorities</Button>
          </Link>
        }
      />
    )
  const blockers = publishBlockers(a)
  const ready = blockers.length === 0

  const publish = () =>
    ready
      ? setConfirm({
          title: "Publish listing?",
          confirm: "Publish",
          body: "This parking location becomes visible to drivers in the ParQ app. Availability is shown as unconfirmed.",
          run: () => {
            setStatus(a.id, "Published")
            notify("success", "Listing published")
          },
        })
      : notify("error", `Cannot publish: ${blockers[0].toLowerCase()}`)
  const unpublish = () =>
    setConfirm({
      title: "Unpublish listing?",
      confirm: "Unpublish",
      danger: true,
      body: "Drivers will no longer see this listing. You can publish it again later.",
      run: () => {
        setStatus(a.id, "Unpublished")
        notify("success", "Listing unpublished")
      },
    })
  const archive = () =>
    setConfirm({
      title: "Archive listing?",
      confirm: "Archive",
      danger: true,
      body: "Archived records are hidden from drivers and from active work.",
      run: () => {
        setStatus(a.id, "Archived")
        notify("success", "Listing archived")
      },
    })
  const toggle = () =>
    setConfirm(
      a.active
        ? {
            title: "Deactivate authority?",
            danger: true,
            confirm: "Deactivate",
            body: (
              <>
                Deactivating <b>{a.name}</b>{" "}
                {a.status === "Published"
                  ? "will unpublish its listing so drivers no longer see it."
                  : "keeps its listing hidden from drivers."}
              </>
            ),
            run: () => {
              toggleAuthority(a.id)
              notify("success", "Authority deactivated")
            },
          }
        : {
            title: "Activate authority?",
            confirm: "Activate",
            body: "The listing stays unpublished until you publish it again.",
            run: () => {
              toggleAuthority(a.id)
              notify("success", "Authority activated")
            },
          },
    )

  const steps = [
    ["Authority verified", a.verification === "Verified"],
    ["Permission to publish confirmed", a.permissionToPublish],
    [
      "Parking details complete (name, address, vehicles)",
      !!a.pName.trim() &&
        !!a.pAddress.trim() &&
        !!a.pLocality.trim() &&
        a.vehicles.length > 0,
    ],
    ["Map coordinates set", !!a.lat && !!a.lng],
    ["At least one image uploaded", a.images.length > 0],
    ["Information & media verified", a.listingVerified],
    ["Account active", a.active],
  ] as const
  const cap = [
    a.capTotal && `${a.capTotal} total`,
    a.cap2w && `${a.cap2w} two-wheeler`,
    a.capCar && `${a.capCar} car`,
  ]
    .filter(Boolean)
    .join(" · ")

  return (
    <>
      <PageHeader
        title={a.name}
        sub={`${a.category} · Updated ${fmtDate(a.updatedAt)}`}
        back={
          <Link
            to="/authorities"
            className="mb-3 inline-flex items-center gap-1 text-sm font-semibold text-brand"
          >
            <ChevronLeft size={16} />
            Authorities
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
            <Button onClick={() => go(`/authorities/${a.id}/edit`)}>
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
          <span className="text-muted">Verification</span>
          <VerBadge v={a.verification} />
        </div>
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Listing</span>
          <PubBadge s={a.status} />
        </div>
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Account</span>
          <ActiveBadge a={a.active} />
        </div>
        <div className="flex items-center gap-2 text-sm">
          <span className="text-muted">Vehicles:</span>
          <div className="flex items-center gap-1.5">
            {has2w(a) && (
              <span className="inline-flex items-center gap-1 rounded bg-brand-soft px-2 py-0.5 text-xs font-semibold text-brand">
                <Motorbike size={12} />
                2W {a.cap2w ? `(${a.cap2w} bays)` : ""}
              </span>
            )}
            {hasCar(a) && (
              <span className="inline-flex items-center gap-1 rounded bg-slate-100 px-2 py-0.5 text-xs font-semibold text-slate-700">
                <Car size={12} />
                Car {a.capCar ? `(${a.capCar} bays)` : ""}
              </span>
            )}
          </div>
        </div>
        <p className="text-[13px] text-muted">
          {a.status === "Published"
            ? "Visible to drivers."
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
                <Link to={`/authorities/${a.id}/edit`}>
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

          <Card title="Authority">
            <dl className="-my-3 divide-y divide-line">
              <Row l="Description">{a.description}</Row>
              <Row l="Contact">
                <span className="flex flex-col gap-1">
                  <span className="flex items-center gap-2">
                    <User size={14} className="text-brand" />
                    {a.contact}
                    {a.designation && (
                      <span className="font-normal text-muted">
                        · {a.designation}
                      </span>
                    )}
                  </span>
                  <span className="flex items-center gap-2">
                    <Phone size={14} className="text-brand" />
                    {a.phone}
                    {a.altPhone && (
                      <span className="font-normal text-muted">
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
              <Row l="Preferred contact">{a.preferredContact}</Row>
              <Row l="Website">
                {a.website && (
                  <span className="flex items-center gap-2">
                    <Globe size={14} className="text-brand" />
                    <a
                      href={a.website}
                      target="_blank"
                      rel="noreferrer"
                      className="text-brand hover:underline"
                    >
                      {a.website}
                    </a>
                  </span>
                )}
              </Row>
              <Row l="Address">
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
              <Row l="Publish permission">
                {a.permissionToPublish ? (
                  <span className="text-ok">Granted</span>
                ) : (
                  <span className="text-bad">Not confirmed</span>
                )}
              </Row>
              <Row l="Authorization">
                {[a.docRef, a.docName].filter(Boolean).join(" · ")}
              </Row>
              <Row l="Verification notes">{a.verifyNotes}</Row>
              <Row l="Added">
                {fmtDate(a.addedOn)} by {a.addedBy}
              </Row>
              <Row l="Internal notes">
                <span className="font-normal text-muted">{a.notes}</span>
              </Row>
            </dl>
          </Card>

          <Card title="Parking location">
            <dl className="-my-3 divide-y divide-line">
              <Row l="Name">{displayName(a)}</Row>
              <Row l="Category / access">
                {[a.pCategory, a.access].filter(Boolean).join(" · ")}
              </Row>
              <Row l="Address">{a.pAddress}</Row>
              <Row l="Coordinates">
                {a.lat && a.lng && `${a.lat}, ${a.lng}`}
              </Row>
              <Row l="Entrance">
                {[a.entranceLocation, a.directions].filter(Boolean).join(" — ")}
              </Row>
              <Row l="Vehicles">
                <div className="flex flex-wrap items-center gap-1.5">
                  {a.vehicles.map((v) => (
                    <Badge
                      key={v}
                      t={v === "Two-wheelers" ? "brand" : "neutral"}
                    >
                      {v === "Two-wheelers"
                        ? "🏍️ Two-wheelers"
                        : v === "Cars"
                          ? "🚗 Cars"
                          : v}
                    </Badge>
                  ))}
                  {a.maxHeight && (
                    <span className="font-normal text-muted">
                      {" "}
                      · max height {a.maxHeight}
                    </span>
                  )}
                </div>
              </Row>
              <Row l="Capacity">
                {cap ? (
                  <div className="flex flex-wrap items-center gap-2">
                    {a.cap2w && (
                      <span className="inline-flex items-center gap-1 rounded bg-brand-soft px-2 py-0.5 text-xs font-semibold text-brand">
                        <Motorbike size={12} />
                        {a.cap2w} two-wheeler bays
                      </span>
                    )}
                    {a.capCar && (
                      <span className="inline-flex items-center gap-1 rounded bg-slate-100 px-2 py-0.5 text-xs font-semibold text-slate-700">
                        <Car size={12} />
                        {a.capCar} car bays
                      </span>
                    )}
                    {a.capTotal && (
                      <span className="text-xs text-muted">
                        ({a.capTotal} total spaces)
                      </span>
                    )}
                  </div>
                ) : (
                  <span className="font-normal text-muted">
                    Unknown — shown to drivers as not confirmed
                  </span>
                )}
              </Row>
              <Row l="Pricing">{priceSummary(a)}</Row>
              <Row l="Hours">
                {a.open24
                  ? "Open 24 hours"
                  : a.open && a.close && `${a.open}–${a.close}`}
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
              <Row l="Verified">
                {a.listingVerified
                  ? `Yes · ${fmtDate(a.listingVerifiedOn)}`
                  : "Not yet"}
              </Row>
            </dl>
          </Card>
        </div>

        <div className="xl:sticky xl:top-6">
          <p className="mb-2 text-xs font-bold tracking-wider text-muted uppercase">
            Driver app preview
          </p>
          <DriverListing a={a} />
        </div>
      </div>
      <Confirm spec={confirm} onClose={() => setConfirm(null)} />
    </>
  )
}
