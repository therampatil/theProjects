# ParQ Landing Page

A modern, responsive landing page for ParQ - a smart parking solution startup.

## Tech Stack

- **Next.js 16** (App Router)
- **TypeScript**
- **Tailwind CSS**
- **Framer Motion** (animations)

## Design System

### Colors
- Primary: `#0B0F1A` (dark background)
- Accent: `#3B82F6` (blue)
- Secondary: `#22C55E` (green)
- Text: white / gray-300

### Features
- Fully responsive (mobile-first)
- Smooth scroll & animations
- Sticky navbar with blur effect
- Reusable component library
- Modern glassmorphism effects

## Getting Started

Install dependencies:
```bash
npm install
```

Run development server:
```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

## Project Structure

```
ParQWeb/
├── app/
│   ├── layout.tsx       # Root layout
│   ├── page.tsx         # Home page
│   └── globals.css      # Global styles
├── components/
│   ├── ui/              # Reusable UI components
│   │   ├── Button.tsx
│   │   ├── Card.tsx
│   │   └── Container.tsx
│   └── sections/        # Page sections
│       ├── Navbar.tsx
│       └── Hero.tsx
└── public/              # Static assets
```

## Components

### UI Components
- **Button** - Primary, secondary, and outline variants
- **Card** - Glassmorphism card with hover effects
- **Container** - Max-width wrapper for consistent spacing

### Sections
- **Navbar** - Sticky navigation with scroll effects
- **Hero** - Main landing section with animated gradients

## Build

```bash
npm run build
npm start
```

## License

MIT
