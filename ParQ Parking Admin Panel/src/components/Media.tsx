import { useRef, useState } from "react"
import {
  ArrowDown,
  ArrowUp,
  Film,
  ImagePlus,
  Loader2,
  Play,
  RefreshCw,
  Star,
  Trash2,
  X,
  AlertCircle,
  Maximize2,
} from "lucide-react"
import { Input, Modal, Photo, Select, cx } from "./ui"
import {
  IMAGE_CATEGORIES,
  IMAGE_MAX_MB,
  IMAGE_TYPES,
  VIDEO_MAX_MB,
  VIDEO_TYPES,
  fmtDuration,
  fmtSize,
  uniqueId,
  type Authority,
  type ImageItem,
  type VideoItem,
} from "../store"

type Patch = (fn: (a: Authority) => Partial<Authority>) => void
interface Pending {
  id: string
  name: string
  progress: number
}

const ext = (types: string[]) =>
  types
    .map((t) =>
      t.split("/")[1]
        .replace("quicktime", "mov")
        .replace("jpeg", "jpg")
        .toUpperCase(),
    )
    .join(", ")
const move = <T,>(l: T[], i: number, d: number) => {
  const n = [...l]
  const j = i + d
  if (j < 0 || j >= n.length) return n
  ;[n[i], n[j]] = [n[j], n[i]]
  return n
}
const wait = (ms: number) => new Promise((r) => setTimeout(r, ms))

function readVideo(url: string): Promise<{ duration: number thumb: string }> {
  return new Promise((resolve, reject) => {
    const v = document.createElement("video")
    const t = setTimeout(() => reject(new Error("timeout")), 8000)
    v.preload = "metadata"
    v.muted = true
    v.playsInline = true
    v.onerror = () => {
      clearTimeout(t)
      reject(new Error("unreadable"))
    }
    v.onloadedmetadata = () => {
      v.currentTime = Math.min(0.5, v.duration / 2 || 0)
    }
    v.onseeked = () => {
      clearTimeout(t)
      let thumb = ""
      try {
        const c = document.createElement("canvas")
        c.width = 320
        c.height =
          Math.round((320 * v.videoHeight) / (v.videoWidth || 1)) || 180
        c.getContext("2d")!.drawImage(v, 0, 0, c.width, c.height)
        thumb = c.toDataURL("image/jpeg", 0.7)
      } catch {
        /* thumbnail optional */
      }
      resolve({ duration: v.duration || 0, thumb })
    }
    v.src = url
  })
}

function useUploader(
  kind: "image" | "video",
  onDone: (
    f: File,
    url: string,
    meta?: { duration: number thumb: string },
  ) => void,
) {
  const [pending, setPending] = useState<Pending[]>([])
  const [errors, setErrors] = useState<string[]>([])
  const types = kind === "image" ? IMAGE_TYPES : VIDEO_TYPES
  const maxMb = kind === "image" ? IMAGE_MAX_MB : VIDEO_MAX_MB

  const validate = (f: File) => {
    if (!types.includes(f.type))
      return `“${f.name}” is not a supported ${kind} type. Use ${ext(types)}.`
    if (f.size > maxMb * 1e6)
      return `“${f.name}” is ${fmtSize(f.size)}. The limit is ${maxMb} MB per ${kind}.`
    if (f.size === 0) return `“${f.name}” is empty.`
    return null
  }
  const upload = async (files: File[]) => {
    const errs: string[] = []
    for (const f of files) {
      const bad = validate(f)
      if (bad) {
        errs.push(bad)
        continue
      }
      const id = uniqueId()
      setPending((p) => [...p, { id, name: f.name, progress: 0 }])
      const url = URL.createObjectURL(f)
      try {
        const steps = kind === "image" ? 5 : 8
        let meta: { duration: number thumb: string } | undefined
        const metaP = kind === "video" ? readVideo(url) : null
        for (let i = 1; i <= steps; i++) {
          await wait(120 + Math.random() * 120)
          setPending((p) =>
            p.map((x) =>
              x.id === id
                ? { ...x, progress: Math.min(95, (i / steps) * 100) }
                : x,
            ),
          )
        }
        if (metaP) meta = await metaP
        setPending((p) =>
          p.map((x) => (x.id === id ? { ...x, progress: 100 } : x)),
        )
        onDone(f, url, meta)
      } catch {
        URL.revokeObjectURL(url)
        errs.push(
          `“${f.name}” could not be read. The file may be corrupted — try exporting it again.`,
        )
      } finally {
        setPending((p) => p.filter((x) => x.id !== id))
      }
    }
    setErrors(errs)
  }
  return {
    pending,
    errors,
    clearErrors: () => setErrors([]),
    upload,
    types,
    maxMb,
  }
}

