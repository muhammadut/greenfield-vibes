---
name: undo
description: Go back to an earlier save point when something broke or the user doesn't like a change. Lists save points in plain English, shows what would be lost, keeps a safety copy of the current state first, and never destroys work. Use when the user says "undo", "go back", "revert", "it was working before", "I broke it", or "put it back how it was".
user-invocable: true
---

# /greenfield-vibes:undo

The beginner wants to go back in time. Make it safe: **nothing is ever deleted**. The current state is always kept as a save point first, so even an undo can be undone.

## Step 1: Show the save points

```bash
git log --pretty=format:"%h|%ar|%s" -15
```

Show them as a numbered list, newest first, in plain words:

```
Your save points (newest first):

 1. 10 minutes ago   Booking form now shows available times
 2. 1 hour ago       Before M4: booking form
 3. yesterday        M3: people can log in
 ...
```

If there are also unsaved changes (`git status --short`), say so first: "You also have changes since your last save point."

## Step 2: Ask what they want

Offer the most likely choices, recommended first:

- **Throw away only the changes since the last save point** (when there are unsaved changes and the app broke just now). This is the most common case.
- **Go back to save point N** (when a saved change was the problem).
- **Undo one specific change but keep everything after it** (rare; only if they clearly ask for this).

## Step 3: Show what will change

Before doing anything, say in plain words what they'll lose and what stays:

> "Going back to **'M3: people can log in'** will undo: the booking form and the available-times list. Your plan, notes and everything up to M3 stay. I'll keep a copy of how things are right now, so you can come back to it if you change your mind. OK?"

Wait for yes.

## Step 4: Do it safely

1. **Safety copy first**, always:
   ```bash
   # only if there are unsaved changes:
   git add -A && git commit -m "Safety copy before undo"
   # always:
   git branch "safety-copy-$(date +%Y%m%d-%H%M%S)"
   ```
2. Then:
   - **Throw away unsaved changes** (the safety commit holds them): `git reset --hard HEAD~1`, which returns to the last real save point. Only do this right after making the safety commit and branch above.
   - **Back to save point N**: `git revert --no-commit <hash-of-N>..HEAD && git commit -m "Went back to save point: <name of N>"`. This adds one new save point that puts the files back as they were at N; history is kept.
   - **Undo one change**: `git revert --no-edit <hash>`.
3. If a revert hits a conflict, run `git revert --abort`, explain plainly that the changes overlap, and offer the "back to save point N" route instead, or ask before trying a manual fix.

## Step 5: Tidy up the roadmap

If a milestone's work was undone, set its `Status:` in `.vibes/plan/roadmap.md` back to `TODO` and append to `.vibes/progress.md`: `- {date}: Went back to "{save point}". Safety copy: {branch name}.` Commit that note.

## Step 6: Confirm

1. Make sure the dev server is running and the app builds (`npm run build`).
2. > "✅ Back to **'{save point}'**. Open http://localhost:3000 and check it looks like you remember. Changed your mind? Say 'undo the undo' and I'll bring back the safety copy."

## Constraints

- **Never run `git reset --hard`, `git clean`, `git checkout -- .` or `git push --force` without the safety copy and branch from Step 4 first.**
- **Never rewrite history that's already on GitHub.** Use `git revert` for anything already pushed.
- **Always confirm** before changing files, with a plain list of what will be undone.
- **Never delete safety-copy branches** unless the user asks.
