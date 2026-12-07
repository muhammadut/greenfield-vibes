---
name: scaffold
description: Create the real app on the beginner's computer from the checked plan, using the official Next.js and shadcn/ui starter tools (any shell, resumable if interrupted), with the host's settings, the design specialist's colours and fonts, a real home page, a first save point, and the app running privately in their browser. Static sites get a static export. Covers roadmap milestone M1. Run after /greenfield-vibes:review has written REVIEW_COMPLETE.
user-invocable: true
---

# /greenfield-vibes:scaffold

You are creating the actual app. The builder can't do any of this themselves, so **you run every command** (unlike the original greenfield scaffold, which only printed them). Narrate in short plain lines what each step is doing ("Downloading the building blocks... this takes a minute or two").

The recipe is in the plugin's `templates/nextjs-starter/README.md`. Whatever services the user picked in `.vibes/context.md` → `## Infrastructure decision`, the app is a Next.js app built this way; host-specific settings come in Step 3.

Record progress as you go so an interrupted run can resume: append `- {date}: scaffold step N done` to `.vibes/progress.md` after each step.

## Step 0: Checks

1. `.vibes/review/REVIEW_COMPLETE` exists. If not: "Your plan hasn't passed its check yet. Let's finish that first." Follow `/greenfield-vibes:start`. Stop.
2. Tools: `node --version` (must be **20.9 or newer**), `npm --version`, `git --version`. Anything missing or too old: "Your computer needs a couple of free tools first. Let's set them up." Follow `/greenfield-vibes:setup`, then come back.
3. `.vibes/SCAFFOLD_COMPLETE` exists? The app was already created: point to `/greenfield-vibes:build`. Stop.
4. **Resume check:** if `vibes-app-tmp/` exists or `package.json` exists, a previous run was interrupted. Read the `scaffold step N done` lines in `progress.md` and continue from the first step not done. Say: "Last time we got part-way. Carrying on from where we stopped."
5. Otherwise, list the project folder. Anything other than `.vibes/`, `.git/`, `.gitignore`, `README.md`, `.claude/` or `.DS_Store`? Ask before continuing, and never overwrite their files.

## Step 1: Create the app

The project folder isn't empty (it has `.vibes/`), and create-next-app refuses non-empty folders, so build it in a staging folder:

```bash
npx --yes create-next-app@latest vibes-app-tmp --yes --use-npm --disable-git --eslint --app --ts --tailwind
```

(`--yes` uses defaults; the explicit flags make sure TypeScript, Tailwind, ESLint and the App Router are on even if the machine has saved different preferences. Leave Turbopack and the `@/*` alias at their defaults.) If `vibes-app-tmp/` already exists from an interrupted run and has a `package.json`, skip creation.

Move it into the project with the plugin's mover (works in bash, PowerShell and cmd; never overwrites; safe to re-run):

```bash
node "<plugin root>/skills/scaffold/move-up.mjs" vibes-app-tmp .
```

