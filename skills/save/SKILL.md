---
name: save
description: Make a save point, a snapshot of the whole app you can go back to later (a git commit, explained in plain English), and back it up to GitHub if connected. Checks that no secret keys are about to be saved. Use when the user says "save", "save my work", "checkpoint", "back up", or before anything risky.
user-invocable: true
---

# /greenfield-vibes:save

A save point is like a save in a video game: a snapshot of every file in the app, which you can always come back to. (Technically: a git commit.)

## Step 1: Anything to save?

Run `git status --short`.
- No `.git` folder: "This app doesn't have save points switched on yet." Run `git init -b main` and continue.
- Nothing changed: "Nothing has changed since your last save point, so you're all saved. ✅" Stop.

## Step 2: Safety check before saving

1. `.gitignore` must contain `.env*`. If it doesn't, add it now and tell them: "I made sure your secret keys file never gets saved into the history."
2. Look at the list of changed files for anything that looks secret: `.env`, `.env.local`, `*.pem`, `*.key`, `credentials*.json`, `service-account*.json`. If one is about to be included, **don't save it**: add it to `.gitignore` and explain why in one line.
3. Search the changed files for things that look like live secret keys: `sk_live_`, `sk_test_`, `service_role`, `-----BEGIN`, `ghp_`, `AKIA`. If you find one outside `.env*` files, stop and move it into `.env.local` (read it from `process.env` in code) before saving. Never show the key's value in chat.

## Step 3: Name it

Look at what changed (`git diff --stat`, and the diff if needed) and write a short plain-English name, e.g. `Save point: booking form now shows available times`. If they gave a name ("save as before-redesign"), use theirs.

## Step 4: Save

```bash
git add -A
git commit -m "Save point: <name>"
```

If git asks who they are (no name/email configured), ask what name to put on their work and set it for this project only, without `--global`. Never make up an email.

## Step 5: Online backup

If `git remote` shows a remote: `git push` (use `git push -u origin main` the first time).

If there's no remote and `gh auth status` is logged in, offer once: "Want an online backup on GitHub too? It's free and private: only you can see it." If yes:

```bash
gh repo create <folder-name> --private --source . --push
```

If they're not logged in to GitHub, mention `/greenfield-vibes:setup` once; don't nag.

## Step 6: Confirm

> "✅ Saved: **{name}**. {Backed up to GitHub. / Saved on this computer only.} If anything breaks later, type **/greenfield-vibes:undo** to come back to here."

Append to `.vibes/progress.md` (if it exists): `- {date}: Save point: {name}`.

## Constraints

- **Never save secrets.** The checks in Step 2 are mandatory.
- **Never force-push.** If a push is rejected, explain plainly and stop. Don't overwrite the online copy.
- **Repos are private by default.** Only make one public if the user explicitly asks.
