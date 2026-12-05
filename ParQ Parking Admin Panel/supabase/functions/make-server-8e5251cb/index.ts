import { Hono } from "npm:hono"
import { cors } from "npm:hono/cors"
import { logger } from "npm:hono/logger"
import { createClient } from "jsr:@supabase/supabase-js@2.49.8"

const app = new Hono()
const prefix = "/make-server-8e5251cb"
const mediaBucket = "make-8e5251cb-media"

app.use("*", logger(console.log))
app.use(
  "/*",
  cors({
    origin: "*",
    allowHeaders: ["Content-Type", "Authorization"],
    allowMethods: ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    exposeHeaders: ["Content-Length"],
    maxAge: 600,
  }),
)

const adminClient = () =>
  createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  )

async function requireAdmin(c: any) {
  const token = c.req.header("Authorization")?.replace(/^Bearer\s+/i, "")
  if (!token) return null

  const client = adminClient()
  const { data: auth, error } = await client.auth.getUser(token)
  if (error || !auth.user) return null

  const { data: profile } = await client
    .from("admin_profiles")
    .select("user_id")
    .eq("user_id", auth.user.id)
    .eq("is_active", true)
    .maybeSingle()
  return profile ? auth.user : null
}

app.use(`${prefix}/*`, async (c, next) => {
  if (c.req.path === `${prefix}/health`) return next()
  const user = await requireAdmin(c)
  if (!user) return c.json({ error: "Unauthorized" }, 401)
  c.set("user", user)
  await next()
})

const snake = (key: string) => key.replace(/([A-Z])/g, "_$1").toLowerCase()
const camel = (key: string) =>
  key.replace(/_([a-z0-9])/g, (_match, letter) => letter.toUpperCase())

function authorityFromRow(row: any) {
  const prices = (row.authority_prices ?? [])
    .sort((a: any, b: any) => a.sort_order - b.sort_order)
    .map(({ sort_order: _sort, authority_id: _authority, ...price }: any) =>
      Object.fromEntries(
        Object.entries(price).map(([key, value]) => [camel(key), value]),
      ),
    )
  const media = (row.authority_media ?? []).sort(
    (a: any, b: any) => a.sort_order - b.sort_order,
  )
  const images = media
    .filter((item: any) => item.media_type === "image")
    .map((item: any) => ({
      id: item.id,
      src: item.src,
      category: item.category,
      caption: item.caption,
      name: item.file_name,
      size: Number(item.file_size),
    }))
  const videos = media
    .filter((item: any) => item.media_type === "video")
    .map((item: any) => ({
      id: item.id,
      src: item.src,
      title: item.title,
      description: item.description,
      name: item.file_name,
      size: Number(item.file_size),
      duration: Number(item.duration),
      thumb: item.thumb,
    }))
  const {
    authority_prices: _prices,
    authority_media: _media,
    created_at: _created,
    ...base
  } = row
  return {
    ...Object.fromEntries(
      Object.entries(base).map(([key, value]) => [camel(key), value]),
    ),
    prices,
    images,
    videos,
  }
}

function authorityToRow(authority: any) {
  const {
    prices: _prices,
    images: _images,
    videos: _videos,
    ...base
  } = authority
  return Object.fromEntries(
    Object.entries(base).map(([key, value]) => [snake(key), value]),
  )
}

app.get(`${prefix}/health`, (c) => c.json({ status: "ok" }))

app.get(`${prefix}/authorities`, async (c) => {
  const { data, error } = await adminClient()
    .from("authorities")
    .select("*, authority_prices(*), authority_media(*)")
    .order("updated_at", { ascending: false })
  if (error) return c.json({ error: error.message }, 500)
  return c.json({ authorities: (data ?? []).map(authorityFromRow) })
})

async function saveAuthority(authority: any) {
  const client = adminClient()
  const { error } = await client
    .from("authorities")
    .upsert(authorityToRow(authority))
  if (error) throw error

  const { error: priceDeleteError } = await client
    .from("authority_prices")
    .delete()
    .eq("authority_id", authority.id)
  if (priceDeleteError) throw priceDeleteError
  if (authority.prices?.length) {
    const { error: priceError } = await client.from("authority_prices").insert(
      authority.prices.map((price: any, index: number) => ({
        ...Object.fromEntries(
          Object.entries(price).map(([key, value]) => [snake(key), value]),
        ),
        authority_id: authority.id,
        sort_order: index,
      })),
    )
    if (priceError) throw priceError
  }

  const { error: mediaDeleteError } = await client
    .from("authority_media")
    .delete()
    .eq("authority_id", authority.id)
  if (mediaDeleteError) throw mediaDeleteError
  const media = [
    ...(authority.images ?? []).map((item: any, index: number) => ({
      id: item.id,
      authority_id: authority.id,
      media_type: "image",
      src: item.src,
      category: item.category,
      caption: item.caption,
      file_name: item.name,
      file_size: item.size,
      sort_order: index,
    })),
    ...(authority.videos ?? []).map((item: any, index: number) => ({
      id: item.id,
      authority_id: authority.id,
      media_type: "video",
      src: item.src,
      title: item.title,
      description: item.description,
      file_name: item.name,
      file_size: item.size,
      duration: item.duration,
      thumb: item.thumb,
      sort_order: index,
    })),
  ]
  if (media.length) {
    const { error: mediaError } = await client
      .from("authority_media")
      .insert(media)
    if (mediaError) throw mediaError
  }
}

