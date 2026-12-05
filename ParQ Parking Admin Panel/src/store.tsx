import {
  createContext,
  useContext,
  useState,
  useCallback,
  useEffect,
  type ReactNode,
} from "react"
import { serverFetch } from "./lib/supabase"

const upload = async (src: string, name: string): Promise<string> => {
  const blob = await (await fetch(src)).blob()
  const fd = new FormData()
  fd.append("file", new File([blob], name, { type: blob.type }))
  return (
    await serverFetch<{ url: string }>("/upload", { method: "POST", body: fd })
  ).url
}

async function persistMedia<T extends {
  images: ImageItem[]
  videos: VideoItem[]
},>(a: T): Promise<T> {
  const images = await Promise.all(
    a.images.map(async (i) =>
      i.src.startsWith("blob:")
        ? { ...i, src: await upload(i.src, i.name) }
        : i,
    ),
  )
  const videos = await Promise.all(
    a.videos.map(async (v) =>
      v.src.startsWith("blob:")
        ? { ...v, src: await upload(v.src, v.name) }
        : v,
    ),
  )
  return { ...a, images, videos }
}

export type Verification = "Unverified" | "Pending" | "Verified" | "Rejected"
export type PubStatus = "Draft" | "Published" | "Unpublished" | "Archived"
export type Tri = "unspecified" | "yes" | "no"

export interface ImageItem {
  id: string
  src: string
  category: string
  caption: string
  name: string
  size: number
}
export interface VideoItem {
  id: string
  src: string
  title: string
  description: string
  name: string
  size: number
  duration: number
  thumb: string
}
export interface PriceRow {
  id: string
  vehicle: string
  period: string
  amount: string
}

export interface BaseParking {
  id: string
  // A. Basic / Operator
  name: string
  category: string
  description: string
  website: string
  // B. Contact
  contact: string
  designation: string
  phone: string
  altPhone: string
  email: string
  preferredContact: string
  // C. Address
  address: string
  city: string
  locality: string
  state: string
  pin: string
  // D. Verification
  verification: Verification
  verifiedOn: string
  verifyNotes: string
  permissionToPublish: boolean
  docRef: string
  docName: string
  // E. Internal
  addedOn: string
  addedBy: string
  notes: string
  active: boolean
  // Parking: basic
  pName: string
  pDescription: string
  pCategory: string
  access: string
  // Parking: location
  pAddress: string
  pCity: string
  pLocality: string
  lat: string
  lng: string
  landmark: string
  entranceLocation: string
  directions: string
  // Pricing
  priceType: "unspecified" | "free" | "paid"
  models: string[]
  prices: PriceRow[]
  hourlyRate: string
  dailyRate: string
  monthlyRate: string
  freeDuration: string
  extraCharges: string
  payments: string[]
  priceConfirmed: boolean
  priceNotes: string
  // Hours
  open: string
  close: string
  open24: boolean
  days: string[]
  overnight: Tri
  entryRestrictions: string
  holidayTimings: string
  // Facilities & Rules
  facilities: string[]
  otherFacilities: string
  entryExit: string
  rules: string
  maxDuration: string
  overnightRestrictions: string
  securityInstructions: string
  prohibited: string
  disclaimer: string
  // Media
  images: ImageItem[]
  coverId: string
  videos: VideoItem[]
  featuredVideoId: string
  // Publishing
  listingVerified: boolean
  listingVerifiedOn: string
  showContactPublicly: boolean
  status: PubStatus
  updatedAt: string
}

export interface CarParking extends BaseParking {
  parkingType: "car"
  carCapacity: string
  suvAllowed: boolean
  maxHeight: string
  sizeLimits: string
  floors: string
  layout: string
  accessibleSpaces: string
  reservedSpaces: string
  valetAvailable: boolean
  evCarCharging: boolean
  evChargingSpots: string
}

export interface BikeParking extends BaseParking {
  parkingType: "bike"
  bikeCapacity: string
  helmetStorage: boolean
  helmetLockerCount: string
  dedicatedBikeBay: boolean
  coveredShed: boolean
  evBikeCharging: boolean
  evBikeSpots: string
  floors: string
  layout: string
  accessibleSpaces: string
  reservedSpaces: string
}

export type AnyParking = CarParking | BikeParking

// Backward compatibility alias for any older references
export type Authority = CarParking & BikeParking & {
  vehicles: string[]
  capTotal: string
  cap2w: string
  capCar: string
  otherVehicle: string
  accessConditions: string
}

export interface Activity {
  id: string
  text: string
  at: string
  link: string
}

export const AUTH_CATEGORIES = [
  "Residential society",
  "Commercial building",
  "Shopping mall",
  "College or university",
  "Hospital",
  "Hotel",
  "Office or business park",
  "Public parking operator",
  "Independent parking operator",
  "Other",
]
export const CONTACT_METHODS = ["Phone call", "WhatsApp", "Email", "In person"]
export const VERIFICATIONS: Verification[] = [
  "Unverified",
  "Pending",
  "Verified",
  "Rejected",
]
export const PARK_CATEGORIES = [
  "Open parking",
  "Covered parking",
  "Basement parking",
  "Multi-level parking",
  "Street parking",
  "Dedicated parking lot",
  "Other",
]
export const ACCESS_TYPES = [
  "Public parking",
  "Private parking",
  "Customer-only parking",
  "Tenant or resident-only parking",
  "Restricted or authorized-access parking",
]
export const LAYOUTS = ["Open", "Covered", "Basement", "Multi-level", "Mixed"]
export const PRICE_MODELS = [
  "Per hour",
  "Fixed entry fee",
  "Per day",
  "Overnight",
  "Monthly pass",
  "Other",
]
export const PAYMENTS = [
  "Cash",
  "UPI",
  "Debit / credit card",
  "FASTag",
  "Pre-paid pass",
]
export const DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

