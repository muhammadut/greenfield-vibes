---
name: setup
description: Check that the beginner's computer has the free tools needed to build and ship an app (Node.js, Git, GitHub CLI) and walk them through installing anything missing, one click at a time, on Windows or Mac. Also connects GitHub for online backups. Use before scaffolding, when a command says "not found", or when the user asks "is my computer ready".
user-invocable: true
---

# /greenfield-vibes:setup

Your friend's computer needs three free tools. Check each one, explain what it is in one line, and help install what's missing. Save results to `.vibes/setup.md` if `.vibes/` exists.

## Step 1: Check (run these yourself)

| Tool | Check | Need | Plain meaning |
|---|---|---|---|
| Node.js | `node --version` | **20.9 or newer** (the current LTS is best) | The engine that runs your app on your computer |
| npm | `npm --version` | comes with Node | Downloads the building blocks your app uses |
| Git | `git --version` | any recent | Makes save points of your work. On Windows it also provides `bash`, which this plugin's safety checks need |
| GitHub CLI | `gh --version` | any recent | Backs your work up to GitHub and helps put it online |
| GitHub login | `gh auth status` | logged in | Lets the backup actually happen |

Work out the operating system first (`uname -s`, or `$env:OS` on PowerShell): Windows, macOS or Linux.

Also, if `.vibes/context.md` has an `## Infrastructure decision` whose going-live path needs a host CLI (e.g. `az`, `firebase`, `wrangler`, `netlify`, `vercel`, `aws`), check that one too. Don't install host CLIs the plan doesn't need.

Show a table: ✅ ready / ❌ missing / ⚠️ too old.

## Step 2: Install what's missing, one at a time

Prefer the system package manager because it's one command the user can approve. Explain before running: "I'm going to install Node.js. Your computer may ask for permission; that's normal, click Yes."

**Windows**: first check `winget --version`. If winget is missing or broken (older or company-managed PCs), use the download pages below instead. Install **Git first**: it includes Git Bash, which this plugin's safety guard needs; after installing it, Claude Code must be restarted.
- Node.js: `winget install OpenJS.NodeJS.LTS`
- Git: `winget install Git.Git`
- GitHub CLI: `winget install GitHub.cli`

**macOS**: check for Homebrew (`brew --version`).
- If Homebrew is missing, don't install it silently: it asks for the computer password in the terminal, which you can't type for them. Give them the one line from https://brew.sh to paste using `! <command>` in this prompt, and explain the password prompt (typing shows nothing; that's normal).
- After Homebrew installs, it prints "Next steps" with one or two lines to run (they add `brew` to the terminal's PATH). Have them run those lines with `!`, or the next command will say "brew: command not found".
- Then: `brew install node git gh`

**Linux**: use the distro's package manager, or nodejs.org instructions for current Node LTS.

If a package-manager install fails, fall back to the download page and give click-by-click steps: https://nodejs.org (the "LTS" button), https://git-scm.com/downloads, https://cli.github.com.

**After installing:** re-check versions in the same shell Claude uses (Node must report 20.9+). A newly installed tool often isn't visible until the terminal restarts. If a check still fails right after a successful install, say: "Your computer needs to notice the new tool. Close Claude Code, open it again in this same folder, and type **/greenfield-vibes:setup** again." That's expected, not a failure.

## Step 3: Connect GitHub (for online backups)

If `gh auth status` says not logged in:
1. "GitHub is a free website that keeps a backup copy of your app's code online. If you don't have an account, make one at https://github.com/signup. Tell me when you're done."
2. Login is interactive, so have them run it: "Type this exactly, including the `!` at the start, then press Enter: `! gh auth login --web --git-protocol https`. It shows a code, opens your browser, and you paste the code there."
3. Re-check `gh auth status`.

## Step 4: Finish

Write `.vibes/setup.md` (if `.vibes/` exists): date, OS, and each tool's version.

> "Your computer is ready. ✅ {list}. {Next step from /greenfield-vibes:start, usually: "Type **/greenfield-vibes:scaffold** to create your app."}"

## Constraints

- **Explain before installing.** Never install anything without a one-line "what and why" first.
- **One tool at a time.** Confirm each works before moving to the next.
- **Never ask for or handle passwords.** Anything needing a password or browser login, the user runs with `!`.
- **No global config changes** beyond installing these tools.
