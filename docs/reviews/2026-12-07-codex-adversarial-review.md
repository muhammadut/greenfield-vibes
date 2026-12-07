# Codex adversarial review: greenfield-vibes v0.1 (2026-12-07)

Three independent Codex reviewers (default model on the ChatGPT plan; `gpt-5.5` was not available) read every skill, agent, hook and template. Each had a different lens. Raw reports were kept locally under `.codex-reviews/` (git-ignored); this file is the synthesis and the disposition of every finding.

| Lens | Asked to find |
|---|---|
| Contracts | Producer/consumer mismatches between files, markers, headings and stage detection |
| Journey | Dead ends and bad outcomes for 4 personas (Windows yoga studio / Azure-mandated expense app / static portfolio / $20 AI PDF app) |
| Safety | Data loss, leaked secrets, guard bypasses, runaway bills |

## Convergent findings (2+ lenses), all fixed

| # | Finding | Fix |
|---|---|---|
| C1 | Stages can be skipped: start advanced on one review file; scaffold ignored QA review and open questions; ship needed no review or finished pre-launch milestones | `Init status:` line in context.md; `.vibes/review/REVIEW_COMPLETE` written only when both reviews, all blockers and open questions are resolved; architect re-runs delete it; start/status/scaffold/ship gate on it; ship requires pre-launch milestones DONE |
| C2 | Interrupted work isn't resumable: half-done interview looked finished; build asked to discard work before finding the in-progress milestone; scaffold had no resume | `Init status: IN PROGRESS (next: Qn)`; build resumes `IN PROGRESS` first and treats unsaved changes as that milestone's work; scaffold resumes from the staging folder |
| C3 | Secret check only in `save`; build/undo/scaffold commit directly; guard checked 5 root filenames | One **save gate** in `save` (staged file names + staged content scan) that every commit in every skill must run; guard now also inspects what is actually staged |
| C4 | Alerts treated as spending caps | "Alerts are not caps": free-only budgets pick services with no overage billing or a provider hard cap; per-use features get an in-app global monthly quota + per-user limit + input size limits |
| C5 | Pushing a save point after launch silently deploys half-done work | After launch, routine saves don't push until the milestone's check passes; repo visibility is verified before any push |
| C6 | Enterprise rules survived in agents as gates (Day-1 DSR endpoints, testcontainers, enterprise monitoring) | Common rule: only controls needed for confirmed features and chosen services are required now; explicit overrides in security and QA |

## Single-lens findings

| Lens | Finding | Disposition |
|---|---|---|
| Contracts | Research launched 9 agents at once but 8 read `product-strategy.md` | **Fixed**: product-strategist first, then the other 8 in parallel; retry only missing reports |
| Contracts | Review findings had no durable format; architect had no revision-mode contract | **Fixed**: findings table `ID / severity / state / fix`; REVISION mode defined in system-design-architect |
| Contracts | A revised plan could change a service but scaffold/ship still read the old decision | **Fixed**: revisions must update `## Infrastructure decision` and the three cloud sections |
| Contracts | Roadmap regeneration could reset DONE milestones | **Fixed**: roadmap-coach preserves IDs and statuses |
| Contracts | Clean save skipped the GitHub backup offer; progress note written after the commit | **Fixed** |
| Journey | Production email: Supabase's built-in sender only reaches project team addresses; test senders only reach the owner | **Fixed**: email-link login or transactional email ⇒ verified sending domain is a costed need; ship tests with a non-team address |
| Journey | Stripe could stay in test mode on a "live" app | **Fixed**: live payments are their own roadmap milestone with owner approval; ship labels the launch "test" until required flows pass |
| Journey | Québec mapping used user location only; French-language rules missed; PIPEDA breach rule said ">72h" | **Fixed**: ask where the business operates; Québec business ⇒ French-language check + Law 25 (incl. transfer assessment); PIPEDA "as soon as feasible" for real risk of significant harm |
| Journey | Azure-mandated app: workforce sign-in, private blob storage, approved subscription/repo not checked | **Fixed** in init follow-ups and stack-options Azure package |
| Journey | Static site had no static publish path | **Fixed**: `Site type: static` ⇒ Next.js static export (`output: 'export'`, publish `out/`), light research tier, short roadmap |
| Journey | AI budget priced by headcount, not usage | **Fixed**: price per use (volume × size), in-app quota below budget |
| Journey | Scaffold move used bash-only `shopt`/`mv` | **Fixed**: `skills/scaffold/move-up.mjs` (Node, any shell, resumable, never overwrites) — verified on Windows |
| Journey | Node 20.0 accepted; Next.js needs ≥ 20.9; winget/Homebrew PATH gaps | **Fixed** in setup |
| Journey | Hooks need bash; Windows without Git Bash | **Mitigated**: Git for Windows is step 1 of the README on Windows and checked by setup. Native Windows hook: **deferred** |
| Journey | 13+ agent runs even for a portfolio | **Fixed**: research tiers (light: 4 agents for static/no-personal-data apps) and a usage note |
| Journey | Ranking said "cheapest-first" but sorted by friction; always forced 2-3 options | **Fixed**: rank by cost at expected scale, friction breaks near-ties; 1 option allowed; "none fit" path |
| Safety | Guard matched the whole JSON (false positive on a description; misses on other phrasings) | **Fixed**: extracts `tool_input.command` only; added `git restore`, `switch/checkout -f`, remote branch delete, PowerShell/cmd delete forms. Still a seat belt, not a lock (documented) |
| Safety | Session hook echoed free text from project files into context (prompt-injection) | **Fixed**: emits only counts and fixed labels |
| Safety | Undo: unverified safety commit before reset; revert ranges fail on merges; `.vibes` notes rolled back with code | **Fixed**: verify the safety commit/branch, refuse mid-merge/detached HEAD, restore the tree with `git restore --source` (handles merges) excluding `.vibes/`; explain that live site and database aren't undone |
| Safety | Privileged database clients bypass RLS/Rules; file storage needs its own rules; one-account checks can't prove isolation | **Fixed**: security override + two-account check required before launch |
| Safety | Migrations applied to the live database without backup/approval | **Fixed**: after launch, database changes need a verified backup, a plain explanation and approval; destructive changes need an explicit yes |
| Safety | Account detection could print IDs into the transcript | **Fixed**: `skills/init/detect-accounts.sh` prints provider names + yes/no only, with prompts/pagers disabled |
| Safety | Dev server reachable on the local network | **Fixed**: dev script binds 127.0.0.1 |
| Safety | Test vs live credentials can mix in ship | **Fixed**: each variable labelled public/server-only and per environment |
| Safety | Always-on beginner context in unrelated sessions | **Kept by design** (the plugin is for the beginner's machine); separate off-switches for context and guard |
| Safety | Use a maintained secret scanner; native Windows hook executable; dev/prod database split for every app | **Deferred** (listed in known limits) |