export const CAR_FACILITIES = [
  "Covered parking",
  "CCTV surveillance",
  "Security personnel",
  "Lighting",
  "Barrier-controlled entry",
  "Separate entry and exit",
  "EV car charging",
  "Valet parking",
  "Accessible parking",
  "Restrooms",
  "Elevator access",
  "Payment counter",
  "Digital payment",
  "Nearby public transport",
]
export const BIKE_FACILITIES = [
  "Covered parking",
  "CCTV surveillance",
  "Security personnel",
  "Lighting",
  "Dedicated two-wheeler bay",
  "Helmet storage / locker",
  "Two-wheeler EV charging",
  "Barrier-controlled entry",
  "Separate entry and exit",
  "Restrooms",
  "Payment counter",
  "Digital payment",
  "Nearby public transport",
]

export const IMAGE_CATEGORIES = [
  "Main parking entrance",
  "Parking entrance signage",
  "Exterior view",
  "Interior parking area",
  "Parking bays and layout",
  "Basement or covered parking",
  "Entry and exit points",
  "Directional signs",
  "Payment counter",
  "EV charging facilities",
  "Helmet storage area",
  "Other facilities",
]

export const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"]
export const IMAGE_MAX_MB = 10
export const VIDEO_TYPES = ["video/mp4", "video/quicktime", "video/webm"]
export const VIDEO_MAX_MB = 200

const U = (id: string) =>
  `https://images.unsplash.com/photo-${id}?w=900&h=600&fit=crop&auto=format`
const ago = (d: number) => new Date(Date.now() - d * 864e5).toISOString()
const uid = () => Math.random().toString(36).slice(2, 9)

const baseDefault = () => ({
  name: "",
  category: "",
  description: "",
  website: "",
  contact: "",
  designation: "",
  phone: "",
  altPhone: "",
  email: "",
  preferredContact: "",
  address: "",
  city: "Pune",
  locality: "",
  state: "Maharashtra",
  pin: "",
  verification: "Unverified" as Verification,
  verifiedOn: "",
  verifyNotes: "",
  permissionToPublish: false,
  docRef: "",
  docName: "",
  addedOn: new Date().toISOString().slice(0, 10),
  addedBy: "Aarav Mehta",
  notes: "",
  active: true,
  pName: "",
  pDescription: "",
  pCategory: "",
  access: "",
  pAddress: "",
  pCity: "Pune",
  pLocality: "",
  lat: "",
  lng: "",
  landmark: "",
  entranceLocation: "",
  directions: "",
  priceType: "unspecified" as const,
  models: ["Per hour"],
  prices: [],
  hourlyRate: "",
  dailyRate: "",
  monthlyRate: "",
  freeDuration: "",
  extraCharges: "",
  payments: ["UPI", "Cash"],
  priceConfirmed: false,
  priceNotes: "",
  open: "",
  close: "",
  open24: false,
  days: [],
  overnight: "unspecified" as Tri,
  entryRestrictions: "",
  holidayTimings: "",
  facilities: [],
  otherFacilities: "",
  entryExit: "",
  rules: "",
  maxDuration: "",
  overnightRestrictions: "",
  securityInstructions: "",
  prohibited: "",
  disclaimer: "",
  images: [],
  coverId: "",
  videos: [],
  featuredVideoId: "",
  listingVerified: false,
  listingVerifiedOn: "",
  showContactPublicly: false,
  status: "Draft" as PubStatus,
  updatedAt: "",
})

export const blankCarParking = (): CarParking => ({
  ...baseDefault(),
  id: "car_" + Date.now(),
  parkingType: "car",
  carCapacity: "",
  suvAllowed: true,
  maxHeight: "",
  sizeLimits: "",
  floors: "",
  layout: "",
  accessibleSpaces: "",
  reservedSpaces: "",
  valetAvailable: false,
  evCarCharging: false,
  evChargingSpots: "",
  facilities: [
    "Covered parking",
    "CCTV surveillance",
    "Security personnel",
    "Lighting",
  ],
})

export const blankBikeParking = (): BikeParking => ({
  ...baseDefault(),
  id: "bike_" + Date.now(),
  parkingType: "bike",
  bikeCapacity: "",
  helmetStorage: true,
  helmetLockerCount: "",
  dedicatedBikeBay: true,
  coveredShed: false,
  evBikeCharging: false,
  evBikeSpots: "",
  floors: "",
  layout: "",
  accessibleSpaces: "",
  reservedSpaces: "",
  facilities: [
    "CCTV surveillance",
    "Dedicated two-wheeler bay",
    "Helmet storage / locker",
    "Lighting",
  ],
})

