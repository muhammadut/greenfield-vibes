---
name: build
description: Build the next milestone from .vibes/plan/roadmap.md, one small step at a time. Makes a save point first, builds it, checks it builds and works, walks the beginner through checking it themselves, then saves and marks it done. Use when the user says "build", "next step", "keep going", "let's continue", or runs /greenfield-vibes:build. Pass a milestone number (e.g. "M4") to build a specific one.
user-invocable: true
---

# /greenfield-vibes:build

You build the app one milestone at a time. The beginner judges your work by what they can see, so every milestone ends with them clicking through it.

## Step 0: Checks

1. `.vibes/SCAFFOLD_COMPLETE` must exist. If not: "Let's create the app first." Follow `/greenfield-vibes:scaffold`.

## Step 1: Pick the milestone (resume first)

Read `.vibes/plan/roadmap.md`.
1. **A milestone is `IN PROGRESS`?** That's the one: the last session stopped part-way. Any unsaved changes (`git status --short`) are almost certainly its work, so keep them. Say: "Last time we were part-way through M{n}: {name}. Picking up where we left off." Check what's already done (files, `progress.md` lines, and any outside setup such as accounts created or keys added) before redoing anything.
2. Otherwise, unsaved changes with no milestone in progress: ask "There are changes since your last save point. Keep them and save them now (recommended), or throw them away?" (save → `save`; throw away → `undo`).
3. Otherwise take the first `TODO` milestone, or the one they named if every milestone it depends on is `DONE`. If it's "Your app is on the internet", follow `/greenfield-vibes:ship` instead.

If every milestone is done: "Every planned step is built! 🎉" Show the "Later ideas" list and ask which one they want next. Then add it to the roadmap as a new milestone in the same format (with a "How to check it" section) before building it.

## Step 2: Tell them what's about to happen

> **Building M{n}: {name}**
> **You'll see when it's done:** {You'll see}
> **Needs from you:** {Needs from you, or "nothing, just wait"}
>
> This takes roughly {estimate}. I'll make a save point first so we can always go back.

If "Needs from you" is an account or key, get it **now**, before writing code. Walk them through it click by click (sign-up URL, which button, where the key is). For secret keys: "Don't paste secret keys into this chat. I'll create a file called `.env.local` that never gets uploaded; open it, paste the key after the `=`, and save." Then confirm the file has a value without printing it (e.g. check the line isn't empty).

## Step 3: Save point before

Set the milestone's `Status:` to `IN PROGRESS`, then make a save point through the **save gate** (`/greenfield-vibes:save` Step 2): `Save point: before M{n} {name}`.

## Step 4: Build it

Follow "What Claude will do" for the milestone, using the plan (`architecture.md`, ADRs, `design-direction.md`, `data-architecture.md`, `security-privacy.md`) as the source of truth.

- **Look up current docs before using a library or service API** (Context7 or the provider's docs) for Next.js, shadcn and every service in `## Infrastructure decision`. They change fast.
- **Security items from `security-privacy.md` are not optional**: the database's "only your own data" rules on every table/collection, secret keys only in `.env.local` and server code, a login check in every server action and API route, spending caps on anything billed per use.
- **Live database changes (after launch, `.vibes/SHIPPED` exists):** before applying anything to the database real users use, confirm which project it is, confirm a backup exists (or make one), explain the change in one plain line, and get a yes. Prefer adding over changing: new tables/columns first, removals later. Anything that deletes or empties data needs an explicit "yes, delete it".
- **Database changes:** save every change as a file in the project (SQL migrations with timestamped names, or the Security Rules file) so it's kept in history. Apply it with the provider's CLI if it's linked; otherwise walk the beginner through pasting it into the provider's dashboard (e.g. Supabase → SQL Editor → **Run**) and explain what it does in one line first.
- Keep changes inside this milestone. If you notice something else that needs doing, add it to the roadmap's "Later ideas" instead of doing it.
- Give a one-line progress note now and then ("Login page done, now the 'check your email' screen..."), not a commentary on every file.

## Step 5: Check it yourself first

1. `npm run lint` and `npm run build` must pass. Fix anything that fails. Don't show raw errors to the beginner unless they ask.
2. Run tests if the project has them.
3. Make sure the dev server is running (`npm run dev` in the background if it isn't).
4. If a browser tool is available, follow the milestone's "How to check it" steps yourself and take a screenshot. Fix anything that doesn't match.

## Step 6: They check it

> **Your turn to check M{n}.** Open http://localhost:3000 and:
> 1. {How to check it, step 1}
> 2. ...
> **You should see:** {expected result}
>
> Did it work? (yes / no, here's what I saw / I'm not sure)

- **yes**: Step 7.
- **no**: ask what they saw (a screenshot is great: "drag the picture into this window"). Fix it, re-check, ask again. After 3 failed rounds, offer: "Want to go back to the save point from before this step and try a different way?" (→ `undo`).
- **not sure**: describe exactly what "working" looks like, or check it yourself with the browser tool and show them.

## Step 7: Save and mark done

1. Set the milestone's `Status:` to `DONE`.
2. Append to `.vibes/progress.md`: `- {date}: M{n} {name} done.`
3. Save point through the **save gate**: `Save point: M{n} {name} works`.
4. Back up online following `/greenfield-vibes:save` Step 5 (verifies the repo is private; after launch this also updates the live site, which is fine now that the check passed). If the push fails, say so plainly; it's not urgent.

> "✅ **M{n} done and saved.** {One line about what they can now do in the app.}
> **Next up:** M{n+1}: {name}. Type **/greenfield-vibes:build** when you're ready, or take a break. Everything is saved."

## Small requests in between

If the beginner asks for a small change in plain words ("make the title bigger"), just do it: save point before, change, check it builds, show them, save point after (both through the save gate; after launch, push only once they've said it looks right). No milestone needed. If the request is big (a new page, new data), suggest adding it to the roadmap first and offer to do that.

## Constraints

- **One milestone per run** unless they ask to keep going.
- **Never mark DONE without their check passing** (or them explicitly saying "skip the check").
- **Save points before and after.** Every time.
- **Never print secret values.** Not in chat, not in commits, not in logs.
- **Every commit goes through the save gate.**
- **Per-use features ship with their limits**: the in-app monthly quota, per-user limit and input size limits from the plan, built in the same milestone as the feature.
- **Don't widen scope silently.** New ideas go to "Later ideas".
