# Margly (मार्गली) Platform MVP

> **"Highway Breakdowns, Fixed Fast." / "हर मार्ग का भरोसेमंद मैकेनिक।"**

Production-structured monorepo for India's on-demand highway truck mechanic marketplace.

## Monorepo Structure
- `packages/margly_core` — Shared Dart package (models, brand theme, Hindi/English l10n, pricing engine, Mock & Supabase repository contract, reusable high-contrast widgets).
- `apps/margly_driver` — Flutter App #1 (**Margly**): Driver & Truck Owner SOS App (Android, iOS & Flutter Web SOS portal).
- `apps/margly_partner` — Flutter App #2 (**Margly Partner**): Highway Mechanic App with incoming SOS dark alert modal, OTP verify, itemized quote builder, earnings ledger & Pro ₹399/mo subscription.
- `apps/margly_web` — Next.js (App Router + Tailwind CSS + Recharts + TanStack Table): Public site (`/`), live public tracking (`/track/[token]`), Fleet B2B portal (`/fleet`), and **Enterprise Admin Command Center** (`/admin/*` — all 11 modules, 5 sidebar sections, `Cmd+K` search, War Room live map, split-screen KYC, RBAC matrix, immutable audit logs).
- `supabase/` — PostgreSQL + PostGIS migrations (`001`–`004`), strict RBAC RLS, atomic RPCs, and Edge Functions (`dispatch-worker`, `send-sos-push`, `razorpay-webhook`, `generate-invoice`).
- `assets_brand/` — Watermark-cleaned, optimized logos and distinct app launcher icons (`Margly` vs `Margly Partner`).
- `docs/` — Original product, tech stack, admin, and design prompt blueprints plus master logo backups.

## Quick Start

### 1. Shared Core & Flutter Apps
Copy `.env.example` to `.env` when ready for live Supabase keys (defaults run in interactive NH-48 Demo/Mock Mode with zero paid API keys):
```powershell
flutter pub get
dart analyze packages/margly_core apps/margly_driver apps/margly_partner
dart test packages/margly_core
flutter test apps/margly_driver
flutter test apps/margly_partner

# Run Driver App (Chrome Web or Android)
cd apps/margly_driver
flutter run -d chrome

# Run Partner App
cd apps/margly_partner
flutter run
```

### 2. Next.js Web Platform (Site + Fleet + 11-Module Admin Ops)
```powershell
cd apps/margly_web
npm install
npm run dev      # http://localhost:3000
npm run build    # Production build check
```
Open:
- Public site: `http://localhost:3000`
- Live tracking link: `http://localhost:3000/track/track-7b19e4`
- Fleet B2B portal: `http://localhost:3000/fleet`
- Admin Command Center: `http://localhost:3000/admin/dashboard`

### 3. Supabase Backend
Apply migrations inside `supabase/migrations/` (`001_init_schema.sql` → `004_seed_demo.sql`) to any PostgreSQL + PostGIS Supabase project, then deploy Edge Functions in `supabase/functions/`.