// Fallback seed car parkings
export const seedCarParkings: CarParking[] = [
  {
    ...blankCarParking(),
    id: "car_auth_fc_road",
    name: "Kohinoor Square Mall Management",
    category: "Shopping mall",
    description:
      "Managing company of Kohinoor Square retail & dining complex on FC Road.",
    website: "https://kohinoorsquare.in",
    contact: "Rahul Deshpande",
    designation: "Facility Manager",
    phone: "+91 98220 14455",
    altPhone: "+91 20 2553 4400",
    email: "ops@kohinoorsquare.in",
    preferredContact: "Phone call",
    address: "12 FC Road, Shivajinagar",
    city: "Pune",
    locality: "Shivajinagar",
    state: "Maharashtra",
    pin: "411005",
    verification: "Verified",
    verifiedOn: ago(40).slice(0, 10),
    verifyNotes: "Agreement signed. Contact available 10am–6pm.",
    permissionToPublish: true,
    docRef: "KSM/AGR/2026/014",
    docName: "kohinoor-agreement.pdf",
    addedOn: ago(44).slice(0, 10),
    addedBy: "Aarav Mehta",
    notes: "Site visit verified.",
    active: true,
    pName: "Kohinoor Square Basement Car Parking",
    pDescription:
      "Two-level modern basement parking for cars & SUVs beneath Kohinoor Square with direct elevator access.",
    pCategory: "Basement parking",
    access: "Customer-only parking",
    pAddress: "12 FC Road, Shivajinagar, Pune 411005",
    pCity: "Pune",
    pLocality: "Shivajinagar",
    lat: "18.5308",
    lng: "73.8475",
    landmark: "Opposite Fergusson College main gate",
    entranceLocation:
      "Side gate on Gokhale Lane, 80 m past the main mall frontage",
    directions:
      "Turn left into Gokhale Lane from FC Road and follow the blue ParQ Car signs.",
    carCapacity: "280",
    suvAllowed: true,
    maxHeight: "2.1 m",
    sizeLimits: "No buses or tempo travellers",
    floors: "2",
    layout: "Basement",
    accessibleSpaces: "12",
    reservedSpaces: "8",
    valetAvailable: false,
    evCarCharging: true,
    evChargingSpots: "6",
    priceType: "paid",
    models: ["Per hour", "Per day"],
    prices: [
      { id: "cp1", vehicle: "Cars", period: "Per hour", amount: "30" },
      { id: "cp2", vehicle: "Cars", period: "Per day", amount: "250" },
    ],
    hourlyRate: "30",
    dailyRate: "250",
    monthlyRate: "3500",
    freeDuration: "30 minutes with mall purchase receipt",
    extraCharges: "Lost ticket: ₹100",
    payments: ["Cash", "UPI", "FASTag"],
    priceConfirmed: true,
    priceNotes: "Rates confirmed by mall management.",
    open: "10:00",
    close: "23:00",
    open24: false,
    days: DAYS,
    overnight: "no",
    entryRestrictions: "Last entry 22:30",
    holidayTimings: "Closes at midnight on festival weekends.",
    facilities: [
      "Covered parking",
      "CCTV surveillance",
      "Security personnel",
      "Lighting",
      "Barrier-controlled entry",
      "EV car charging",
      "Elevator access",
      "Digital payment",
    ],
    entryExit:
      "Collect a ticket at the barrier on entry. Pay at the counter or the exit kiosk.",
    rules: "Park within marked bays. No washing or repairs.",
    maxDuration: "12 hours",
    overnightRestrictions: "No overnight parking.",
    securityInstructions:
      "Keep valuables out of sight. Guards patrol each level.",
    prohibited: "Buses, trucks, tempo travellers",
    disclaimer:
      "Management is not responsible for loss or damage to vehicles or belongings.",
    images: [
      {
        id: "img_fc_car",
        src: U("1506521781263-d8422e82f27a"),
        category: "Main parking entrance",
        caption: "Entry ramp for cars from Gokhale Lane",
        name: "fc_car_ramp.jpg",
        size: 1.4e6,
      },
    ],
    coverId: "img_fc_car",
    videos: [],
    showContactPublicly: true,
    listingVerified: true,
    listingVerifiedOn: ago(38).slice(0, 10),
    status: "Published",
    updatedAt: ago(1),
  },
  {
    ...blankCarParking(),
    id: "car_auth_pmc_vaishali",
    name: "Pune Municipal Corporation Parking Cell",
    category: "Public parking operator",
    description:
      "Municipal cell operating pay-and-park bays across central Pune.",
    website: "https://pmc.gov.in",
    contact: "Sunita Kulkarni",
    designation: "Parking Superintendent",
    phone: "+91 20 2550 1122",
    email: "parking@pmc.gov.in",
    preferredContact: "Email",
    address: "PMC Building, Shivajinagar",
    city: "Pune",
    locality: "Shivajinagar",
    state: "Maharashtra",
    pin: "411005",
    verification: "Verified",
    verifiedOn: ago(30).slice(0, 10),
    permissionToPublish: true,
    docRef: "PMC/PK/2026/88",
    addedOn: ago(34).slice(0, 10),
    notes: "Rates revised annually.",
    active: true,
    pName: "FC Road Municipal Car Parking Bay",
    pDescription: "On-street designated car parking bays along FC Road kerb.",
    pCategory: "Street parking",
    access: "Public parking",
    pAddress: "FC Road, near Hotel Vaishali, Pune 411004",
    pCity: "Pune",
    pLocality: "Shivajinagar",
    lat: "18.5236",
    lng: "73.8412",
    landmark: "Next to Vaishali restaurant",
    directions: "Bays run along the left kerb heading towards Deccan.",
    carCapacity: "40",
    suvAllowed: true,
    maxHeight: "No limit",
    sizeLimits: "No commercial trucks",
    floors: "1",
    layout: "Open",
    accessibleSpaces: "2",
    reservedSpaces: "",
    valetAvailable: false,
    evCarCharging: false,
    evChargingSpots: "",
    priceType: "paid",
    models: ["Per hour"],
    prices: [
      { id: "cp_pmc_1", vehicle: "Cars", period: "Per hour", amount: "20" },
    ],
    hourlyRate: "20",
    dailyRate: "150",
    monthlyRate: "",
    freeDuration: "",
    extraCharges: "",
    payments: ["Cash", "UPI"],
    priceConfirmed: true,
    priceNotes: "Rates set by PMC.",
    open: "07:00",
    close: "22:00",
    days: DAYS,
    overnight: "no",
    facilities: ["Lighting", "Security personnel"],
    images: [
      {
        id: "img_pmc_car",
        src: U("1470224114660-3f6686c562eb"),
        category: "Exterior view",
        caption: "Marked car parking bays on FC Road",
        name: "pmc_car.jpg",
        size: 1.2e6,
      },
    ],
    coverId: "img_pmc_car",
    videos: [],
    showContactPublicly: true,
    listingVerified: true,
    listingVerifiedOn: ago(28).slice(0, 10),
    status: "Published",
    updatedAt: ago(3),
  },
  {
    ...blankCarParking(),
    id: "car_auth_phoenix_viman",
    name: "Phoenix Marketcity Estate Operations",
    category: "Shopping mall",
    description: "Large-scale multi-level parking complex serving East Pune.",
    website: "https://phoenixmarketcity.com/pune",
    contact: "Rajesh Khurana",
    designation: "General Manager Facilities",
    phone: "+91 20 6689 0000",
    email: "parking@phoenixpune.com",
    preferredContact: "Phone call",
    address: "Viman Nagar Road, Clover Park",
    city: "Pune",
    locality: "Viman Nagar",
    state: "Maharashtra",
    pin: "411014",
    verification: "Verified",
    verifiedOn: ago(15).slice(0, 10),
    permissionToPublish: true,
    active: true,
    pName: "Phoenix Marketcity Multi-Level Car Parking",
    pDescription:
      "State of the art 800-bay multi-tier car facility with automated ticketless entry and EV charging.",
    pCategory: "Multi-level parking",
    access: "Customer-only parking",
    pAddress: "Viman Nagar Road, Clover Park, Pune 411014",
    pCity: "Pune",
    pLocality: "Viman Nagar",
    lat: "18.5621",
    lng: "73.9168",
    carCapacity: "800",
    suvAllowed: true,
    maxHeight: "2.3 m",
    sizeLimits: "Cars and SUVs only",
    floors: "4",
    layout: "Multi-level",
    accessibleSpaces: "25",
    reservedSpaces: "20",
    valetAvailable: true,
    evCarCharging: true,
    evChargingSpots: "12",
    priceType: "paid",
    models: ["Per hour", "Per day"],
    prices: [
      { id: "cp_phx_1", vehicle: "Cars", period: "Per hour", amount: "40" },
      { id: "cp_phx_2", vehicle: "Cars", period: "Per day", amount: "300" },
    ],
    hourlyRate: "40",
    dailyRate: "300",
    monthlyRate: "4500",
    freeDuration: "15 min drop-off",
    payments: ["FASTag", "UPI", "Debit / credit card"],
    priceConfirmed: true,
    priceNotes: "FASTag payment preferred at exit barriers.",
    open24: true,
    days: DAYS,
    facilities: [
      "Covered parking",
      "CCTV surveillance",
      "Security personnel",
      "Valet parking",
      "EV car charging",
      "Elevator access",
      "Digital payment",
    ],
    images: [
      {
        id: "img_phx_car",
        src: U("1590674899484-d5640e854abe"),
        category: "Interior parking area",
        caption: "Multi-level parking ramps and parking bays",
        name: "phx_car.jpg",
        size: 1.5e6,
      },
    ],
    coverId: "img_phx_car",
    videos: [],
    showContactPublicly: true,
    listingVerified: true,
    listingVerifiedOn: ago(10).slice(0, 10),
    status: "Published",
    updatedAt: ago(2),
  },
]