function DropZone({
  kind,
  multiple,
  onFiles,
  hint,
}: {
  kind: "image" | "video"
  multiple?: boolean
  onFiles: (f: File[]) => void
  hint: string
}) {
  const ref = useRef<HTMLInputElement>(null)
  const [over, setOver] = useState(false)
  const accept = (kind === "image" ? IMAGE_TYPES : VIDEO_TYPES).join(",")
  return (
    <div
      onDragOver={(e) => {
        e.preventDefault()
        setOver(true)
      }}
      onDragLeave={() => setOver(false)}
      onDrop={(e) => {
        e.preventDefault()
        setOver(false)
        onFiles(Array.from(e.dataTransfer.files))
      }}
      className={cx(
        "flex flex-col items-center rounded-xl border-2 border-dashed px-4 py-7 text-center transition-colors",
        over ? "border-brand bg-brand-soft" : "border-line bg-canvas",
      )}
    >
      <div className="mb-2 grid size-10 place-items-center rounded-full bg-white text-brand shadow-sm">
        {kind === "image" ? <ImagePlus size={20} /> : <Film size={20} />}
      </div>
      <p className="text-sm font-semibold">
        Drag {kind}s here or{" "}
        <button
          type="button"
          className="text-brand underline underline-offset-2"
          onClick={() => ref.current?.click()}
        >
          browse files
        </button>
      </p>
      <p className="mt-1 text-xs text-muted">{hint}</p>
      <input
        ref={ref}
        type="file"
        hidden
        multiple={multiple}
        accept={accept}
        aria-label={`Upload ${kind}s`}
        onChange={(e) => {
          onFiles(Array.from(e.target.files ?? []))
          e.target.value = ""
        }}
      />
    </div>
  )
}

function Progress({ items }: { items: Pending[] }) {
  if (!items.length) return null
  return (
    <ul className="space-y-2" aria-live="polite">
      {items.map((p) => (
        <li
          key={p.id}
          className="rounded-lg border border-line bg-white px-3 py-2.5"
        >
          <div className="flex items-center justify-between gap-2 text-[13px]">
            <span className="flex min-w-0 items-center gap-2">
              <Loader2 size={14} className="shrink-0 animate-spin text-brand" />
              <span className="truncate font-medium">{p.name}</span>
            </span>
            <span className="text-muted">{Math.round(p.progress)}%</span>
          </div>
          <div
            className="mt-2 h-1.5 overflow-hidden rounded-full bg-brand-soft"
            role="progressbar"
            aria-valuenow={Math.round(p.progress)}
            aria-valuemin={0}
            aria-valuemax={100}
          >
            <div
              className="h-full rounded-full bg-brand transition-all"
              style={{ width: `${p.progress}%` }}
            />
          </div>
        </li>
      ))}
    </ul>
  )
}

function Errors({ list, onClear }: { list: string[] onClear: () => void }) {
  if (!list.length) return null
  return (
    <div
      role="alert"
      className="flex gap-2 rounded-lg border border-bad/30 bg-bad-soft p-3 text-[13px] text-bad"
    >
      <AlertCircle size={16} className="mt-0.5 shrink-0" />
      <ul className="min-w-0 flex-1 space-y-1">
        {list.map((e, i) => (
          <li key={i}>{e}</li>
        ))}
      </ul>
      <button type="button" onClick={onClear} aria-label="Dismiss errors">
        <X size={16} />
      </button>
    </div>
  )
}

const IconBtn = ({
  label,
  onClick,
  disabled,
  children,
  active,
}: {
  label: string
  onClick: () => void
  disabled?: boolean
  children: React.ReactNode
  active?: boolean
}) => (
  <button
    type="button"
    title={label}
    aria-label={label}
    onClick={onClick}
    disabled={disabled}
    className={cx(
      "grid size-8 place-items-center rounded-md border transition-colors disabled:cursor-not-allowed disabled:opacity-35",
      active
        ? "border-brand bg-brand text-white"
        : "border-line bg-white text-charcoal hover:bg-brand-soft",
    )}
  >
    {children}
  </button>
)