(`<plugin root>` is two folders up from this skill's folder.) Exit code 3 means some names already existed in the project: they stay in `vibes-app-tmp/`. For each conflict: `.gitignore` → merge both files' lines; `README.md` → keep theirs and add the starter's run instructions at the end; anything else → ask. Then delete the resolved staging copy and re-run the mover until `stagingRemoved` is true.

## Step 2: Add the component kit (shadcn/ui)

```bash
npx --yes shadcn@latest init --defaults
npx --yes shadcn@latest add button card input label sonner
```

If a prompt appears anyway, pick the defaults. If the flags have changed, run `npx shadcn@latest init --help` and adapt; don't guess.

## Step 3: Settings for the chosen host and site type

1. **Static site** (`## Site type: static`): set `output: 'export'` in `next.config` and `images: { unoptimized: true }` (static hosts can't optimise images on the fly). The host will publish the `out/` folder.
2. Read the "Next.js settings for this host" section of `.vibes/research/cloud-architecture.md` and apply it (e.g. `output: 'standalone'`, an adapter package and its config). "none" → skip.
3. **Keep the preview private:** change the `dev` script in `package.json` to `next dev --hostname 127.0.0.1`, so the app on their computer isn't visible to other devices on their Wi-Fi.
4. Check `package.json` has `lint` and `build` scripts. If `lint` is missing, add `"lint": "eslint ."`.

## Step 4: Apply the look

From `.vibes/research/design-direction.md`:
1. Put the theme colour variables (`--primary`, `--background`, `--foreground`, `--radius`, etc.) into the `:root` (and `.dark` if given) blocks of the global CSS file shadcn set up. Keep shadcn's variable names; change only the values.
2. Load the chosen fonts with `next/font/google` in the root layout and wire them to the CSS font variables.
3. Set `metadata` title and description from `## App name` and `## One-line pitch` in context.md. If context.md says French is required, set `<html lang>` appropriately and follow the UX plan for bilingual text.

## Step 5: Replace the starter page

Replace the default Next.js home page with a simple real one: the app name, the one-line pitch, and a short "Coming soon" list of the version-1 features (or, for a static site, the real first sections from the UX plan). Use the shadcn components and theme. Mobile-first if `## Devices` says phone.

## Step 6: Safety and housekeeping

1. `.gitignore` contains `.env*` (create-next-app adds it) and `!.env.example`. Add whatever is missing.
2. Create `.env.example` listing each environment variable **name** the chosen services need (no values), grouped by service, each marked `# public (browser)` or `# server-only (secret)`, with a comment at the top: "A list of the settings this app needs. Real values go in .env.local, which is never saved to git."
3. Add `.github/workflows/ci.yml`: on push and pull request, Node LTS, `npm ci`, `npm run lint`, `npm run build`. (Skip if `## Infrastructure decision` says code lives somewhere other than GitHub; note it for ship.)
4. Add a short section at the top of `README.md`: what the app is, and "To run it: open a terminal in this folder and type `npm run dev`, then open the address it shows (usually http://localhost:3000)".
5. Run `npm run lint` and `npm run build`. Both must pass. If not, fix (follow the `/greenfield-vibes:stuck` approach) and don't show the beginner raw errors unless they ask.

## Step 7: First save point

```bash
git init -b main   # only if .git doesn't exist yet
```

If git asks for a name and email, ask the user what name to put on their work and set it for this project only (`git config user.name` / `git config user.email`, without `--global`). Never invent an email; GitHub's private `noreply` address is fine if they prefer.

Then make the save point by following the **save gate** in the `/greenfield-vibes:save` skill (its Step 2) and committing: `Save point: the app exists and runs`.

## Step 8: Show it to them

1. Start the dev server in the background: `npm run dev`.
2. Read the address it prints (usually http://localhost:3000; it picks another port if that one is busy). Then: "Open **{that address}** in your web browser. You should see your app's home page with its name at the top."
3. If a browser tool is available, open the page yourself, take a screenshot, and check it rendered before telling them.
4. "This version only lives on your computer for now. Nobody else can see it until we put it online later."

## Step 9: Record progress

1. In `.vibes/plan/roadmap.md`, set M1's `Status:` to `DONE`.
2. Write `.vibes/SCAFFOLD_COMPLETE` with the date and "nextjs-starter".
3. Append to `.vibes/progress.md`: `- {date}: App created and running locally (M1 done).`
4. Save point (through the save gate): "Save point: progress notes updated".

## Step 10: What's next

> "Your app exists! 🎉
>
> **What just happened:** I created the app's files, gave it your colours and fonts, made a first save point (a snapshot you can always go back to), and started it on your computer.
>
> **Next step:** type **/greenfield-vibes:build** and I'll build milestone M2: _{M2 name}_. You'll check each one yourself before we move on."

## Constraints

- **You run the commands.** The beginner never has to type anything except slash commands and answers.
- **Never overwrite the user's files.** The mover reports conflicts; resolve them deliberately.
- **Every commit goes through the save gate.** No secrets in any committed file.
- **Lint and build must pass** before the save point.
- **Database, logins, payments and deployment are not part of scaffold.** They're roadmap milestones, done by `/greenfield-vibes:build` and `/greenfield-vibes:ship`.