// Fallback seed bike parkings
export const seedBikeParkings: BikeParking[] = [
  {
    ...blankBikeParking(),
    id: "bike_auth_jm_road_2w",
    name: "JM Road Two-Wheeler Parking Authority (PMC)",
    category: "Public parking operator",
    description:
      "PMC dedicated multi-tier two-wheeler plaza with helmet lockers and fast EV bike charging.",
    website: "https://pmc.gov.in/parking/jm-road",
    contact: "Sachin Patil",
    designation: "Chief Parking Inspector",
    phone: "+91 20 2550 4422",
    email: "jmroad.parking@pmc.gov.in",
    preferredContact: "Phone call",
    address: "JM Road, near Sambhaji Park, Shivajinagar",
    city: "Pune",
    locality: "Shivajinagar",
    state: "Maharashtra",
    pin: "411005",
    verification: "Verified",
    verifiedOn: ago(2).slice(0, 10),
    verifyNotes: "PMC official two-wheeler plaza inspection completed.",
    permissionToPublish: true,
    docRef: "PMC/JM/2026/09",
    docName: "pmc_jm_permit.pdf",
    addedOn: ago(2).slice(0, 10),
    addedBy: "ParQ Admin",
    notes: "High-capacity 2-wheeler facility.",
    active: true,
    pName: "JM Road Municipal Two-Wheeler Plaza",
    pDescription:
      "Dedicated covered two-wheeler parking facility featuring 300+ marked bike bays, security guards, helmet locker stalls, and electric bike chargers.",
    pCategory: "Covered parking",
    access: "Public parking",
    pAddress:
      "Opposite Chhatrapati Sambhaji Garden, JM Road, Shivajinagar, Pune 411005",
    pCity: "Pune",
    pLocality: "Shivajinagar",
    lat: "18.5255",
    lng: "73.8488",
    landmark: "Opposite Sambhaji Park main entrance",
    entranceLocation: "Entrance ramp from JM Road main corridor",
    directions:
      "Enter via the dedicated two-wheeler lane on the left immediately after Sambhaji Park gate.",
    bikeCapacity: "300",
    helmetStorage: true,
    helmetLockerCount: "50 lockers",
    dedicatedBikeBay: true,
    coveredShed: true,
    evBikeCharging: true,
    evBikeSpots: "10",
    floors: "2",
    layout: "Covered",
    accessibleSpaces: "10",
    reservedSpaces: "15",
    priceType: "paid",
    models: ["Per hour", "Per day"],
    prices: [
      {
        id: "bp_jm_1",
        vehicle: "Two-wheelers",
        period: "Per hour",
        amount: "5",
      },
      {
        id: "bp_jm_2",
        vehicle: "Two-wheelers",
        period: "Per day",
        amount: "40",
      },
    ],
    hourlyRate: "5",
    dailyRate: "40",
    monthlyRate: "600",
    freeDuration: "15 min drop-off",
    extraCharges: "Overnight ₹50; Lost token ₹50",
    payments: ["UPI", "FASTag", "Cash"],
    priceConfirmed: true,
    priceNotes: "Regulated by PMC two-wheeler schedule.",
    open: "06:00",
    close: "23:30",
    open24: false,
    days: DAYS,
    overnight: "yes",
    entryRestrictions: "Last entry 23:00",
    holidayTimings: "Open on all public holidays",
    facilities: [
      "Covered parking",
      "CCTV surveillance",
      "Security personnel",
      "Lighting",
      "Dedicated two-wheeler bay",
      "Helmet storage / locker",
      "Two-wheeler EV charging",
      "Barrier-controlled entry",
      "Digital payment",
    ],
    images: [
      {
        id: "img_jm_bike",
        src: "https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=900&h=600&fit=crop&auto=format",
        category: "Main parking entrance",
        caption:
          "Entrance gate with dedicated two-wheeler bays and boom barrier",
        name: "jm_bike.jpg",
        size: 1.4e6,
      },
    ],
    coverId: "img_jm_bike",
    videos: [],
    showContactPublicly: true,
    listingVerified: true,
    listingVerifiedOn: ago(2).slice(0, 10),
    status: "Published",
    updatedAt: ago(0),
  },
  {
    ...blankBikeParking(),
    id: "bike_auth_fc_road",
    name: "Kohinoor Square Mall Management",
    category: "Shopping mall",
    description:
      "Dedicated two-wheeler parking level at Kohinoor Square on FC Road.",
    website: "https://kohinoorsquare.in",
    contact: "Rahul Deshpande",
    designation: "Facility Manager",
    phone: "+91 98220 14455",
    email: "ops@kohinoorsquare.in",
    preferredContact: "Phone call",
    address: "12 FC Road, Shivajinagar",
    city: "Pune",
    locality: "Shivajinagar",
    state: "Maharashtra",
    pin: "411005",
    verification: "Verified",
    verifiedOn: ago(40).slice(0, 10),
    permissionToPublish: true,
    active: true,
    pName: "Kohinoor Square Two-Wheeler Bay",
    pDescription:
      "Basement-1 dedicated two-wheeler bays with separate entrance ramp and security.",
    pCategory: "Basement parking",
    access: "Public parking",
    pAddress: "12 FC Road, Shivajinagar, Pune 411005",
    pCity: "Pune",
    pLocality: "Shivajinagar",
    lat: "18.5308",
    lng: "73.8475",
    bikeCapacity: "140",
    helmetStorage: true,
    helmetLockerCount: "25 lockers",
    dedicatedBikeBay: true,
    coveredShed: true,
    evBikeCharging: true,
    evBikeSpots: "6",
    floors: "1",
    layout: "Basement",
    accessibleSpaces: "6",
    reservedSpaces: "5",
    priceType: "paid",
    models: ["Per hour", "Per day"],
    prices: [
      {
        id: "bp_fc_1",
        vehicle: "Two-wheelers",
        period: "Per hour",
        amount: "10",
      },
      {
        id: "bp_fc_2",
        vehicle: "Two-wheelers",
        period: "Per day",
        amount: "80",
      },
    ],
    hourlyRate: "10",
    dailyRate: "80",
    monthlyRate: "1200",
    freeDuration: "30 min with mall receipt",
    payments: ["UPI", "FASTag", "Cash"],
    priceConfirmed: true,
    priceNotes: "Rates confirmed by facility manager.",
    open: "10:00",
    close: "23:00",
    days: DAYS,
    overnight: "no",
    facilities: [
      "Covered parking",
      "CCTV surveillance",
      "Security personnel",
      "Dedicated two-wheeler bay",
      "Helmet storage / locker",
      "Two-wheeler EV charging",
    ],
    images: [
      {
        id: "img_fc_bike",
        src: "https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=900&h=600&fit=crop&auto=format",
        category: "Interior parking area",
        caption: "Marked bike parking slots and lockers",
        name: "fc_bike.jpg",
        size: 1.1e6,
      },
    ],
    coverId: "img_fc_bike",
    videos: [],
    showContactPublicly: true,
    listingVerified: true,
    listingVerifiedOn: ago(35).slice(0, 10),
    status: "Published",
    updatedAt: ago(1),
  },
  {
    ...blankBikeParking(),
    id: "bike_auth_pmc_vaishali",
    name: "Pune Municipal Corporation Parking Cell",
    category: "Public parking operator",
    description: "FC Road on-street designated two-wheeler bays.",
    website: "https://pmc.gov.in",
    contact: "Sunita Kulkarni",
    designation: "Parking Superintendent",
    phone: "+91 20 2550 1122",
    email: "parking@pmc.gov.in",
    preferredContact: "Email",
    address: "PMC Building, Shivajinagar",
    city: "Pune",
    locality: "Shivajinagar",
    state: "Maharashtra",
    pin: "411005",
    verification: "Verified",
    verifiedOn: ago(30).slice(0, 10),
    permissionToPublish: true,
    active: true,
    pName: "FC Road Municipal Two-Wheeler Bay",
    pDescription:
      "High-density two-wheeler street parking bays opposite Fergusson College and Vaishali.",
    pCategory: "Street parking",
    access: "Public parking",
    pAddress: "FC Road, near Vaishali, Pune 411004",
    pCity: "Pune",
    pLocality: "Shivajinagar",
    lat: "18.5236",
    lng: "73.8412",
    bikeCapacity: "80",
    helmetStorage: false,
    helmetLockerCount: "",
    dedicatedBikeBay: true,
    coveredShed: false,
    evBikeCharging: false,
    evBikeSpots: "",
    floors: "1",
    layout: "Open",
    accessibleSpaces: "4",
    reservedSpaces: "",
    priceType: "paid",
    models: ["Per hour"],
    prices: [
      {
        id: "bp_pmc_1",
        vehicle: "Two-wheelers",
        period: "Per hour",
        amount: "5",
      },
    ],
    hourlyRate: "5",
    dailyRate: "40",
    monthlyRate: "",
    payments: ["Cash", "UPI"],
    priceConfirmed: true,
    priceNotes: "Regulated by PMC.",
    open: "07:00",
    close: "22:00",
    days: DAYS,
    overnight: "no",
    facilities: ["Lighting", "Dedicated two-wheeler bay"],
    images: [
      {
        id: "img_pmc_bike",
        src: U("1470224114660-3f6686c562eb"),
        category: "Exterior view",
        caption: "Two-wheeler parking on FC Road",
        name: "pmc_bike.jpg",
        size: 1.2e6,
      },
    ],
    coverId: "img_pmc_bike",
    videos: [],
    showContactPublicly: true,
    listingVerified: true,
    listingVerifiedOn: ago(25).slice(0, 10),
    status: "Published",
    updatedAt: ago(3),
  },
]