export function ImageManager({ a, patch }: { a: Authority patch: Patch }) {
  const [view, setView] = useState<ImageItem | null>(null)
  const replaceRef = useRef<HTMLInputElement>(null)
  const replaceId = useRef("")
  const up = useUploader("image", (f, url) => {
    const item: ImageItem = {
      id: uniqueId(),
      src: url,
      category: "",
      caption: "",
      name: f.name,
      size: f.size,
    }
    patch((s) => ({
      images: [...s.images, item],
      coverId: s.coverId || item.id,
    }))
  })
  const upd = (id: string, p: Partial<ImageItem>) =>
    patch((s) => ({
      images: s.images.map((i) => (i.id === id ? { ...i, ...p } : i)),
    }))
  const remove = (id: string) =>
    patch((s) => {
      const images = s.images.filter((i) => i.id !== id)
      return {
        images,
        coverId: s.coverId === id ? (images[0]?.id ?? "") : s.coverId,
      }
    })
  const reorder = (i: number, d: number) =>
    patch((s) => ({ images: move(s.images, i, d) }))
  const replace = (files: File[]) => {
    const f = files[0]
    const id = replaceId.current
    if (!f) return
    if (!IMAGE_TYPES.includes(f.type)) return up.upload([f])
    if (f.size > IMAGE_MAX_MB * 1e6) return up.upload([f])
    upd(id, { src: URL.createObjectURL(f), name: f.name, size: f.size })
  }

  return (
    <div className="space-y-4">
      <DropZone
        kind="image"
        multiple
        onFiles={up.upload}
        hint={`${ext(IMAGE_TYPES)} · up to ${IMAGE_MAX_MB} MB each · only upload photos ParQ may publish; avoid faces and number plates`}
      />
      <Errors list={up.errors} onClear={up.clearErrors} />
      <Progress items={up.pending} />
      <input
        ref={replaceRef}
        type="file"
        hidden
        accept={IMAGE_TYPES.join(",")}
        aria-label="Replace image"
        onChange={(e) => {
          replace(Array.from(e.target.files ?? []))
          e.target.value = ""
        }}
      />
      {a.images.length === 0 && up.pending.length === 0 ? (
        <p className="rounded-lg bg-warn-soft px-3 py-2.5 text-[13px] text-warn">
          No images yet. Add at least a clear photo of the main entrance — it
          becomes the cover on the driver app card.
        </p>
      ) : (
        <ul className="grid gap-4 md:grid-cols-2">
          {a.images.map((im, i) => {
            const cover = im.id === a.coverId
            return (
              <li
                key={im.id}
                className={cx(
                  "overflow-hidden rounded-xl border bg-white",
                  cover ? "border-brand ring-1 ring-brand" : "border-line",
                )}
              >
                <div className="group relative">
                  <Photo src={im.src} className="aspect-[16/10] w-full" />
                  {cover && (
                    <span className="absolute top-2 left-2 flex items-center gap-1 rounded-full bg-brand px-2.5 py-1 text-xs font-semibold text-white">
                      <Star size={12} fill="currentColor" />
                      Cover image
                    </span>
                  )}
                  <span className="absolute top-2 right-2 rounded-full bg-ink/70 px-2 py-0.5 text-xs font-semibold text-white">
                    {i + 1}
                  </span>
                  <button
                    type="button"
                    onClick={() => setView(im)}
                    aria-label="Preview image"
                    className="absolute right-2 bottom-2 grid size-8 place-items-center rounded-md bg-white/90 text-ink opacity-0 transition-opacity group-hover:opacity-100 focus-visible:opacity-100"
                  >
                    <Maximize2 size={15} />
                  </button>
                </div>
                <div className="space-y-3 p-3.5">
                  <Select
                    aria-label="Image category"
                    value={im.category}
                    onChange={(e) => upd(im.id, { category: e.target.value })}
                  >
                    <option value="">Category (optional)</option>
                    {IMAGE_CATEGORIES.map((c) => (
                      <option key={c}>{c}</option>
                    ))}
                  </Select>
                  <Input
                    aria-label="Caption"
                    placeholder="Caption (optional) — e.g. Blue P sign above the ramp"
                    value={im.caption}
                    maxLength={120}
                    onChange={(e) => upd(im.id, { caption: e.target.value })}
                  />
                  <div className="flex items-center justify-between gap-2">
                    <p className="min-w-0 truncate text-xs text-muted">
                      {im.name} · {fmtSize(im.size)}
                    </p>
                    <div className="flex shrink-0 gap-1.5">
                      <IconBtn
                        label={
                          cover ? "Current cover image" : "Set as cover image"
                        }
                        active={cover}
                        disabled={cover}
                        onClick={() => patch(() => ({ coverId: im.id }))}
                      >
                        <Star
                          size={14}
                          fill={cover ? "currentColor" : "none"}
                        />
                      </IconBtn>
                      <IconBtn
                        label="Move earlier"
                        disabled={i === 0}
                        onClick={() => reorder(i, -1)}
                      >
                        <ArrowUp size={14} />
                      </IconBtn>
                      <IconBtn
                        label="Move later"
                        disabled={i === a.images.length - 1}
                        onClick={() => reorder(i, 1)}
                      >
                        <ArrowDown size={14} />
                      </IconBtn>
                      <IconBtn
                        label="Replace image"
                        onClick={() => {
                          replaceId.current = im.id
                          replaceRef.current?.click()
                        }}
                      >
                        <RefreshCw size={14} />
                      </IconBtn>
                      <IconBtn
                        label="Remove image"
                        onClick={() => remove(im.id)}
                      >
                        <Trash2 size={14} className="text-bad" />
                      </IconBtn>
                    </div>
                  </div>
                </div>
              </li>
            )
          })}
        </ul>
      )}
      <Modal
        open={!!view}
        onClose={() => setView(null)}
        title={view?.category || "Image preview"}
        wide
      >
        {view && (
          <>
            <img
              src={view.src}
              alt={view.caption || view.category || "Parking image"}
              className="max-h-[65vh] w-full rounded-lg bg-canvas object-contain"
            />
            {view.caption && (
              <p className="mt-3 text-sm text-muted">{view.caption}</p>
            )}
          </>
        )}
      </Modal>
    </div>
  )
}

