---
name: save
description: Make a save point, a snapshot of the whole app you can go back to later (a git commit, explained in plain English), after the save gate checks that no secrets are being saved, and back it up to a verified private GitHub repo. Every other skill uses this skill's save gate before committing. Use when the user says "save", "save my work", "checkpoint", "back up", or before anything risky.
user-invocable: true
---

# /greenfield-vibes:save

A save point is like a save in a video game: a snapshot of every file in the app, which you can always come back to. (Technically: a git commit.)

## Step 1: Anything to save?

Run `git status --short`.
- No `.git` folder: "This app doesn't have save points switched on yet." Run `git init -b main` and continue.
- Nothing changed: "Nothing has changed since your last save point, so you're all saved. ✅" Then **skip to Step 5** (the backup may still be needed).

## Step 2: The save gate (every skill runs this before every commit)

1. `.gitignore` contains `.env*` and `!.env.example`. Add them if missing.
2. Stage: `git add -A`.
3. **Check staged file names:** `git diff --cached --name-only`. If any staged file is `.env`, `.env.*` (except `.env.example`), `*.pem`, `*.key`, `*.p12`, `id_rsa*`, `credentials*.json`, `service-account*.json` or `*.keystore`: unstage it (`git rm --cached -- <file>`; this keeps the file on disk), make sure `.gitignore` covers it, and say in one line why.
4. **Check staged content** for things that look like live secrets: `git diff --cached -U0 | grep -nE "sk_live_|sk_test_|rk_live_|service_role|-----BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|github_pat_|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|xox[abp]-"`. Show only the **file names and line numbers**, never the matching text. If anything matches outside `.env.example`: move the value into `.env.local` (read it from `process.env` in code), re-stage, re-check. If `gitleaks` is installed, also run `gitleaks protect --staged --redact`.
5. **If a secret was already committed earlier** (found in `git log -p` or the user says so): stop. Don't push. Explain plainly that the key must be replaced: walk them to the provider's dashboard to revoke/rotate it, put the new one in `.env.local`, then remove it from history before any upload (ask before rewriting history).

Only after the gate passes, continue.

## Step 3: Name it

Look at what changed (`git diff --cached --stat`, and the diff if needed) and write a short plain-English name, e.g. `Save point: booking form now shows available times`. If they gave a name ("save as before-redesign"), use theirs.

## Step 4: Save

Add the progress note **before** committing, so it's part of the same save point: append `- {date}: Save point: {name}` to `.vibes/progress.md` (if `.vibes/` exists) and `git add .vibes/progress.md`.

```bash
git commit -m "Save point: <name>"
```

If git asks who they are (no name/email configured), ask what name to put on their work and set it for this project only, without `--global`. Never make up an email.

## Step 5: Online backup

**Before any push, check where it goes:**
- `git remote get-url origin` → if it's GitHub, `gh repo view --json visibility,owner -q ".owner.login + \" \" + .visibility"`. It must be **PRIVATE** and owned by the user (or the organisation recorded in context.md's workplace details). If it's public, or not theirs: don't push; explain and ask.
- **After launch** (`.vibes/SHIPPED` exists), pushing `main` updates the live site. If the current roadmap milestone is `IN PROGRESS` (not yet checked), don't push: "I'll back this up online once this step passes its check, because uploading it now would also change your live app."

No remote yet and `gh auth status` is logged in: offer once, "Want an online backup on GitHub too? It's free and private: only you can see it." If yes:

```bash
gh repo create <folder-name> --private --source . --remote origin
gh repo view --json visibility -q .visibility    # must print PRIVATE
git push -u origin main
```

Not logged in to GitHub: mention `/greenfield-vibes:setup` once; don't nag. Code must live somewhere other than GitHub (context.md workplace details)? Follow that instead, with the same private check.

## Step 6: Confirm

> "✅ Saved: **{name}**. {Backed up to your private GitHub. / Saved on this computer only.} If anything breaks later, type **/greenfield-vibes:undo** to come back to here."

## Constraints

- **Every commit, from every skill, goes through the save gate.**
- **Never print secret values.** File names and line numbers only.
- **Never force-push.** If a push is rejected, explain plainly and stop. Don't overwrite the online copy.
- **Repos are private.** Verify before every first push; never make one public unless the user explicitly asks.