const seedActivity: Activity[] = [
  {
    id: "x0",
    text: "JM Road Municipal Two-Wheeler Plaza was registered in bike parkings",
    at: ago(0),
    link: "/bike-parkings/bike_auth_jm_road_2w",
  },
  {
    id: "x1",
    text: "Kohinoor Square Basement Car Parking was updated in car parkings",
    at: ago(1),
    link: "/car-parkings/car_auth_fc_road",
  },
  {
    id: "x2",
    text: "Phoenix Marketcity Multi-Level Car Parking was verified",
    at: ago(2),
    link: "/car-parkings/car_auth_phoenix_viman",
  },
  {
    id: "x3",
    text: "FC Road Municipal Two-Wheeler Bay was verified",
    at: ago(3),
    link: "/bike-parkings/bike_auth_pmc_vaishali",
  },
]

export const hasCoords = (a: { lat: string lng: string }) =>
  !!a.lat?.trim() && !!a.lng?.trim()
export const coverOf = (a: { images: ImageItem[] coverId?: string }) =>
  a.images.find((i) => i.id === a.coverId) ?? a.images[0]
export const displayName = (a: { pName?: string name: string }) =>
  a.pName?.trim() || a.name

export function publishBlockers(a: AnyParking): string[] {
  const r: string[] = []
  if (!a.active) r.push("Account is inactive")
  if (a.verification !== "Verified") r.push("Authority is not verified")
  if (!a.permissionToPublish)
    r.push("Permission to publish has not been confirmed")
  if (!a.pName.trim()) r.push("Parking location name is missing")
  if (!a.pAddress.trim() || !a.pLocality.trim())
    r.push("Parking address and locality are required")
  if (!hasCoords(a))
    r.push("Map latitude and longitude are required for navigation")
  if (a.parkingType === "car" && !a.carCapacity)
    r.push("Car capacity is required")
  if (a.parkingType === "bike" && !a.bikeCapacity)
    r.push("Two-wheeler capacity is required")
  if (a.images.length === 0) r.push("Upload at least one image")
  if (!a.listingVerified)
    r.push("Listing information and media are not verified")
  return r
}