function parkingFromRow(
  row: any,
  priceRel = "car_parking_prices",
  mediaRel = "car_parking_media",
) {
  const prices = (row[priceRel] ?? [])
    .sort((a: any, b: any) => a.sort_order - b.sort_order)
    .map(({ sort_order: _sort, parking_id: _p, ...price }: any) =>
      Object.fromEntries(
        Object.entries(price).map(([key, value]) => [camel(key), value]),
      ),
    )
  const media = (row[mediaRel] ?? []).sort(
    (a: any, b: any) => a.sort_order - b.sort_order,
  )
  const images = media
    .filter((item: any) => item.media_type === "image")
    .map((item: any) => ({
      id: item.id,
      src: item.src,
      category: item.category,
      caption: item.caption,
      name: item.file_name,
      size: Number(item.file_size),
    }))
  const videos = media
    .filter((item: any) => item.media_type === "video")
    .map((item: any) => ({
      id: item.id,
      src: item.src,
      title: item.title,
      description: item.description,
      name: item.file_name,
      size: Number(item.file_size),
      duration: Number(item.duration),
      thumb: item.thumb,
    }))
  const { [priceRel]: _p, [mediaRel]: _m, created_at: _created, ...base } = row
  return {
    ...Object.fromEntries(
      Object.entries(base).map(([key, value]) => [camel(key), value]),
    ),
    prices,
    images,
    videos,
  }
}

async function saveCarParking(parking: any) {
  const client = adminClient()
  const { prices: _prices, images: _images, videos: _videos, ...base } = parking
  const row = Object.fromEntries(
    Object.entries(base).map(([key, value]) => [snake(key), value]),
  )
  const { error } = await client.from("car_parkings").upsert(row)
  if (error) throw error

  await client.from("car_parking_prices").delete().eq("parking_id", parking.id)
  if (parking.prices?.length) {
    const { error: priceError } = await client
      .from("car_parking_prices")
      .insert(
        parking.prices.map((price: any, index: number) => ({
          ...Object.fromEntries(
            Object.entries(price).map(([key, value]) => [snake(key), value]),
          ),
          parking_id: parking.id,
          sort_order: index,
        })),
      )
    if (priceError) throw priceError
  }

  await client.from("car_parking_media").delete().eq("parking_id", parking.id)
  const media = [
    ...(parking.images ?? []).map((item: any, index: number) => ({
      id: item.id,
      parking_id: parking.id,
      media_type: "image",
      src: item.src,
      category: item.category,
      caption: item.caption,
      file_name: item.name,
      file_size: item.size,
      sort_order: index,
    })),
    ...(parking.videos ?? []).map((item: any, index: number) => ({
      id: item.id,
      parking_id: parking.id,
      media_type: "video",
      src: item.src,
      title: item.title,
      description: item.description,
      file_name: item.name,
      file_size: item.size,
      duration: item.duration,
      thumb: item.thumb,
      sort_order: index,
    })),
  ]
  if (media.length) {
    const { error: mediaError } = await client
      .from("car_parking_media")
      .insert(media)
    if (mediaError) throw mediaError
  }
}

async function saveBikeParking(parking: any) {
  const client = adminClient()
  const { prices: _prices, images: _images, videos: _videos, ...base } = parking
  const row = Object.fromEntries(
    Object.entries(base).map(([key, value]) => [snake(key), value]),
  )
  const { error } = await client.from("bike_parkings").upsert(row)
  if (error) throw error

  await client.from("bike_parking_prices").delete().eq("parking_id", parking.id)
  if (parking.prices?.length) {
    const { error: priceError } = await client
      .from("bike_parking_prices")
      .insert(
        parking.prices.map((price: any, index: number) => ({
          ...Object.fromEntries(
            Object.entries(price).map(([key, value]) => [snake(key), value]),
          ),
          parking_id: parking.id,
          sort_order: index,
        })),
      )
    if (priceError) throw priceError
  }

  await client.from("bike_parking_media").delete().eq("parking_id", parking.id)
  const media = [
    ...(parking.images ?? []).map((item: any, index: number) => ({
      id: item.id,
      parking_id: parking.id,
      media_type: "image",
      src: item.src,
      category: item.category,
      caption: item.caption,
      file_name: item.name,
      file_size: item.size,
      sort_order: index,
    })),
    ...(parking.videos ?? []).map((item: any, index: number) => ({
      id: item.id,
      parking_id: parking.id,
      media_type: "video",
      src: item.src,
      title: item.title,
      description: item.description,
      file_name: item.name,
      file_size: item.size,
      duration: item.duration,
      thumb: item.thumb,
      sort_order: index,
    })),
  ]
  if (media.length) {
    const { error: mediaError } = await client
      .from("bike_parking_media")
      .insert(media)
    if (mediaError) throw mediaError
  }
}

