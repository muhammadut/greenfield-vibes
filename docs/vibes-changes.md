# What greenfield-vibes changes (vs greenfield v0.1.0)

greenfield-vibes started as a verbatim copy of `muhammadut/greenfield-plugin` at commit `a64aae2` (see the first commit in this repo). Everything below is layered on top. The original plugin is untouched.

## Who it's for

| | greenfield | greenfield-vibes |
|---|---|---|
| User | Engineer / consultant | Someone with no coding knowledge |
| Stops at | First commit (hands off to a feature workflow such as `/rival:plan`) | A live app, then keeps building |
| Default stack | Azure Container Apps, Bicep, Postgres Flexible Server, Entra | Next.js + shadcn/ui app on any host; services chosen with the user (cheapest workable, reusing what they have). Fallback: Vercel + Supabase |
| Who runs commands | User runs installs and deploys | Claude runs everything; user only clicks in dashboards |
| Language | Technical (ADRs, C4, SLOs) | Technical files kept for agents, plain-English layer on top |

## Side-by-side safety

| | greenfield | greenfield-vibes |
|---|---|---|
| Plugin / command prefix | `greenfield`, `/greenfield:...` | `greenfield-vibes`, `/greenfield-vibes:...` |
| Agents | `greenfield:<agent>` | `greenfield-vibes:<agent>` |
| Project state folder | `.greenfield/` | `.vibes/` |

Both can be installed together and run in the same machine without touching each other's files.

## Changes to inherited pieces

| Piece | Change |
|---|---|
| Skill folders | Renamed `greenfield-<x>` → `<x>` so commands are short (`/greenfield-vibes:init`) |
| All 9 agents | Appended a **Beginner mode** section: every report starts with `## In plain English` (decisions, cost, what you need to do, words you'll hear); beginner stack table as default; size for one beginner; enterprise items marked LATER instead of deleted |
| cloud-architect | Turns the user's Infrastructure decision into a costed setup instead of re-picking; validates coverage, residency, commercial-use terms and Next.js support; adds "Accounts and setup checklist", "Going live, click by click" and "Next.js settings for this host" sections that roadmap-coach, scaffold and ship consume |
| platform-sre | No Docker/devcontainers; one CI workflow; Vercel previews and Instant Rollback; OTel, SBOM, cosign → LATER |
| security-privacy-architect | Five non-negotiables for beginner apps: RLS on every table, no secrets in browser/git, `.env*` ignored, auth check in every server action/route, rate-limit paid AI calls. Compliance as a checklist; DSR = "download my data" / "delete my account" buttons |
| data-architect | Supabase Postgres, SQL pasteable into the SQL editor with RLS under each table, 3-8 tables, 5-10 analytics events |
| qa-test-strategist | Click-through checks for each P0 story (feed the roadmap's "How to check it"); small Playwright smoke set |
| design-director | shadcn/ui default; tokens as shadcn CSS variables; max 2 Google fonts; an "avoid AI look" list |
| system-design-architect | One Next.js app, no extra services; "In plain English" line under every ADR; manifest lists pages/features; writes `PLAN-FOR-HUMANS.md` |
| `init` | Rebuilt as a 4-part interview, app first and infrastructure last: (1) the idea, (2) how it works (logins, data, money, extras like email/AI/files), (3) going live (users, downtime tolerance, domain, budget), (4) what they already have (auto-detects logged-in CLIs read-only, then asks about accounts, credits, must-use rules). Then proposes 2-3 options cheapest-first using `skills/init/stack-options.md` (provider-neutral decision rules + building blocks; prices looked up live, never from memory) and records `## Infrastructure decision`. Keeps every original header so agents still parse it |
| `research` | Agents told about beginner mode; results shown as a one-line-per-specialist table plus "what you need to do" |
| `architect` | Adds `PLAN-FOR-HUMANS.md` and dispatches the new `roadmap-coach`; open questions asked one at a time with a recommendation |
| `review` | Claude resolves findings itself (re-dispatching architect + roadmap-coach); only non-technical questions reach the user |
| `scaffold` | Rewritten: official `create-next-app --yes` + `shadcn init --defaults` (recipe, not copied files), theme + fonts + real home page, CI, `git init`, first save point, dev server running, M1 marked done. Claude runs installs (original deliberately didn't) |
| `status` | Journey map with progress bar, last save point, backup and live-link state |
| Templates | New default `nextjs-starter` (recipe, any host; host settings applied in scaffold Step 5b). Azure stub kept, marked advanced |
| README | New beginner README; original moved to `docs/greenfield-original-README.md` |

## New pieces

| Piece | Type | What it does |
|---|---|---|
| `start` | skill | Front door: detects the stage from `.vibes/` files, shows the journey map, runs the next step on "yes" |
| `setup` | skill | Checks Node 20+, npm, Git, GitHub CLI, GitHub login; installs via winget / Homebrew with explanations; interactive logins via `!` |
| `build` | skill | Builds the next roadmap milestone: save point → build → lint/build/browser check → user's click-through check → save point → push |
| `save` | skill | Save point (git commit) with secret checks, plain-English name, private GitHub backup |
| `undo` | skill | Lists save points in plain words; always makes a safety commit + branch first; `revert` for pushed history |
| `stuck` | skill | Collects evidence itself, table of common beginner failures, explain-then-fix, never disables security |
| `explain` | skill + `glossary.md` | Explains a word / file / last change / whole app with an everyday comparison and a diagram |
| `ship` | skill | Pre-launch checklist (incl. spending limits), deploys on the chosen host by following cloud-architecture.md's going-live section (Vercel as worked example), login-service URLs, payments in test mode, live check, `.vibes/SHIPPED` |
| `roadmap-coach` | agent | Cuts the plan into 6-14 visible milestones with "You'll see", "How to check it" and "Needs from you" |
| `hooks/beginner-context.sh` | SessionStart hook | Injects 10 beginner-mode rules + where the project left off |
| `hooks/guard.sh` | PreToolUse hook (Bash, PowerShell) | Asks before folder deletes, hard resets, force-pushes, table drops / unfiltered deletes; denies `git add/commit` while a `.env*` file isn't git-ignored |

## New state files in `.vibes/`

| File | Written by | Read by |
|---|---|---|
| `plan/PLAN-FOR-HUMANS.md` | system-design-architect (architect) | explain, user |
| `plan/roadmap.md` | roadmap-coach | build, start, status, ship, hook |
| `progress.md` | every stage | start, status, hook |
| `setup.md` | setup | scaffold |
| `SHIPPED` | ship | start, status, hook |
| `beginner-mode-off` | the user (optional) | hook |

## Known limits (v0.1.0)

- Not yet run end-to-end on a real project. The first real run should be watched by someone technical.
- Hooks need `bash` (present wherever Claude Code runs on Windows, via Git for Windows) and match commands by text, so they can be fooled by unusual phrasing. They are a seat belt, not a lock.
- Beginner mode applies to every session while the plugin is enabled; turn it off per the README if you install it yourself.
- No native mobile (App Store) path.