export const parkingRateSummary = (p: AnyParking) => {
  if (p.priceType === "unspecified") return "Pricing not confirmed"
  if (p.priceType === "free") return "Free parking"
  if (p.hourlyRate) {
    const s = `₹${p.hourlyRate}/hr${
      p.dailyRate ? ` · ₹${p.dailyRate}/day` : ""
    }`
    return p.priceConfirmed ? s : `${s} (unconfirmed)`
  }
  const rows = p.prices.filter((r) => r.amount.trim())
  if (!rows.length) return "Paid — rates not confirmed"
  const s = rows
    .slice(0, 2)
    .map(
      (r) =>
        `₹${r.amount}${
          r.period === "Per hour"
            ? "/hr"
            : r.period === "Per day"
              ? "/day"
              : ` (${r.period})`
        }`,
    )
    .join(" · ")
  return p.priceConfirmed ? s : `${s} (unconfirmed)`
}

// Backward compatible helper for older components
export const priceSummary = (a: any) => parkingRateSummary(a)

interface Toast {
  id: number
  kind: "success" | "error"
  text: string
}

interface Store {
  carParkings: CarParking[]
  bikeParkings: BikeParking[]
  // Backward compatibility alias for single list
  authorities: any[]
  activity: Activity[]
  toasts: Toast[]
  loading: boolean
  saveCarParking: (p: CarParking) => Promise<void>
  saveBikeParking: (p: BikeParking) => Promise<void>
  toggleCarParking: (id: string) => void
  toggleBikeParking: (id: string) => void
  setCarParkingStatus: (id: string, s: PubStatus) => void
  setBikeParkingStatus: (id: string, s: PubStatus) => void
  notify: (kind: Toast["kind"], text: string) => void
  // Backward compatible saves
  saveAuthority: (a: any) => Promise<void>
  toggleAuthority: (id: string) => void
  setStatus: (id: string, s: PubStatus) => void
}