app.get(`${prefix}/car-parkings`, async (c) => {
  const { data, error } = await adminClient()
    .from("car_parkings")
    .select("*, car_parking_prices(*), car_parking_media(*)")
    .order("updated_at", { ascending: false })
  if (error) return c.json({ error: error.message }, 500)
  return c.json({
    carParkings: (data ?? []).map((r: any) =>
      parkingFromRow(r, "car_parking_prices", "car_parking_media"),
    ),
  })
})

app.put(`${prefix}/car-parkings/:id`, async (c) => {
  try {
    const parking = await c.req.json()
    await saveCarParking({ ...parking, id: c.req.param("id") })
    return c.json({ ok: true })
  } catch (error) {
    console.log("Car parking save failed", error)
    return c.json({ error: String(error) }, 500)
  }
})

app.post(`${prefix}/car-parkings/bulk`, async (c) => {
  try {
    const { parkings } = await c.req.json()
    for (const p of parkings) await saveCarParking(p)
    return c.json({ ok: true })
  } catch (error) {
    return c.json({ error: String(error) }, 500)
  }
})

app.get(`${prefix}/bike-parkings`, async (c) => {
  const { data, error } = await adminClient()
    .from("bike_parkings")
    .select("*, bike_parking_prices(*), bike_parking_media(*)")
    .order("updated_at", { ascending: false })
  if (error) return c.json({ error: error.message }, 500)
  return c.json({
    bikeParkings: (data ?? []).map((r: any) =>
      parkingFromRow(r, "bike_parking_prices", "bike_parking_media"),
    ),
  })
})

app.put(`${prefix}/bike-parkings/:id`, async (c) => {
  try {
    const parking = await c.req.json()
    await saveBikeParking({ ...parking, id: c.req.param("id") })
    return c.json({ ok: true })
  } catch (error) {
    console.log("Bike parking save failed", error)
    return c.json({ error: String(error) }, 500)
  }
})

app.post(`${prefix}/bike-parkings/bulk`, async (c) => {
  try {
    const { parkings } = await c.req.json()
    for (const p of parkings) await saveBikeParking(p)
    return c.json({ ok: true })
  } catch (error) {
    return c.json({ error: String(error) }, 500)
  }
})

app.post(`${prefix}/authorities/bulk`, async (c) => {
  try {
    const { authorities } = await c.req.json()
    for (const authority of authorities) await saveAuthority(authority)
    return c.json({ ok: true })
  } catch (error) {
    console.log("Bulk authority save failed", error)
    return c.json({ error: String(error) }, 500)
  }
})

app.put(`${prefix}/authorities/:id`, async (c) => {
  try {
    const authority = await c.req.json()
    await saveAuthority({ ...authority, id: c.req.param("id") })
    return c.json({ ok: true })
  } catch (error) {
    console.log("Authority save failed", error)
    return c.json({ error: String(error) }, 500)
  }
})

app.get(`${prefix}/activity`, async (c) => {
  const { data, error } = await adminClient()
    .from("activity_log")
    .select("id, text, link, occurred_at")
    .order("occurred_at", { ascending: false })
    .limit(20)
  if (error) return c.json({ error: error.message }, 500)
  return c.json({
    activity: (data ?? []).map((item) => ({
      id: item.id,
      text: item.text,
      link: item.link,
      at: item.occurred_at,
    })),
  })
})

app.post(`${prefix}/activity`, async (c) => {
  const user = c.get("user")
  const item = await c.req.json()
  const authorityId = item.link?.match(/^\/authorities\/([^/]+)/)?.[1] ?? null
  const { error } = await adminClient().from("activity_log").insert({
    id: item.id,
    actor_id: user.id,
    authority_id: authorityId,
    text: item.text,
    link: item.link,
    occurred_at: item.at,
  })
  if (error) return c.json({ error: error.message }, 500)
  return c.json({ ok: true })
})

app.post(`${prefix}/upload`, async (c) => {
  try {
    const client = adminClient()
    const { data: buckets } = await client.storage.listBuckets()
    if (!buckets?.some((bucket) => bucket.name === mediaBucket)) {
      const { error } = await client.storage.createBucket(mediaBucket, {
        public: true,
      })
      if (error) throw error
    }
    const form = await c.req.formData()
    const file = form.get("file")
    if (!(file instanceof File))
      return c.json({ error: "File is required" }, 400)
    const safeName = file.name.replace(/[^a-zA-Z0-9._-]/g, "_")
    const path = `${Date.now()}-${crypto.randomUUID().slice(0, 8)}-${safeName}`
    const { error } = await client.storage
      .from(mediaBucket)
      .upload(path, file, { contentType: file.type })
    if (error) throw error
    const { data } = client.storage.from(mediaBucket).getPublicUrl(path)
    return c.json({ url: data.publicUrl })
  } catch (error) {
    console.log("Upload failed", error)
    return c.json({ error: String(error) }, 500)
  }
})

Deno.serve(app.fetch)
