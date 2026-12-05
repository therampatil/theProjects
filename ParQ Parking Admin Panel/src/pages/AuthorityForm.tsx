import { useEffect, useState, type ReactNode } from "react"
import { Link, useNavigate, useParams, useLocation } from "react-router-dom"
import {
  ChevronLeft,
  Plus,
  Trash2,
  Smartphone,
  Motorbike,
  Car,
  ShieldCheck,
  Zap,
} from "lucide-react"
import {
  Button,
  Card,
  Chip,
  Field,
  Input,
  MiniMap,
  PageHeader,
  Select,
  Textarea,
  cx,
} from "../components/ui"
import { ImageManager, VideoManager } from "../components/Media"
import { PreviewModal } from "../components/Preview"
import {
  ACCESS_TYPES,
  AUTH_CATEGORIES,
  CAR_FACILITIES,
  BIKE_FACILITIES,
  DAYS,
  LAYOUTS,
  PARK_CATEGORIES,
  PAYMENTS,
  PRICE_MODELS,
  VERIFICATIONS,
  blankCarParking,
  blankBikeParking,
  uniqueId,
  useStore,
  type CarParking,
  type BikeParking,
  type Tri,
  type Verification,
} from "../store"

const SECTIONS = [
  { id: "type", group: "Registry", label: "Registration type" },
  { id: "basic", group: "Authority", label: "Basic information" },
  { id: "contact", group: "Authority", label: "Contact" },
  { id: "address", group: "Authority", label: "Registered address" },
  { id: "verification", group: "Authority", label: "Verification" },
  { id: "internal", group: "Authority", label: "Internal management" },
  { id: "p-basic", group: "Parking location", label: "Parking basics" },
  {
    id: "p-location",
    group: "Parking location",
    label: "Location & directions",
  },
  { id: "p-capacity", group: "Parking location", label: "Capacity & layout" },
  { id: "p-pricing", group: "Parking location", label: "Pricing & payment" },
  { id: "p-hours", group: "Parking location", label: "Operating hours" },
  { id: "p-facilities", group: "Parking location", label: "Facilities" },
  { id: "p-rules", group: "Parking location", label: "Safety & rules" },
  { id: "m-images", group: "Media", label: "Images" },
  { id: "m-videos", group: "Media", label: "Videos" },
  { id: "review", group: "Review", label: "Review & verify" },
]

function Section({
  id,
  title,
  desc,
  children,
}: {
  id: string
  title: string
  desc?: string
  children: ReactNode
}) {
  const n = SECTIONS.findIndex((s) => s.id === id) + 1
  return (
    <div id={id} className="scroll-mt-20">
      <Card title={`${n}. ${title}`} desc={desc}>
        {children}
      </Card>
    </div>
  )
}
const Grid = ({ children, cols = 2 }: { children: ReactNode cols?: 2 | 3 }) => (
  <div
    className={cx(
      "grid gap-5",
      cols === 3 ? "sm:grid-cols-3" : "sm:grid-cols-2",
    )}
  >
    {children}
  </div>
)

function Group({
  label,
  hint,
  children,
}: {
  label: ReactNode
  hint?: string
  children: ReactNode
}) {
  return (
    <div role="group">
      <p className="mb-1.5 text-[13px] font-semibold">{label}</p>
      <div className="flex flex-wrap gap-2">{children}</div>
      {hint && <p className="mt-1.5 text-xs text-muted">{hint}</p>}
    </div>
  )
}

function Check({
  checked,
  onChange,
  children,
  hint,
}: {
  checked: boolean
  onChange: (v: boolean) => void
  children: ReactNode
  hint?: string
}) {
  return (
    <label className="flex cursor-pointer items-start gap-3 rounded-lg border border-line bg-white p-3 hover:border-dusk">
      <input
        type="checkbox"
        checked={checked}
        onChange={(e) => onChange(e.target.checked)}
        className="mt-0.5 size-4 accent-[#3d4b94]"
      />
      <span>
        <span className="block text-sm font-semibold">{children}</span>
        {hint && (
          <span className="mt-0.5 block text-xs text-muted">{hint}</span>
        )}
      </span>
    </label>
  )
}

const toggle = (l: string[], v: string) =>
  l.includes(v) ? l.filter((x) => x !== v) : [...l, v]
const num = (p: Partial<React.InputHTMLAttributes<HTMLInputElement>> = {}) => ({
  type: "number",
  inputMode: "numeric" as const,
  min: 0,
  ...p,
})