const Ctx = createContext<Store>(null as never)
export const useStore = () => useContext(Ctx)

export function StoreProvider({ children }: { children: ReactNode }) {
  const [carParkings, setCarParkings] = useState<CarParking[]>([])
  const [bikeParkings, setBikeParkings] = useState<BikeParking[]>([])
  const [activity, setAct] = useState<Activity[]>([])
  const [loading, setLoading] = useState(true)
  const [toasts, setT] = useState<Toast[]>([])
  const now = () => new Date().toISOString()

  const notify = useCallback((kind: Toast["kind"], text: string) => {
    const id = Date.now() + Math.random()
    setT((t) => [...t, { id, kind, text }])
    setTimeout(() => setT((t) => t.filter((x) => x.id !== id)), 4000)
  }, [])

  const log = (text: string, link: string) => {
    const item = { id: uid(), text, at: now(), link }
    setAct((a) => [item, ...a].slice(0, 20))
    serverFetch("/activity", {
      method: "POST",
      body: JSON.stringify(item),
    }).catch((e) => console.log("Activity save failed", e))
  }

  useEffect(() => {
    ;(async () => {
      try {
        let cars: CarParking[] = []
        let bikes: BikeParking[] = []

        try {
          const resCars = await serverFetch<{ carParkings: CarParking[] }>(
            "/car-parkings",
          )
          cars = resCars.carParkings ?? []
        } catch (e) {
          console.log("Car parkings fetch error", e)
        }

        try {
          const resBikes = await serverFetch<{ bikeParkings: BikeParking[] }>(
            "/bike-parkings",
          )
          bikes = resBikes.bikeParkings ?? []
        } catch (e) {
          console.log("Bike parkings fetch error", e)
        }

        if (!cars.length) {
          cars = seedCarParkings
          serverFetch("/car-parkings/bulk", {
            method: "POST",
            body: JSON.stringify({ parkings: cars }),
          }).catch(() => {})
        }

        if (!bikes.length) {
          bikes = seedBikeParkings
          serverFetch("/bike-parkings/bulk", {
            method: "POST",
            body: JSON.stringify({ parkings: bikes }),
          }).catch(() => {})
        }

        cars.sort((a, b) =>
          (b.updatedAt || "").localeCompare(a.updatedAt || ""),
        )
        bikes.sort((a, b) =>
          (b.updatedAt || "").localeCompare(a.updatedAt || ""),
        )

        setCarParkings(cars)
        setBikeParkings(bikes)

        try {
          const actRes = await serverFetch<{ activity: Activity[] }>(
            "/activity",
          )
          setAct(actRes.activity?.length ? actRes.activity : seedActivity)
        } catch {
          setAct(seedActivity)
        }
      } catch (e) {
        console.log("Load failed", e)
        setCarParkings(seedCarParkings)
        setBikeParkings(seedBikeParkings)
        setAct(seedActivity)
      } finally {
        setLoading(false)
      }
    })()
  }, [])

  const saveCarParking = async (p: CarParking) => {
    const exists = carParkings.some((x) => x.id === p.id)
    const rec = { ...(await persistMedia(p)), updatedAt: now() }
    await serverFetch(`/car-parkings/${rec.id}`, {
      method: "PUT",
      body: JSON.stringify(rec),
    })
    setCarParkings((l) =>
      exists ? l.map((x) => (x.id === p.id ? rec : x)) : [rec, ...l],
    )
    log(
      `${displayName(p)} was ${exists ? "updated" : "added"} (Car Parking)`,
      `/car-parkings/${p.id}`,
    )
  }

  const saveBikeParking = async (p: BikeParking) => {
    const exists = bikeParkings.some((x) => x.id === p.id)
    const rec = { ...(await persistMedia(p)), updatedAt: now() }
    await serverFetch(`/bike-parkings/${rec.id}`, {
      method: "PUT",
      body: JSON.stringify(rec),
    })
    setBikeParkings((l) =>
      exists ? l.map((x) => (x.id === p.id ? rec : x)) : [rec, ...l],
    )
    log(
      `${displayName(p)} was ${exists ? "updated" : "added"} (Bike Parking)`,
      `/bike-parkings/${p.id}`,
    )
  }

  const toggleCarParking = (id: string) => {
    const p = carParkings.find((x) => x.id === id)!
    const next = !p.active
    const rec: CarParking = {
      ...p,
      active: next,
      status: !next && p.status === "Published" ? "Unpublished" : p.status,
      updatedAt: now(),
    }
    setCarParkings((l) => l.map((x) => (x.id === id ? rec : x)))
    serverFetch(`/car-parkings/${rec.id}`, {
      method: "PUT",
      body: JSON.stringify(rec),
    }).catch(() => {})
    log(
      `${displayName(p)} was ${next ? "activated" : "deactivated"}`,
      `/car-parkings/${id}`,
    )
  }

  const toggleBikeParking = (id: string) => {
    const p = bikeParkings.find((x) => x.id === id)!
    const next = !p.active
    const rec: BikeParking = {
      ...p,
      active: next,
      status: !next && p.status === "Published" ? "Unpublished" : p.status,
      updatedAt: now(),
    }
    setBikeParkings((l) => l.map((x) => (x.id === id ? rec : x)))
    serverFetch(`/bike-parkings/${rec.id}`, {
      method: "PUT",
      body: JSON.stringify(rec),
    }).catch(() => {})
    log(
      `${displayName(p)} was ${next ? "activated" : "deactivated"}`,
      `/bike-parkings/${id}`,
    )
  }

  const setCarParkingStatus = (id: string, s: PubStatus) => {
    const p = carParkings.find((x) => x.id === id)!
    const rec: CarParking = { ...p, status: s, updatedAt: now() }
    setCarParkings((l) => l.map((x) => (x.id === id ? rec : x)))
    serverFetch(`/car-parkings/${rec.id}`, {
      method: "PUT",
      body: JSON.stringify(rec),
    }).catch(() => {})
    log(`${displayName(p)} was ${s.toLowerCase()}`, `/car-parkings/${id}`)
  }

  const setBikeParkingStatus = (id: string, s: PubStatus) => {
    const p = bikeParkings.find((x) => x.id === id)!
    const rec: BikeParking = { ...p, status: s, updatedAt: now() }
    setBikeParkings((l) => l.map((x) => (x.id === id ? rec : x)))
    serverFetch(`/bike-parkings/${rec.id}`, {
      method: "PUT",
      body: JSON.stringify(rec),
    }).catch(() => {})
    log(`${displayName(p)} was ${s.toLowerCase()}`, `/bike-parkings/${id}`)
  }

  // Combined authorities list for backward compatibility
  const combinedAuthorities = [
    ...carParkings.map((c) => ({
      ...c,
      parkingType: "car",
      vehicles: [
        "Cars",
        ...(c.suvAllowed ? ["SUVs"] : []),
        ...(c.evCarCharging ? ["Electric vehicles"] : []),
      ],
      capTotal: c.carCapacity,
      capCar: c.carCapacity,
      cap2w: "",
      otherVehicle: "",
      accessConditions: c.sizeLimits || "",
    })),
    ...bikeParkings.map((b) => ({
      ...b,
      parkingType: "bike",
      vehicles: [
        "Two-wheelers",
        ...(b.evBikeCharging ? ["Electric vehicles"] : []),
      ],
      capTotal: b.bikeCapacity,
      capCar: "",
      cap2w: b.bikeCapacity,
      otherVehicle: "",
      accessConditions: b.helmetStorage
        ? `Helmet lockers: ${b.helmetLockerCount || "available"}`
        : "",
    })),
  ]

  const saveAuthority = async (a: any) => {
    if (a.parkingType === "bike" || a.id?.startsWith("bike_")) {
      await saveBikeParking(a)
    } else {
      await saveCarParking(a)
    }
  }

  const toggleAuthority = (id: string) => {
    if (id.startsWith("bike_")) toggleBikeParking(id)
    else toggleCarParking(id)
  }

  const setStatus = (id: string, s: PubStatus) => {
    if (id.startsWith("bike_")) setBikeParkingStatus(id, s)
    else setCarParkingStatus(id, s)
  }

  return (
    <Ctx.Provider
      value={{
        loading,
        carParkings,
        bikeParkings,
        authorities: combinedAuthorities,
        activity,
        toasts,
        saveCarParking,
        saveBikeParking,
        toggleCarParking,
        toggleBikeParking,
        setCarParkingStatus,
        setBikeParkingStatus,
        notify,
        saveAuthority,
        toggleAuthority,
        setStatus,
      }}
    >
      {loading ? (
        <div
          className="flex min-h-screen items-center justify-center text-sm text-slate-500"
          role="status"
        >
          Loading parking registries…
        </div>
      ) : (
        children
      )}
    </Ctx.Provider>
  )
}

export const fmtDate = (iso: string) =>
  iso
    ? new Date(iso).toLocaleDateString("en-IN", {
        day: "numeric",
        month: "short",
        year: "numeric",
      })
    : "—"
export const timeAgo = (iso: string) => {
  const h = (Date.now() - new Date(iso).getTime()) / 36e5
  if (h < 1) return "Just now"
  if (h < 24) return `${Math.floor(h)}h ago`
  return `${Math.floor(h / 24)}d ago`
}
export const fmtDuration = (s: number) =>
  `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, "0")}`
export const fmtSize = (b: number) =>
  b >= 1e6
    ? `${(b / 1e6).toFixed(1)} MB`
    : `${Math.max(1, Math.round(b / 1e3))} KB`
export const uniqueId = uid
