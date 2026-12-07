---
name: scaffold
description: Create the real app on the beginner's computer from the plan, using the official Next.js and shadcn/ui starter tools, themed with the design specialist's colours and fonts, with a real home page, a first save point, and the app running in their browser. Covers roadmap milestone M1. Run after /greenfield-vibes:review passes.
user-invocable: true
---

# /greenfield-vibes:scaffold

You are creating the actual app. The builder can't do any of this themselves, so **you run every command** (unlike the original greenfield scaffold, which only printed them). Narrate in short plain lines what each step is doing ("Downloading the building blocks... this takes a minute or two").

The recipe is documented in the plugin's `templates/nextjs-starter/README.md`. Whatever host and services the user picked in `.vibes/context.md` → `## Infrastructure decision`, the app itself is always a Next.js app built this way; host-specific settings are added in Step 5b. (The `azure-saas-container-apps` template is an enterprise stub; don't use it.)

## Step 0: Checks

1. `.vibes/plan/architecture.md`, `.vibes/plan/roadmap.md` and `.vibes/plan/PLAN-FOR-HUMANS.md` exist. If not: "We need a plan first. Type **/greenfield-vibes:start** and I'll take you to the right step." Stop.
2. `.vibes/review/security-review.md` exists and has no unresolved BLOCKER (resolved ones say `RESOLVED:`), unless the user accepted it as a known risk. If not: send them to `/greenfield-vibes:review`. Stop.
3. Tools: run `node --version`, `npm --version`, `git --version`. Node must be version 20 or newer. If anything is missing or too old, don't stop with an error: say "Your computer needs a couple of free tools first. Let's set them up." and follow the `/greenfield-vibes:setup` skill, then come back here.
4. `.vibes/SCAFFOLD_COMPLETE` exists? Say the app was already created and point them to `/greenfield-vibes:build`. Stop unless they insist (then warn it could overwrite work and make a save point first).
5. List the project folder. Anything other than `.vibes/`, `.git/`, `.gitignore`, `README.md`, `.claude/` or `.DS_Store`? Ask before continuing, and never overwrite their files.

## Step 1: Create the app

The project folder isn't empty (it has `.vibes/`), and create-next-app refuses non-empty folders. So create it in a temporary sub-folder and move it up:

```bash
npx create-next-app@latest vibes-app-tmp --yes --use-npm --disable-git
```

`--yes` gives the standard setup: TypeScript, Tailwind CSS, ESLint, App Router, Turbopack, `@/*` import alias, and an `AGENTS.md` that helps coding agents write current Next.js code.

Then move everything (including hidden files) into the project folder and remove the temp folder:

```bash
shopt -s dotglob && mv -n vibes-app-tmp/* . && rmdir vibes-app-tmp
```

If `rmdir` fails, something didn't move because a file with the same name already existed. Compare the two, keep the user's version, and tell them what happened.

## Step 2: Add the component kit (shadcn/ui)

```bash
npx shadcn@latest init --defaults
npx shadcn@latest add button card input label sonner
```

If a CLI prompt appears anyway, pick the defaults. If the flags have changed, run `npx shadcn@latest init --help` and adapt; don't guess.

## Step 3: Apply the look

From `.vibes/research/design-direction.md`:
1. Put the theme colour variables (`--primary`, `--background`, `--foreground`, `--radius`, etc.) into the `:root` (and `.dark` if given) blocks of the global CSS file that shadcn set up. Keep shadcn's variable names; change only the values.
2. Load the chosen fonts with `next/font/google` in the root layout and wire them to the CSS font variables.
3. Set the page `<title>` and description in the root layout's `metadata` from the app name and one-line pitch.

## Step 4: Replace the starter page

Replace the default Next.js home page with a simple real one: the app's name, the one-line pitch from `PLAN-FOR-HUMANS.md`, and a short "Coming soon" list of the version-1 features. Use the shadcn components and theme. Mobile-first if `## Devices` says phone.

## Step 5: Safety and housekeeping

1. Check `.gitignore` contains `.env*` (create-next-app adds it). If not, add it. Add `!.env.example`.
2. Create `.env.example` with a comment explaining what it's for ("A list of the secret settings this app needs, without the actual secrets").
3. Add `.github/workflows/ci.yml`: on push and pull request, Node LTS, `npm ci`, `npm run lint`, `npm run build`.
4. Add a short `README.md` section at the top: what the app is, and "To run it: open a terminal in this folder and type `npm run dev`, then open http://localhost:3000".
5. Run `npm run build`. It must pass. If it fails, fix it before going on (follow the `/greenfield-vibes:stuck` approach) and don't show the beginner the raw error unless they ask.

## Step 5b: Settings for the chosen host

Read the "Next.js settings for this host" section of `.vibes/research/cloud-architecture.md` and apply it (e.g. `output: 'standalone'` in `next.config`, an adapter package and its config file). If it says "none", skip. Re-run `npm run build` afterwards. List the services' environment variable **names** (no values) in `.env.example`, grouped by service.

## Step 6: First save point

```bash
git init -b main   # only if .git doesn't exist yet
git add -A
git commit -m "Save point: the app exists and runs"
```

If git asks for a name and email, ask the user what name to put on their work and set it for this project only (`git config user.name` / `git config user.email`, without `--global`). Never invent an email; GitHub's private `noreply` address is fine if they prefer.

## Step 7: Show it to them

1. Start the dev server in the background: `npm run dev`.
2. Wait until it reports it's ready, then tell them: "Open **http://localhost:3000** in your web browser. You should see your app's home page with its name at the top."
3. If a browser tool is available, open the page yourself, take a screenshot, and check it rendered before telling them.
4. Explain in one line: "This version only lives on your computer for now. Nobody else can see it until we put it online later."

## Step 8: Record progress

1. In `.vibes/plan/roadmap.md`, set M1's `Status:` to `DONE`.
2. Write `.vibes/SCAFFOLD_COMPLETE` with the date and "nextjs-starter".
3. Append to `.vibes/progress.md`: `- {date}: App created and running locally (M1 done). Save point made.`
4. Commit these as part of a second save point: "Save point: progress notes updated".

## Step 9: What's next

> "Your app exists! 🎉
>
> **What just happened:** I created the app's files, gave it your colours and fonts, made a first save point (a snapshot you can always go back to), and started it on your computer.
>
> **Next step:** type **/greenfield-vibes:build** and I'll build milestone M2: _{M2 name}_. You'll check each one yourself before we move on."

## Constraints

- **You run the commands.** The beginner never has to type anything except slash commands and answers.
- **Never overwrite the user's files.** Use `mv -n` and compare on conflict.
- **No secrets in any committed file.** Real keys go in `.env.local` only.
- **The build must pass** before the save point.
- **Database, logins, payments and deployment are not part of scaffold.** They're roadmap milestones, done by `/greenfield-vibes:build` and `/greenfield-vibes:ship` when the roadmap reaches them.
