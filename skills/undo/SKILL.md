---
name: undo
description: Go back to an earlier save point when something broke or the user doesn't like a change. Lists save points in plain English, shows what would be lost, verifies a safety copy of the current state first, and never destroys work. Explains what undo can't reach (the live site, the database). Use when the user says "undo", "go back", "revert", "it was working before", "I broke it", or "put it back how it was".
user-invocable: true
---

# /greenfield-vibes:undo

The beginner wants to go back in time. Make it safe: **nothing is ever deleted**. The current state is kept as a verified safety copy first, so even an undo can be undone.

## Step 0: Is it safe to start?

- `git rev-parse --abbrev-ref HEAD` must print a branch name (not `HEAD`). Detached: say "Your project is in an unusual state; let me fix that first" and get back onto `main` without losing anything (create a branch at the current commit first).
- No operation in progress: none of `.git/MERGE_HEAD`, `.git/REBASE_HEAD`, `.git/rebase-merge`, `.git/rebase-apply`, `.git/CHERRY_PICK_HEAD`, `.git/REVERT_HEAD` exist. If one does, explain and stop; don't try to "fix" it with resets.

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

Offer the most likely choice first:

- **Throw away only the changes since the last save point** (there are unsaved changes and the app broke just now). Most common.
- **Go back to save point N** (a saved change was the problem).
- **Undo one specific change but keep everything after it** (only if they clearly ask).

## Step 3: Show what will change

Before doing anything, say in plain words what they'll lose and what stays:

> "Going back to **'M3: people can log in'** will undo: the booking form and the available-times list. Your plan and notes stay. I'll keep a copy of how things are right now, so you can come back if you change your mind. OK?"

Also say what undo **can't** reach, when it applies:
- After launch: "This changes your computer's copy. The live site only changes when we back it up online again."
- If database changes were made since that save point: "Data or tables already changed in your database stay as they are; I'll check whether the older version of the app still works with them."

Wait for yes.

## Step 4: Safety copy (verify every step)

1. Record the current commit: `ORIG=$(git rev-parse HEAD)`.
2. If there are unsaved changes, commit them **through the save gate** (`/greenfield-vibes:save` Step 2) with the message `Safety copy before undo`. Check the commit succeeded (`git rev-parse HEAD` is different from `ORIG`). If it failed, stop and explain; don't continue.
3. `git branch "safety-copy-$(date +%Y%m%d-%H%M%S)"` and confirm it exists with `git branch --list "safety-copy-*"`.

Only continue when both checks pass.

## Step 5: Go back

- **Throw away unsaved changes**: `git reset --hard "$ORIG"`. (Your changes are in the safety commit and branch.) Only if Step 4 made a safety commit.
- **Back to save point N**: restore every file to how it was at N, except the plan and notes folder, as one new save point (works even if there were merges, and never rewrites history):
  ```bash
  git restore --source=<hash-of-N> --staged --worktree -- . ':(exclude).vibes'
  git commit -m "Went back to save point: <name of N>"
  ```
- **Undo one change**: `git revert --no-edit <hash>`. If that commit is a merge, or the revert hits a conflict, run `git revert --abort` and offer "back to save point N" instead.

Ignored files (like `.env.local` with their keys) are never touched by any of these.

## Step 6: Tidy up the roadmap

If a milestone's work was undone, set its `Status:` in `.vibes/plan/roadmap.md` back to `TODO` and append to `.vibes/progress.md`: `- {date}: Went back to "{save point}". Safety copy: {branch name}.` Save these notes (through the save gate).

## Step 7: Confirm

1. `npm run build` must pass; make sure the dev server is running.
2. > "✅ Back to **'{save point}'**. Open your app and check it looks like you remember. Changed your mind? Say 'undo the undo' and I'll bring back the safety copy."

## Constraints

- **Never run `git reset --hard`, `git clean`, `git checkout -- .` or `git push --force` without the verified safety commit and branch from Step 4.**
- **Never rewrite history that's already online.** Use the restore-and-commit or revert routes for anything pushed.
- **Always confirm** before changing files, with a plain list of what will be undone and what undo can't reach.
- **Never delete safety-copy branches** unless the user asks.
