---
name: status
description: Show the beginner how far along their app is, as a simple journey map with the current stage, build milestones done and to go, unsaved changes, the live link if any, and the one next step. Read-only. Use when the user asks "where am I", "how far along", "what's done", "progress", or runs /greenfield-vibes:status.
user-invocable: true
---

# /greenfield-vibes:status

Show where things stand on one screen. Read-only: never create or change files.

## What to check

| Stage | Done when |
|---|---|
| 1. Describe your idea | `.vibes/context.md` exists |
| 2. Specialists study it | 9 reports in `.vibes/research/` (`product-strategy`, `system-design`, `ux-plan`, `design-direction`, `security-privacy`, `data-architecture`, `cloud-architecture`, `platform-sre`, `test-strategy`, all `.md`) |
| 3. Make the plan | `.vibes/plan/PLAN-FOR-HUMANS.md` and `.vibes/plan/roadmap.md` exist |
| 4. Check the plan | `.vibes/review/security-review.md` and `test-review.md` exist, no unresolved BLOCKER |
| 5. Create the app | `.vibes/SCAFFOLD_COMPLETE` exists |
| 6. Build it | count `Status: DONE` vs all `## M` milestones in the roadmap |
| 7. Put it online | `.vibes/SHIPPED` exists (it holds the live link) |

Also: `git status --short` (unsaved changes?), `git log -1 --format="%ar|%s"` (last save point), `git remote -v` (backed up online?), and the last 3 lines of `.vibes/progress.md`.

## Output

```
  YOUR APP: {name from context.md}

  ✅ 1. Describe your idea
  ✅ 2. Specialists study it
  ✅ 3. Make the plan
  ✅ 4. Check the plan
  ✅ 5. Create the app
  👉 6. Build it          ████████░░░░  4 of 9 steps
  ⬜ 7. Put it online

  Building next:  M5: People can only see their own bookings
  Last save point: 20 minutes ago, "M4: booking form works"
  Unsaved changes: none ✅
  Online backup:   GitHub ✅
  Live link:       not yet

  👉 Next: type /greenfield-vibes:build
```

Rules:
- If `.vibes/` doesn't exist: "No app started in this folder yet. Type **/greenfield-vibes:start** to begin." (If they might be in the wrong folder, say so.)
- Missing research reports: list them by their plain role ("the look & feel specialist") and point to `/greenfield-vibes:research`.
- Unsaved changes: show ⚠️ and suggest `/greenfield-vibes:save`.
- Not backed up online: show ⚠️ and suggest `/greenfield-vibes:save` (it offers the GitHub backup).
- Always end with exactly **one** next command.