export default function AuthorityForm() {
  const { id } = useParams()
  const location = useLocation()
  const { carParkings, bikeParkings, saveCarParking, saveBikeParking, notify } =
    useStore()
  const go = useNavigate()

  // Determine initial registration type from URL or existing record
  const isBikePath = location.pathname.includes("bike-parkings")
  const existingCar = carParkings.find((a) => a.id === id)
  const existingBike = bikeParkings.find((a) => a.id === id)

  const initialType: "car" | "bike" =
    existingBike || isBikePath ? "bike" : "car"
  const [parkingType, setParkingType] = useState<"car" | "bike">(initialType)

  const [carForm, setCarForm] = useState<CarParking>(
    () => existingCar ?? blankCarParking(),
  )
  const [bikeForm, setBikeForm] = useState<BikeParking>(
    () => existingBike ?? blankBikeParking(),
  )

  const [err, setErr] = useState<Record<string, string>>({})
  const [active, setActive] = useState("type")
  const [preview, setPreview] = useState(false)
  const [saving, setSaving] = useState(false)

  const f: any = parkingType === "car" ? carForm : bikeForm
  const setF = parkingType === "car" ? setCarForm : setBikeForm

  const set = (k: string, v: any) => setF((s: any) => ({ ...s, [k]: v }))
  const patch = (fn: (s: any) => any) => setF((s: any) => ({ ...s, ...fn(s) }))

  useEffect(() => {
    const io = new IntersectionObserver(
      (es) => {
        const v = es
          .filter((e) => e.isIntersecting)
          .sort(
            (a, b) => a.boundingClientRect.top - b.boundingClientRect.top,
          )[0]
        if (v) setActive(v.target.id)
      },
      { rootMargin: "-80px 0px -65% 0px" },
    )
    SECTIONS.forEach((s) => {
      const el = document.getElementById(s.id)
      if (el) io.observe(el)
    })
    return () => io.disconnect()
  }, [])

  const jump = (sid: string) =>
    document
      .getElementById(sid)
      ?.scrollIntoView({ behavior: "smooth", block: "start" })

  const setVerification = (v: Verification) =>
    setF((s: any) => ({
      ...s,
      verification: v,
      verifiedOn:
        v === "Verified" && !s.verifiedOn
          ? new Date().toISOString().slice(0, 10)
          : s.verifiedOn,
    }))
  const setListingVerified = (v: boolean) =>
    setF((s: any) => ({
      ...s,
      listingVerified: v,
      listingVerifiedOn: v ? new Date().toISOString().slice(0, 10) : "",
    }))

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    const er: Record<string, string> = {}
    if (!f.name?.trim()) er.name = "Enter the authority or business name."
    if (!f.category) er.category = "Choose a category."
    if (!f.contact?.trim()) er.contact = "Enter the contact person’s full name."
    if (!/^[+\d][\d\s-]{7,}$/.test(f.phone?.trim() || ""))
      er.phone = "Enter a valid primary phone number."
    if (f.altPhone && !/^[+\d][\d\s-]{7,}$/.test(f.altPhone.trim()))
      er.altPhone = "Enter a valid phone number or leave blank."
    if (f.email && !/^\S+@\S+\.\S+$/.test(f.email))
      er.email = "Enter a valid email address or leave blank."
    if (f.website && !/^https?:\/\/\S+\.\S+/.test(f.website))
      er.website = "Start with http:// or https://"
    if (f.pin && !/^\d{6}$/.test(f.pin)) er.pin = "PIN code is 6 digits."
    if (!f.lat?.trim())
      er.lat = "Latitude coordinate is required for map navigation."
    if (!f.lng?.trim())
      er.lng = "Longitude coordinate is required for map navigation."
    if (!f.lat?.trim()) er.lat = "Latitude coordinate is required for map navigation."
    if (!f.lng?.trim()) er.lng = "Longitude coordinate is required for map navigation."
    if (f.lat && (isNaN(+f.lat) || Math.abs(+f.lat) > 90))
      er.lat = "Latitude must be between -90 and 90."
    if (f.lng && (isNaN(+f.lng) || Math.abs(+f.lng) > 180))
      er.lng = "Longitude must be between -180 and 180."

    if (parkingType === "car" && !f.carCapacity) {
      er.carCapacity = "Enter the car parking bay capacity."
    }
    if (parkingType === "bike" && !f.bikeCapacity) {
      er.bikeCapacity = "Enter the two-wheeler parking bay capacity."
    }

    if (f.open && f.close && !f.open24 && f.open === f.close)
      er.close = "Opening and closing time are the same."
    setErr(er)
    const keys = Object.keys(er)
    if (keys.length) {
      notify(
        "error",
        `Please fix ${keys.length} highlighted field${
          keys.length > 1 ? "s" : ""
        }.`,
      )
      const sec: Record<string, string> = {
        name: "basic",
        category: "basic",
        website: "basic",
        contact: "contact",
        phone: "contact",
        altPhone: "contact",
        email: "contact",
        pin: "address",
        lat: "p-location",
        lng: "p-location",
        carCapacity: "p-capacity",
        bikeCapacity: "p-capacity",
        close: "p-hours",
      }
      jump(sec[keys[0]] || "basic")
      return
    }

    setSaving(true)
    try {
      if (parkingType === "car") {
        await saveCarParking(f as CarParking)
        setSaving(false)
        notify(
          "success",
          id
            ? "Car parking updated"
            : "Car parking saved to car_parkings table",
        )
        go(`/car-parkings/${f.id}`)
      } else {
        await saveBikeParking(f as BikeParking)
        setSaving(false)
        notify(
          "success",
          id
            ? "Bike parking updated"
            : "Bike parking saved to bike_parkings table",
        )
        go(`/bike-parkings/${f.id}`)
      }
    } catch (errExp) {
      setSaving(false)
      notify(
        "error",
        `Could not save: ${
          errExp instanceof Error ? errExp.message : "server error"
        }`,
      )
    }
  }

  const anyGroup = (g: string) => SECTIONS.filter((s) => s.group === g)
  const groups = [
    "Registry",
    "Authority",
    "Parking location",
    "Media",
    "Review",
  ]
  const facilitiesList =
    parkingType === "car" ? CAR_FACILITIES : BIKE_FACILITIES

  return (
    <form onSubmit={submit} noValidate>
      <PageHeader
        title={
          id
            ? parkingType === "car"
              ? "Edit Car Parking"
              : "Edit Bike Parking"
            : parkingType === "car"
              ? "Register Car Parking"
              : "Register Bike Parking"
        }
        sub={
          parkingType === "car"
            ? "Dedicated four-wheeler parking registration (stored in car_parkings table)."
            : "Dedicated two-wheeler parking registration (stored in bike_parkings table)."
        }
        back={
          <Link
            to={parkingType === "car" ? "/car-parkings" : "/bike-parkings"}
            className="mb-3 inline-flex items-center gap-1 text-sm font-semibold text-brand"
          >
            <ChevronLeft size={16} />
            {parkingType === "car" ? "Car Parkings" : "Bike Parkings"}
          </Link>
        }
        actions={
          <Button type="button" onClick={() => setPreview(true)}>
            <Smartphone size={16} />
            Driver preview
          </Button>
        }
      />

      <div className="grid gap-8 lg:grid-cols-[210px_1fr]">
        <nav aria-label="Form sections" className="hidden lg:block">
          <div className="sticky top-6 space-y-5">
            {groups.map((g) => (
              <div key={g}>
                <p className="mb-1.5 px-2 text-[11px] font-bold tracking-wider text-muted uppercase">
                  {g}
                </p>
                {anyGroup(g).map((s) => (
                  <button
                    key={s.id}
                    type="button"
                    onClick={() => jump(s.id)}
                    className={cx(
                      "block w-full rounded-md px-2 py-1.5 text-left text-[13px] font-medium transition-colors",
                      active === s.id
                        ? "bg-brand-soft font-semibold text-brand"
                        : "text-charcoal hover:bg-white",
                    )}
                  >
                    {s.label}
                  </button>
                ))}
              </div>
            ))}
          </div>
        </nav>

        <div className="min-w-0 space-y-6 pb-24">
          {/* Section 1: Distinct Parking Registration Type */}
          <Section
            id="type"
            title="Parking Registry Type"
            desc="Select whether you are registering a 4-wheeler (Car) or 2-wheeler (Bike) facility. Each stores in its own dedicated table."
          >
            <div className="grid gap-4 sm:grid-cols-2">
              <button
                type="button"
                onClick={() => setParkingType("car")}
                className={cx(
                  "flex items-start gap-4 rounded-xl border p-4 text-left transition-all",
                  parkingType === "car"
                    ? "border-brand bg-brand-soft/40 ring-2 ring-brand"
                    : "border-line bg-white hover:border-dusk",
                )}
              >
                <div
                  className={cx(
                    "grid size-10 shrink-0 place-items-center rounded-lg",
                    parkingType === "car"
                      ? "bg-brand text-white"
                      : "bg-slate-100 text-slate-700",
                  )}
                >
                  <Car size={20} />
                </div>
                <div>
                  <p className="font-semibold text-ink flex items-center gap-1.5">
                    Car Parking Table
                    {parkingType === "car" && (
                      <span className="rounded bg-brand text-white text-[10px] font-bold px-1.5 py-0.2">
                        ACTIVE
                      </span>
                    )}
                  </p>
                  <p className="mt-1 text-xs text-muted leading-relaxed">
                    Dedicated 4-wheeler registry for cars & SUVs. Captures car
                    bay capacity, clearance height, SUV allowed, EV car charging
                    & valet.
                  </p>
                </div>
              </button>

              <button
                type="button"
                onClick={() => setParkingType("bike")}
                className={cx(
                  "flex items-start gap-4 rounded-xl border p-4 text-left transition-all",
                  parkingType === "bike"
                    ? "border-brand bg-brand-soft/40 ring-2 ring-brand"
                    : "border-line bg-white hover:border-dusk",
                )}
              >
                <div
                  className={cx(
                    "grid size-10 shrink-0 place-items-center rounded-lg",
                    parkingType === "bike"
                      ? "bg-brand text-white"
                      : "bg-slate-100 text-slate-700",
                  )}
                >
                  <Motorbike size={20} />
                </div>
                <div>
                  <p className="font-semibold text-ink flex items-center gap-1.5">
                    Bike Parking Table
                    {parkingType === "bike" && (
                      <span className="rounded bg-brand text-white text-[10px] font-bold px-1.5 py-0.2">
                        ACTIVE
                      </span>
                    )}
                  </p>
                  <p className="mt-1 text-xs text-muted leading-relaxed">
                    Dedicated 2-wheeler registry for motorcycles & scooters.
                    Captures bike capacity, helmet storage lockers & 2W EV
                    charging.
                  </p>
                </div>
              </button>
            </div>
          </Section>

          {/* Section 2: Basic Authority Info */}
          <Section
            id="basic"
            title="Operating Authority / Organization"
            desc="Entity running and responsible for the parking location."
          >
            <Grid>
              <Field
                label="Authority or business name"
                required
                error={err.name}
                className="sm:col-span-2"
              >
                <Input
                  value={f.name}
                  onChange={(e) => set("name", e.target.value)}
                />
              </Field>
              <Field label="Authority category" required error={err.category}>
                <Select
                  value={f.category}
                  onChange={(e) => set("category", e.target.value)}
                >
                  <option value="">Select category</option>
                  {AUTH_CATEGORIES.map((c) => (
                    <option key={c}>{c}</option>
                  ))}
                </Select>
              </Field>
              <Field label="Website" hint="Optional" error={err.website}>
                <Input
                  type="url"
                  placeholder="https://"
                  value={f.website}
                  onChange={(e) => set("website", e.target.value)}
                />
              </Field>
              <Field
                label="Short description"
                hint="One or two sentences about the operator."
                className="sm:col-span-2"
              >
                <Textarea
                  maxLength={300}
                  value={f.description}
                  onChange={(e) => set("description", e.target.value)}
                />
              </Field>
            </Grid>
          </Section>

          {/* Section 3: Contact */}
          <Section
            id="contact"
            title="Contact Information"
            desc="Internal contact details."
          >
            <Grid>
              <Field
                label="Contact person’s full name"
                required
                error={err.contact}
              >
                <Input
                  value={f.contact}
                  onChange={(e) => set("contact", e.target.value)}
                />
              </Field>
              <Field label="Designation or role">
                <Input
                  placeholder="e.g. Parking Manager"
                  value={f.designation}
                  onChange={(e) => set("designation", e.target.value)}
                />
              </Field>
              <Field label="Primary phone number" required error={err.phone}>
                <Input
                  type="tel"
                  placeholder="+91 …"
                  value={f.phone}
                  onChange={(e) => set("phone", e.target.value)}
                />
              </Field>
              <Field label="Alternative phone" error={err.altPhone}>
                <Input
                  type="tel"
                  placeholder="+91 …"
                  value={f.altPhone}
                  onChange={(e) => set("altPhone", e.target.value)}
                />
              </Field>
              <Field label="Email address" error={err.email}>
                <Input
                  type="email"
                  placeholder="contact@domain.com"
                  value={f.email}
                  onChange={(e) => set("email", e.target.value)}
                />
              </Field>
              <Field label="Preferred contact channel">
                <Select
                  value={f.preferredContact}
                  onChange={(e) => set("preferredContact", e.target.value)}
                >
                  <option value="">Select</option>
                  {CONTACT_METHODS.map((m) => (
                    <option key={m}>{m}</option>
                  ))}
                </Select>
              </Field>
            </Grid>
          </Section>

          {/* Section 4: Registered Address */}
          <Section
            id="address"
            title="Registered Address"
            desc="Official registered address of the operator."
          >
            <Grid>
              <Field label="Street address" className="sm:col-span-2">
                <Input
                  value={f.address}
                  onChange={(e) => set("address", e.target.value)}
                />
              </Field>
              <Field label="Locality or area">
                <Input
                  value={f.locality}
                  onChange={(e) => set("locality", e.target.value)}
                />
              </Field>
              <Field label="City">
                <Input
                  value={f.city}
                  onChange={(e) => set("city", e.target.value)}
                />
              </Field>
              <Field label="State">
                <Input
                  value={f.state}
                  onChange={(e) => set("state", e.target.value)}
                />
              </Field>
              <Field label="PIN code" error={err.pin}>
                <Input
                  inputMode="numeric"
                  placeholder="411005"
                  value={f.pin}
                  onChange={(e) => set("pin", e.target.value)}
                />
              </Field>
            </Grid>
          </Section>

          {/* Section 5: Verification */}
          <Section
            id="verification"
            title="Verification & Agreement"
            desc="Operator verification and authorization to list in ParQ."
          >
            <div className="space-y-4">
              <Group label="Verification status">
                {VERIFICATIONS.map((v) => (
                  <Chip
                    key={v}
                    on={f.verification === v}
                    onClick={() => setVerification(v)}
                  >
                    {v}
                  </Chip>
                ))}
              </Group>
              <Check
                checked={f.permissionToPublish}
                onChange={(v) => set("permissionToPublish", v)}
              >
                Permission to publish has been received from the operator
              </Check>
              <Grid>
                <Field label="Document agreement reference" hint="Agreement ID">
                  <Input
                    value={f.docRef}
                    onChange={(e) => set("docRef", e.target.value)}
                  />
                </Field>
                <Field label="Document file name">
                  <Input
                    value={f.docName}
                    onChange={(e) => set("docName", e.target.value)}
                  />
                </Field>
                <Field label="Verification notes" className="sm:col-span-2">
                  <Textarea
                    value={f.verifyNotes}
                    onChange={(e) => set("verifyNotes", e.target.value)}
                  />
                </Field>
              </Grid>
            </div>
          </Section>

          {/* Section 6: Internal */}
          <Section id="internal" title="Internal Management">
            <Grid>
              <Field label="Added by administrator">
                <Input
                  value={f.addedBy}
                  onChange={(e) => set("addedBy", e.target.value)}
                />
              </Field>
              <Field label="Internal admin notes" className="sm:col-span-2">
                <Textarea
                  value={f.notes}
                  onChange={(e) => set("notes", e.target.value)}
                />
              </Field>
            </Grid>
          </Section>

          {/* Section 7: Parking Basics */}
          <Section id="p-basic" title="Parking Facility Basics">
            <Grid>
              <Field label="Parking facility name" className="sm:col-span-2">
                <Input
                  placeholder={
                    parkingType === "car"
                      ? "e.g. Phoenix Multi-Level Car Parking"
                      : "e.g. JM Road Municipal Two-Wheeler Plaza"
                  }
                  value={f.pName}
                  onChange={(e) => set("pName", e.target.value)}
                />
              </Field>
              <Field label="Parking structure category">
                <Select
                  value={f.pCategory}
                  onChange={(e) => set("pCategory", e.target.value)}
                >
                  <option value="">Select</option>
                  {PARK_CATEGORIES.map((c) => (
                    <option key={c}>{c}</option>
                  ))}
                </Select>
              </Field>
              <Field label="Access permission">
                <Select
                  value={f.access}
                  onChange={(e) => set("access", e.target.value)}
                >
                  <option value="">Select</option>
                  {ACCESS_TYPES.map((a) => (
                    <option key={a}>{a}</option>
                  ))}
                </Select>
              </Field>
              <Field label="Facility description" className="sm:col-span-2">
                <Textarea
                  value={f.pDescription}
                  onChange={(e) => set("pDescription", e.target.value)}
                />
              </Field>
            </Grid>
          </Section>

          {/* Section 8: Location */}
          <Section id="p-location" title="Location & Map Coordinates">
            <Grid>
              <div className="flex items-center justify-between sm:col-span-2">
                <p className="text-[13px] text-muted">
                  Parking location address
                </p>
                <Button
                  type="button"
                  size="sm"
                  variant="ghost"
                  onClick={() =>
                    patch((s: any) => ({
                      pAddress: [s.address, s.locality, s.city]
                        .filter(Boolean)
                        .join(", "),
                      pCity: s.city,
                      pLocality: s.locality,
                    }))
                  }
                >
                  Copy from registered address
                </Button>
              </div>
              <Field label="Complete parking address" className="sm:col-span-2">
                <Textarea
                  value={f.pAddress}
                  onChange={(e) => set("pAddress", e.target.value)}
                />
              </Field>
              <Field label="City">
                <Input
                  value={f.pCity}
                  onChange={(e) => set("pCity", e.target.value)}
                />
              </Field>
              <Field label="Locality">
                <Input
                  value={f.pLocality}
                  onChange={(e) => set("pLocality", e.target.value)}
                />
              </Field>
              <Field label="Latitude" error={err.lat}>
                <Input
                  inputMode="decimal"
                  placeholder="18.5308"
                  value={f.lat}
                  onChange={(e) => set("lat", e.target.value.trim())}
                />
              </Field>
              <Field label="Longitude" error={err.lng}>
                <Input
                  inputMode="decimal"
                  placeholder="73.8475"
                  value={f.lng}
                  onChange={(e) => set("lng", e.target.value.trim())}
                />
              </Field>
              <div className="sm:col-span-2">
                <MiniMap lat={f.lat} lng={f.lng} className="h-40" />
              </div>
              <Field label="Nearby landmark">
                <Input
                  value={f.landmark}
                  onChange={(e) => set("landmark", e.target.value)}
                />
              </Field>
              <Field label="Entrance ramp / gate description">
                <Input
                  value={f.entranceLocation}
                  onChange={(e) => set("entranceLocation", e.target.value)}
                />
              </Field>
              <Field label="Directions to entrance" className="sm:col-span-2">
                <Textarea
                  value={f.directions}
                  onChange={(e) => set("directions", e.target.value)}
                />
              </Field>
            </Grid>
          </Section>

          {/* Section 9: Vehicle-Specific Capacity & Layout */}
          {parkingType === "car" ? (
            <Section
              id="p-capacity"
              title="Car Capacity & Four-Wheeler Layout"
              desc="Dedicated car parking parameters. Stored in car_parkings."
            >
              <div className="space-y-5">
                <Grid cols={3}>
                  <Field
                    label="Car bay capacity"
                    required
                    error={err.carCapacity}
                  >
                    <Input
                      {...num({
                        value: f.carCapacity,
                        onChange: (e) => set("carCapacity", e.target.value),
                      })}
                      placeholder="e.g. 250"
                    />
                  </Field>
                  <Field label="Floors / levels">
                    <Input
                      {...num({
                        value: f.floors,
                        onChange: (e) => set("floors", e.target.value),
                      })}
                      placeholder="e.g. 2"
                    />
                  </Field>
                  <Field label="Max clearance height" hint="e.g. 2.1 m">
                    <Input
                      placeholder="2.1 m"
                      value={f.maxHeight}
                      onChange={(e) => set("maxHeight", e.target.value)}
                    />
                  </Field>
                </Grid>

                <div className="grid gap-3 sm:grid-cols-3">
                  <Check
                    checked={f.suvAllowed}
                    onChange={(v) => set("suvAllowed", v)}
                    hint="Clearance allows SUVs & large sedans"
                  >
                    SUVs allowed
                  </Check>
                  <Check
                    checked={f.valetAvailable}
                    onChange={(v) => set("valetAvailable", v)}
                    hint="Valet driver assistance"
                  >
                    Valet service available
                  </Check>
                  <Check
                    checked={f.evCarCharging}
                    onChange={(v) => set("evCarCharging", v)}
                    hint="EV fast or slow charging"
                  >
                    EV car charging
                  </Check>
                </div>

                {f.evCarCharging && (
                  <Field label="EV charging spots count">
                    <Input
                      placeholder="e.g. 6 charging bays"
                      value={f.evChargingSpots}
                      onChange={(e) => set("evChargingSpots", e.target.value)}
                    />
                  </Field>
                )}

                <Grid cols={2}>
                  <Field label="Accessible car spaces">
                    <Input
                      {...num({
                        value: f.accessibleSpaces,
                        onChange: (e) =>
                          set("accessibleSpaces", e.target.value),
                      })}
                      placeholder="Unknown"
                    />
                  </Field>
                  <Field label="Reserved spaces">
                    <Input
                      {...num({
                        value: f.reservedSpaces,
                        onChange: (e) => set("reservedSpaces", e.target.value),
                      })}
                      placeholder="Unknown"
                    />
                  </Field>
                </Grid>

                <div>
                  <Group label="Layout type">
                    {LAYOUTS.map((l) => (
                      <Chip
                        key={l}
                        on={f.layout === l}
                        onClick={() => set("layout", f.layout === l ? "" : l)}
                      >
                        {l}
                      </Chip>
                    ))}
                  </Group>
                </div>
              </div>
            </Section>
          ) : (
            <Section
              id="p-capacity"
              title="Bike Capacity & Two-Wheeler Layout"
              desc="Dedicated two-wheeler parking parameters. Stored in bike_parkings."
            >
              <div className="space-y-5">
                <Grid cols={3}>
                  <Field
                    label="Two-wheeler bay capacity"
                    required
                    error={err.bikeCapacity}
                  >
                    <Input
                      {...num({
                        value: f.bikeCapacity,
                        onChange: (e) => set("bikeCapacity", e.target.value),
                      })}
                      placeholder="e.g. 300"
                    />
                  </Field>
                  <Field label="Floors / levels">
                    <Input
                      {...num({
                        value: f.floors,
                        onChange: (e) => set("floors", e.target.value),
                      })}
                      placeholder="e.g. 1"
                    />
                  </Field>
                  <Field label="Helmet locker count">
                    <Input
                      placeholder="e.g. 40 lockers"
                      value={f.helmetLockerCount}
                      onChange={(e) => set("helmetLockerCount", e.target.value)}
                    />
                  </Field>
                </Grid>

                <div className="grid gap-3 sm:grid-cols-3">
                  <Check
                    checked={f.dedicatedBikeBay}
                    onChange={(v) => set("dedicatedBikeBay", v)}
                    hint="Marked bays for 2-wheelers"
                  >
                    Dedicated 2W bays
                  </Check>
                  <Check
                    checked={f.helmetStorage}
                    onChange={(v) => set("helmetStorage", v)}
                    hint="Secure locker facility for helmets"
                  >
                    Helmet storage / lockers
                  </Check>
                  <Check
                    checked={f.evBikeCharging}
                    onChange={(v) => set("evBikeCharging", v)}
                    hint="Charging for electric scooters & bikes"
                  >
                    2W EV charging
                  </Check>
                </div>

                <div className="grid gap-3 sm:grid-cols-2">
                  <Check
                    checked={f.coveredShed}
                    onChange={(v) => set("coveredShed", v)}
                    hint="Protected from rain and sun"
                  >
                    Covered bike shed
                  </Check>
                </div>

                <Grid cols={2}>
                  <Field label="Accessible bays">
                    <Input
                      {...num({
                        value: f.accessibleSpaces,
                        onChange: (e) =>
                          set("accessibleSpaces", e.target.value),
                      })}
                      placeholder="Unknown"
                    />
                  </Field>
                  <Field label="Reserved spaces">
                    <Input
                      {...num({
                        value: f.reservedSpaces,
                        onChange: (e) => set("reservedSpaces", e.target.value),
                      })}
                      placeholder="Unknown"
                    />
                  </Field>
                </Grid>

                <div>
                  <Group label="Layout type">
                    {LAYOUTS.map((l) => (
                      <Chip
                        key={l}
                        on={f.layout === l}
                        onClick={() => set("layout", f.layout === l ? "" : l)}
                      >
                        {l}
                      </Chip>
                    ))}
                  </Group>
                </div>
              </div>
            </Section>
          )}

          {/* Section 10: Pricing & Payment */}
          <Section
            id="p-pricing"
            title={
              parkingType === "car"
                ? "Car Tariff & Payment"
                : "Two-Wheeler Tariff & Payment"
            }
          >
            <div className="space-y-5">
              <Group label="Parking cost">
                {([
                  ["unspecified", "Not confirmed"],
                  ["free", "Free"],
                  ["paid", "Paid"],
                ] as const).map(([v, l]) => (
                  <Chip
                    key={v}
                    on={f.priceType === v}
                    onClick={() => set("priceType", v)}
                  >
                    {l}
                  </Chip>
                ))}
              </Group>

              {f.priceType === "paid" && (
                <>
                  <Grid cols={3}>
                    <Field label="Hourly tariff (₹/hr)">
                      <div className="relative">
                        <span className="absolute top-2.5 left-3 text-sm text-muted">
                          ₹
                        </span>
                        <Input
                          {...num({
                            value: f.hourlyRate,
                            onChange: (e) => set("hourlyRate", e.target.value),
                          })}
                          className="pl-7"
                          placeholder={parkingType === "car" ? "30" : "5"}
                        />
                      </div>
                    </Field>
                    <Field label="Daily flat rate (₹/day)">
                      <div className="relative">
                        <span className="absolute top-2.5 left-3 text-sm text-muted">
                          ₹
                        </span>
                        <Input
                          {...num({
                            value: f.dailyRate,
                            onChange: (e) => set("dailyRate", e.target.value),
                          })}
                          className="pl-7"
                          placeholder={parkingType === "car" ? "250" : "40"}
                        />
                      </div>
                    </Field>
                    <Field label="Monthly pass rate (₹/mo)">
                      <div className="relative">
                        <span className="absolute top-2.5 left-3 text-sm text-muted">
                          ₹
                        </span>
                        <Input
                          {...num({
                            value: f.monthlyRate,
                            onChange: (e) => set("monthlyRate", e.target.value),
                          })}
                          className="pl-7"
                          placeholder={parkingType === "car" ? "3500" : "600"}
                        />
                      </div>
                    </Field>
                  </Grid>

                  <Grid>
                    <Field
                      label="Free window duration"
                      hint="e.g. First 15 minutes drop-off"
                    >
                      <Input
                        placeholder="15 minutes free"
                        value={f.freeDuration}
                        onChange={(e) => set("freeDuration", e.target.value)}
                      />
                    </Field>
                    <Field label="Additional conditions / penalties">
                      <Input
                        placeholder="Lost token ₹50; Overnight ₹50"
                        value={f.extraCharges}
                        onChange={(e) => set("extraCharges", e.target.value)}
                      />
                    </Field>
                  </Grid>

                  <Group label="Accepted payment methods">
                    {PAYMENTS.map((m) => (
                      <Chip
                        key={m}
                        on={f.payments.includes(m)}
                        onClick={() => set("payments", toggle(f.payments, m))}
                      >
                        {m}
                      </Chip>
                    ))}
                  </Group>

                  <Check
                    checked={f.priceConfirmed}
                    onChange={(v) => set("priceConfirmed", v)}
                    hint="If unchecked, rates appear as indicative to drivers."
                  >
                    Tariff has been officially confirmed with operator
                  </Check>
                </>
              )}
              <Field label="Pricing notes">
                <Textarea
                  value={f.priceNotes}
                  onChange={(e) => set("priceNotes", e.target.value)}
                />
              </Field>
            </div>
          </Section>

          {/* Section 11: Operating Hours */}
          <Section id="p-hours" title="Operating Hours">
            <div className="space-y-5">
              <Check checked={f.open24} onChange={(v) => set("open24", v)}>
                Open 24 hours
              </Check>
              {!f.open24 && (
                <Grid>
                  <Field label="Opening time">
                    <Input
                      type="time"
                      value={f.open}
                      onChange={(e) => set("open", e.target.value)}
                    />
                  </Field>
                  <Field label="Closing time" error={err.close}>
                    <Input
                      type="time"
                      value={f.close}
                      onChange={(e) => set("close", e.target.value)}
                    />
                  </Field>
                </Grid>
              )}
              <Group label="Days of operation">
                {DAYS.map((d) => (
                  <Chip
                    key={d}
                    on={f.days.includes(d)}
                    onClick={() =>
                      set(
                        "days",
                        DAYS.filter((x) =>
                          x === d ? !f.days.includes(d) : f.days.includes(x),
                        ),
                      )
                    }
                  >
                    {d}
                  </Chip>
                ))}
                <Button
                  type="button"
                  size="sm"
                  variant="ghost"
                  onClick={() =>
                    set("days", f.days.length === 7 ? [] : [...DAYS])
                  }
                >
                  {f.days.length === 7 ? "Clear" : "Every day"}
                </Button>
              </Group>
              <Group label="Overnight parking">
                {([
                  ["unspecified", "Not confirmed"],
                  ["yes", "Permitted"],
                  ["no", "Not permitted"],
                ] as [Tri, string][]).map(([v, l]) => (
                  <Chip
                    key={v}
                    on={f.overnight === v}
                    onClick={() => set("overnight", v)}
                  >
                    {l}
                  </Chip>
                ))}
              </Group>
              <Grid>
                <Field label="Time-based restrictions">
                  <Input
                    placeholder="e.g. Last entry 22:30"
                    value={f.entryRestrictions}
                    onChange={(e) => set("entryRestrictions", e.target.value)}
                  />
                </Field>
                <Field label="Holiday timings">
                  <Input
                    value={f.holidayTimings}
                    onChange={(e) => set("holidayTimings", e.target.value)}
                  />
                </Field>
              </Grid>
            </div>
          </Section>

          {/* Section 12: Facilities */}
          <Section
            id="p-facilities"
            title={parkingType === "car" ? "Car Facilities" : "Bike Facilities"}
          >
            <div className="space-y-4">
              <Group label="Available facilities">
                {facilitiesList.map((fac) => (
                  <Chip
                    key={fac}
                    on={f.facilities.includes(fac)}
                    onClick={() => set("facilities", toggle(f.facilities, fac))}
                  >
                    {fac}
                  </Chip>
                ))}
              </Group>
              <Field label="Other facilities">
                <Input
                  value={f.otherFacilities}
                  onChange={(e) => set("otherFacilities", e.target.value)}
                />
              </Field>
            </div>
          </Section>

          {/* Section 13: Rules */}
          <Section id="p-rules" title="Rules & Safety">
            <Grid>
              <Field
                label="Entry & exit instructions"
                className="sm:col-span-2"
              >
                <Textarea
                  value={f.entryExit}
                  onChange={(e) => set("entryExit", e.target.value)}
                />
              </Field>
              <Field
                label="Parking rules & guidelines"
                className="sm:col-span-2"
              >
                <Textarea
                  value={f.rules}
                  onChange={(e) => set("rules", e.target.value)}
                />
              </Field>
              <Field label="Maximum parking duration">
                <Input
                  placeholder="e.g. 12 hours"
                  value={f.maxDuration}
                  onChange={(e) => set("maxDuration", e.target.value)}
                />
              </Field>
              <Field label="Overnight parking rules">
                <Input
                  placeholder="e.g. Not allowed"
                  value={f.overnightRestrictions}
                  onChange={(e) => set("overnightRestrictions", e.target.value)}
                />
              </Field>
              <Field label="Security instructions" className="sm:col-span-2">
                <Textarea
                  value={f.securityInstructions}
                  onChange={(e) => set("securityInstructions", e.target.value)}
                />
              </Field>
              <Field label="Prohibited categories">
                <Input
                  placeholder="e.g. Commercial trucks, open repairs"
                  value={f.prohibited}
                  onChange={(e) => set("prohibited", e.target.value)}
                />
              </Field>
              <Field label="Liability disclaimer" className="sm:col-span-2">
                <Textarea
                  value={f.disclaimer}
                  onChange={(e) => set("disclaimer", e.target.value)}
                />
              </Field>
            </Grid>
          </Section>

          {/* Section 14: Images */}
          <Section id="m-images" title="Images & Photos">
            <ImageManager
              images={f.images}
              coverId={f.coverId}
              onChange={(images, coverId) =>
                setF((s: any) => ({ ...s, images, coverId }))
              }
            />
          </Section>

          {/* Section 15: Videos */}
          <Section id="m-videos" title="Videos (Optional)">
            <VideoManager
              videos={f.videos}
              featuredId={f.featuredVideoId}
              onChange={(videos, featuredVideoId) =>
                setF((s: any) => ({ ...s, videos, featuredVideoId }))
              }
            />
          </Section>

          {/* Section 16: Review & Submit */}
          <Section id="review" title="Review & Save">
            <div className="space-y-4">
              <Check checked={f.listingVerified} onChange={setListingVerified}>
                I confirm that all listing details, location, and photos have
                been verified
              </Check>
              <Check
                checked={f.showContactPublicly}
                onChange={(v) => set("showContactPublicly", v)}
              >
                Show contact person's name and phone publicly on driver app card
              </Check>
              <div className="flex flex-wrap items-center gap-3 pt-4 border-t border-line">
                <Button type="submit" variant="primary" disabled={saving}>
                  {saving
                    ? "Saving…"
                    : parkingType === "car"
                      ? "Save Car Parking"
                      : "Save Bike Parking"}
                </Button>
                <Button
                  type="button"
                  variant="secondary"
                  onClick={() =>
                    go(
                      parkingType === "car"
                        ? "/car-parkings"
                        : "/bike-parkings",
                    )
                  }
                >
                  Cancel
                </Button>
              </div>
            </div>
          </Section>
        </div>
      </div>

      <PreviewModal
        open={preview}
        onClose={() => setPreview(false)}
        a={
          {
            ...f,
            parkingType,
            vehicles:
              parkingType === "car"
                ? ["Cars", ...(f.suvAllowed ? ["SUVs"] : [])]
                : ["Two-wheelers"],
            capTotal: parkingType === "car" ? f.carCapacity : f.bikeCapacity,
            capCar: parkingType === "car" ? f.carCapacity : "",
            cap2w: parkingType === "bike" ? f.bikeCapacity : "",
            otherVehicle: "",
            accessConditions:
              parkingType === "bike" && f.helmetStorage
                ? `Helmet lockers: ${f.helmetLockerCount || "available"}`
                : "",
          } as any
        }
      />
    </form>
  )
}
