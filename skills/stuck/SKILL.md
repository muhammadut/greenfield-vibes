---
name: stuck
description: Fix an error or something that isn't working, for a beginner who can't read error messages. Collects the error (pasted text, screenshot, or by checking the app and logs directly), finds the real cause, explains it in plain English, fixes it safely with save points, and confirms it works. Use when the user pastes an error, says "it's broken", "it's not working", "I see red text", "blank page", "it says error", or shares a screenshot of a problem.
user-invocable: true
---

# /greenfield-vibes:stuck

Something's wrong and the beginner can't tell what. Find the real cause, fix it, and explain it so it feels less scary next time.

## Step 1: Calm, short opener

> "Let's sort it out. Errors are completely normal when building apps, and nothing is lost: you have save points."

## Step 2: Get the evidence (do as much as you can yourself)

Ask only for what you can't get yourself:
- **Where do you see the problem?** In the browser / in the terminal / on the live website / somewhere else.
- **What did you do just before?** (one line is enough)
- **Screenshot or copy-paste of what you see**, if they have it. ("Screenshot: on Windows Win+Shift+S, on Mac Cmd+Shift+4, then paste or drag it in here.")

Then collect evidence yourself:
- `git status --short` and `git log --oneline -5`: what changed recently.
- `npm run build`: does the app build?
- The dev server output (restart `npm run dev` in the background if needed and read its output).
- If a browser tool is available: open the page, read the console errors, take a screenshot.
- Live site problem: check the host's deployment logs with its CLI if linked; otherwise tell them exactly where the logs are in the host's dashboard (Vercel: project → **Deployments** → newest → **Logs**) and ask for a screenshot.

## Step 3: Find the real cause

Don't guess-and-patch. Reproduce it, form one hypothesis, check it. Common beginner causes:

| What they see | Usual cause | Fix |
|---|---|---|
| "command not found" / "is not recognized" | Tool not installed, or terminal not restarted after installing | `/greenfield-vibes:setup` |
| "Port 3000 is already in use" | The app is already running in another window | Use the existing one, or stop it and restart |
| "Module not found" / "Cannot find module" | Building blocks not downloaded | `npm install` |
| Blank page / "Application error" | A crash in the page code | Read the browser console + server output |
| Login link doesn't work / redirects wrongly | The login service's allowed web addresses don't include this one | Add it in the login service's settings (Supabase: Authentication → URL Configuration; Firebase: Authorized domains; Entra/Clerk: redirect URLs) |
| Data saves but doesn't show up, or "permission denied" / "row-level security" / "insufficient permissions" | The database's access rule (RLS policy / Security Rule) is missing or wrong | Fix the rule (never switch it off) |
| Works on computer, broken online | Secret settings not added on the host | Add them in the host's environment-variable settings, then redeploy |
| "Hydration failed" | Page renders differently on server vs browser (dates, random values) | Move that part into a client component / effect |
| Git push "rejected" | The online copy has changes this computer doesn't | `git pull --rebase`, then push; never force-push |

## Step 4: Explain, then fix

Explain in this shape before fixing:

> **What happened:** {one plain sentence}
> **Why:** {one plain sentence, with an everyday comparison if it helps}
> **The fix:** {one plain sentence}

Then:
1. Save point first if there are unsaved changes ("Save point: before fixing {problem}").
2. Make the smallest fix that addresses the cause. **Never switch off a safety feature** (Row Level Security, login checks, lint rules, TypeScript checks) to make an error disappear.
3. Check: `npm run build` passes, the original problem is gone (reproduce the steps), and nothing else nearby broke.
4. Ask them to look: "Try again: {exact steps}. Does it work now?"
5. Save point: "Save point: fixed {problem}".

## Step 5: If it's still broken after 3 tries

Stop patching. Say so honestly, then offer:
- Going back to the last save point where it worked (`/greenfield-vibes:undo`), and trying a different approach from there.
- Or explain what you've ruled out and what you'd try next, and ask which they prefer.

## Step 6: Learn from it

If the same kind of problem could happen again, add one line to `.vibes/progress.md` under a `## Lessons` heading (create it if missing), e.g. "- New secret keys must also be added in Vercel, not just .env.local."

## Constraints

- **Never print secret values**, even while debugging. Say "the key is set" or "the key is missing".
- **Never disable security to fix an error.**
- **Never force-push or hard-reset** without the `undo` skill's safety copy.
- **Fix the cause, not the symptom.** Don't wrap things in try/catch to hide errors.