export function VideoManager({ a, patch }: { a: Authority patch: Patch }) {
  const [view, setView] = useState<VideoItem | null>(null)
  const [replaceErr, setReplaceErr] = useState<string[]>([])
  const replaceRef = useRef<HTMLInputElement>(null)
  const replaceId = useRef("")
  const up = useUploader("video", (f, url, meta) => {
    const item: VideoItem = {
      id: uniqueId(),
      src: url,
      title: "",
      description: "",
      name: f.name,
      size: f.size,
      duration: meta?.duration ?? 0,
      thumb: meta?.thumb ?? "",
    }
    patch((s) => ({
      videos: [...s.videos, item],
      featuredVideoId: s.featuredVideoId || item.id,
    }))
  })
  const upd = (id: string, p: Partial<VideoItem>) =>
    patch((s) => ({
      videos: s.videos.map((v) => (v.id === id ? { ...v, ...p } : v)),
    }))
  const remove = (id: string) =>
    patch((s) => {
      const videos = s.videos.filter((v) => v.id !== id)
      return {
        videos,
        featuredVideoId:
          s.featuredVideoId === id ? (videos[0]?.id ?? "") : s.featuredVideoId,
      }
    })
  const replace = async (files: File[]) => {
    const f = files[0]
    if (!f) return
    if (!VIDEO_TYPES.includes(f.type))
      return setReplaceErr([
        `“${f.name}” is not a supported video type. Use ${ext(VIDEO_TYPES)}.`,
      ])
    if (f.size > VIDEO_MAX_MB * 1e6)
      return setReplaceErr([
        `“${f.name}” is ${fmtSize(f.size)}. The limit is ${VIDEO_MAX_MB} MB.`,
      ])
    const url = URL.createObjectURL(f)
    try {
      const meta = await readVideo(url)
      setReplaceErr([])
      upd(replaceId.current, {
        src: url,
        name: f.name,
        size: f.size,
        duration: meta.duration,
        thumb: meta.thumb,
      })
    } catch {
      setReplaceErr([`“${f.name}” could not be read. Try exporting it again.`])
    }
  }

  return (
    <div className="space-y-4">
      <DropZone
        kind="video"
        multiple
        onFiles={up.upload}
        hint={`${ext(VIDEO_TYPES)} · up to ${VIDEO_MAX_MB} MB each · e.g. the drive to the entrance, the exit route, the bay layout`}
      />
      <Errors
        list={[...up.errors, ...replaceErr]}
        onClear={() => {
          up.clearErrors()
          setReplaceErr([])
        }}
      />
      <Progress items={up.pending} />
      <input
        ref={replaceRef}
        type="file"
        hidden
        accept={VIDEO_TYPES.join(",")}
        aria-label="Replace video"
        onChange={(e) => {
          replace(Array.from(e.target.files ?? []))
          e.target.value = ""
        }}
      />
      {a.videos.length === 0 && up.pending.length === 0 ? (
        <p className="rounded-lg bg-canvas px-3 py-2.5 text-[13px] text-muted">
          Videos are optional. A short clip of the approach to the entrance
          helps drivers recognise it before they arrive.
        </p>
      ) : (
        <ul className="space-y-4">
          {a.videos.map((v, i) => {
            const featured = v.id === a.featuredVideoId
            return (
              <li
                key={v.id}
                className={cx(
                  "grid gap-4 rounded-xl border bg-white p-3.5 sm:grid-cols-[220px_1fr]",
                  featured ? "border-brand ring-1 ring-brand" : "border-line",
                )}
              >
                <button
                  type="button"
                  onClick={() => setView(v)}
                  aria-label={`Play ${v.title || v.name}`}
                  className="group relative aspect-video overflow-hidden rounded-lg bg-ink"
                >
                  {v.thumb ? (
                    <img
                      src={v.thumb}
                      alt=""
                      className="size-full object-cover"
                    />
                  ) : (
                    <span className="grid size-full place-items-center text-white/60">
                      <Film size={26} />
                    </span>
                  )}
                  <span className="absolute inset-0 grid place-items-center bg-ink/25 transition-colors group-hover:bg-ink/40">
                    <span className="grid size-11 place-items-center rounded-full bg-white/95 text-brand">
                      <Play size={18} fill="currentColor" />
                    </span>
                  </span>
                  {v.duration > 0 && (
                    <span className="absolute right-2 bottom-2 rounded bg-ink/80 px-1.5 py-0.5 text-xs font-semibold text-white">
                      {fmtDuration(v.duration)}
                    </span>
                  )}
                  {featured && (
                    <span className="absolute top-2 left-2 flex items-center gap-1 rounded-full bg-brand px-2.5 py-1 text-xs font-semibold text-white">
                      <Star size={12} fill="currentColor" />
                      Featured
                    </span>
                  )}
                </button>
                <div className="min-w-0 space-y-3">
                  <Input
                    aria-label="Video title"
                    placeholder="Title (optional) — e.g. Approach from FC Road"
                    value={v.title}
                    maxLength={80}
                    onChange={(e) => upd(v.id, { title: e.target.value })}
                  />
                  <Input
                    aria-label="Video description"
                    placeholder="Description (optional)"
                    value={v.description}
                    maxLength={200}
                    onChange={(e) => upd(v.id, { description: e.target.value })}
                  />
                  <div className="flex items-center justify-between gap-2">
                    <p className="min-w-0 truncate text-xs text-muted">
                      {v.name} · {fmtSize(v.size)}
                    </p>
                    <div className="flex shrink-0 gap-1.5">
                      <IconBtn
                        label={
                          featured
                            ? "Current featured video"
                            : "Set as featured video"
                        }
                        active={featured}
                        disabled={featured}
                        onClick={() => patch(() => ({ featuredVideoId: v.id }))}
                      >
                        <Star
                          size={14}
                          fill={featured ? "currentColor" : "none"}
                        />
                      </IconBtn>
                      <IconBtn
                        label="Move earlier"
                        disabled={i === 0}
                        onClick={() =>
                          patch((s) => ({ videos: move(s.videos, i, -1) }))
                        }
                      >
                        <ArrowUp size={14} />
                      </IconBtn>
                      <IconBtn
                        label="Move later"
                        disabled={i === a.videos.length - 1}
                        onClick={() =>
                          patch((s) => ({ videos: move(s.videos, i, 1) }))
                        }
                      >
                        <ArrowDown size={14} />
                      </IconBtn>
                      <IconBtn
                        label="Replace video"
                        onClick={() => {
                          replaceId.current = v.id
                          replaceRef.current?.click()
                        }}
                      >
                        <RefreshCw size={14} />
                      </IconBtn>
                      <IconBtn
                        label="Remove video"
                        onClick={() => remove(v.id)}
                      >
                        <Trash2 size={14} className="text-bad" />
                      </IconBtn>
                    </div>
                  </div>
                </div>
              </li>
            )
          })}
        </ul>
      )}
      <Modal
        open={!!view}
        onClose={() => setView(null)}
        title={view?.title || view?.name || "Video preview"}
        wide
      >
        {view && (
          <>
            <video
              src={view.src}
              controls
              autoPlay
              playsInline
              className="max-h-[65vh] w-full rounded-lg bg-ink"
            />
            {view.description && (
              <p className="mt-3 text-sm text-muted">{view.description}</p>
            )}
          </>
        )}
      </Modal>
    </div>
  )
}
