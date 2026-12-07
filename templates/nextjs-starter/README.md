# nextjs-starter (default for greenfield-vibes, any host)

> **Status: v0.1.0, recipe-based.** This template has no copied files on purpose. `/greenfield-vibes:scaffold` builds the app with the official starter tools at their latest versions, then applies the plan. Pre-written template files go stale within months; the official tools don't.

The **app** is always the same Next.js + Tailwind + shadcn/ui starter. The **services** (host, database, logins, email, ...) are whatever the user picked in `.vibes/context.md` → `## Infrastructure decision` (see `skills/init/stack-options.md`). Host-specific Next.js settings come from the cloud-architect's "Next.js settings for this host" section (scaffold Step 5b). The table below shows the default services.

## What you get (default services)

| Piece | Tool | Why it's the beginner default |
|---|---|---|
| App framework | Next.js (App Router, TypeScript, Turbopack) via `create-next-app --yes` | The most-used React framework; Claude knows it well; ships an `AGENTS.md` that keeps coding agents on current APIs |
| Styling | Tailwind CSS (included by `create-next-app`) | Styles live next to the markup, so there's less to explain |
| Components | shadcn/ui via `shadcn init --defaults` | Good-looking parts whose code lives in the project, so Claude can change anything |
| Accounts, database, files | Supabase (free tier) | One service and one dashboard for login, Postgres and storage. Row Level Security keeps data private |
| Hosting | Vercel (free Hobby tier) | Import from GitHub in a few clicks; every push deploys; one-click rollback |
| Backup and history | Git + GitHub (private repo) | Save points and an online copy |
| Payments (optional) | Stripe Checkout | Card details never touch the app |

## Recipe (what scaffold runs)

```bash
npx --yes create-next-app@latest vibes-app-tmp --yes --use-npm --disable-git --eslint --app --ts --tailwind
node <plugin>/skills/scaffold/move-up.mjs vibes-app-tmp .     # any shell; never overwrites; resumable
npx --yes shadcn@latest init --defaults
npx --yes shadcn@latest add button card input label sonner
```

Then, from the plan:
0. Host/site settings: static sites get `output: 'export'` + unoptimized images (publish `out/`); other hosts get the cloud-architect's "Next.js settings for this host"; the dev script binds `127.0.0.1`.
1. Theme colour variables from `design-direction.md` → the global CSS file shadcn created.
2. Fonts via `next/font/google` in the root layout; app name and description in `metadata`.
3. Real home page (name, pitch, "coming soon" list of v1 features).
4. `.gitignore` has `.env*` and `!.env.example`; `.env.example` added.
5. `.github/workflows/ci.yml`: `npm ci`, `npm run lint`, `npm run build`.
6. `npm run build` passes → `git init` → first save point → `npm run dev` → user opens localhost:3000.

The database, logins, payments and the deploy are **not** part of scaffold. They're roadmap milestones (`/greenfield-vibes:build`) and `/greenfield-vibes:ship`, so each arrives with its own click-by-click setup when it's needed.

## When it's not the right template

- Native mobile app (App Store / Play Store): not covered in v0.1. A mobile-friendly web app is the default instead.
- The plan explicitly needs Azure, regulated hosting, or a separate backend service: use `azure-saas-container-apps` (stub, advanced users only).
