# greenfield-vibes

**Build a real app by describing it, even if you've never written a line of code.**

greenfield-vibes is an add-on (a "plugin") for Claude Code. It walks you from "I have an idea" to "here's the link to my live app", one small step at a time, and explains everything in plain English along the way.

```
  YOUR APP'S JOURNEY

  1. Describe your idea      ← ~15 easy questions, then we pick
                               the cheapest way to run it
  2. Specialists study it    ← 9 AI experts, ~10 min, you relax
  3. Make the plan           ← one plan + small build steps
  4. Check the plan          ← two experts try to break it
  5. Create the app          ← it appears on your computer
  6. Build it, step by step  ← you check each step works
  7. Put it online           ← you get a link to share
```

---

## The only thing you need to remember

Type this whenever you're not sure what to do:

```
/greenfield-vibes:start
```

It works out where you are and takes you to the next step. Every time.

You can also just **type what you want in normal words** ("make the buttons green", "add a page for my prices"). You don't need a command for that.

---

## Getting set up (once)

1. **Get Claude Code.** Follow the official install page: https://claude.com/claude-code. You need a Claude subscription.
   **On Windows, install Git for Windows first** (https://git-scm.com/downloads/win, click through with the default options). Claude Code and this add-on's safety checks use the "Git Bash" it includes.
2. **Make an empty folder for your app**, e.g. `Documents/my-first-app`.
3. **Add greenfield-vibes.** In a terminal (in VS Code: **Terminal → New Terminal**), paste these two lines, one at a time:
   ```
   claude plugin marketplace add muhammadut/greenfield-vibes
   claude plugin install greenfield-vibes@greenfield-vibes
   ```
   (Already inside a `claude` session in a terminal? `/plugin marketplace add ...` and `/plugin install ...` work there too. The VS Code chat panel doesn't accept those lines; use the terminal or its `/plugins` dialog.)
4. **Open that folder** (in VS Code: **File → Open Folder**) and start Claude in a terminal there: type `claude`.
5. Type **`/greenfield-vibes:start`**.

Missing free tools on your computer (Node.js, Git, GitHub)? Claude checks and helps you install them when they're needed (`/greenfield-vibes:setup`).

---

## Your toolbox

| Type this | When to use it |
|---|---|
| `/greenfield-vibes:start` | Any time you're not sure what to do next |
| `/greenfield-vibes:status` | See how far along your app is |
| `/greenfield-vibes:build` | Build the next piece of your app |
| `/greenfield-vibes:save` | Make a save point, a snapshot you can always go back to |
| `/greenfield-vibes:undo` | Something broke, or you don't like a change: go back to a save point |
| `/greenfield-vibes:stuck` | You see an error, or something isn't working |
| `/greenfield-vibes:explain` | You want to understand a word, a file, or what just happened |
| `/greenfield-vibes:ship` | Put your app on the internet |
| `/greenfield-vibes:setup` | Check your computer has the right free tools |

The planning steps (`init`, `research`, `architect`, `review`, `scaffold`) are run for you by `start`. You can also type them yourself.

---

## What it costs

| Thing | Cost |
|---|---|
| greenfield-vibes | Free |
| Claude Code | Your Claude subscription |
| Hosting, database, logins | You choose during the interview: Claude compares 2-3 options (cheapest first, using accounts or credits you already have) with real current prices. Most first apps run free. |
| Backup (GitHub) | Free |
| Your own web address (like `myapp.com`) | Optional, about $10-20 a year |
| Taking payments (Stripe) | Only if your app takes money; Stripe keeps a small cut of each payment |

The plan tells you exactly when, if ever, something would start costing money.

---

## How it keeps you safe

| Safety net | What it means for you |
|---|---|
| **Save points** | A snapshot is made before and after every change. `/greenfield-vibes:undo` takes you back, and even the undo keeps a copy. |
| **Online backup** | Your save points are copied to a private GitHub project, so a broken laptop doesn't lose your app. |
| **Risky-command guard** | Before Claude runs anything that deletes folders, wipes changes or erases database data, you're asked "yes or no?" first. |
| **Secret-key guard** | Passwords and secret keys for other services are blocked from being saved into your app's history or uploaded. |
| **Data privacy built in** | Every user can only ever see their own data (enforced by the database itself, not just the screens). |
| **Plan check before building** | A security expert and a testing expert try to break the plan before any code is written. |

---

## Common questions

**Do I need to learn to code?**
No. Claude writes all the code. You describe what you want, check that it works by clicking around, and say what to change.

**What kind of apps can I make?**
Websites that do things: booking systems, trackers, directories, small shops, dashboards, tools for a club or business. They work on phones and computers. App-store apps (iPhone/Android) aren't covered yet.

**I closed Claude Code halfway through. Did I lose everything?**
No. Everything is saved in your project folder. Open Claude Code in the same folder and type `/greenfield-vibes:start`.

**Something's red and scary.**
Type `/greenfield-vibes:stuck` and paste or screenshot what you see. Errors are normal when building apps.

**Can I see the plan?**
Yes: `.vibes/plan/PLAN-FOR-HUMANS.md` in your project folder is the whole plan in plain English. Or type `/greenfield-vibes:explain my app`.

---

## For the person who set this up

greenfield-vibes is a fork of the [greenfield plugin](https://github.com/muhammadut/greenfield-plugin) v0.1.0. The original is unchanged. Both can be installed side by side: commands, agents and the project state folder (`.vibes/` vs `.greenfield/`) are all separate.

- What changed and why: [`docs/vibes-changes.md`](docs/vibes-changes.md)
- The original's full manual (9 agents, workflow, design): [`docs/greenfield-original-README.md`](docs/greenfield-original-README.md)

**Beginner mode is on in every session** while this plugin is enabled (that's the point for a beginner). Two separate switches:
- Plain-English session rules: `GREENFIELD_VIBES_BEGINNER=off`, or an empty file `.vibes/beginner-mode-off` in a project.
- Risky-command guard: `GREENFIELD_VIBES_GUARD=off`.

The guard is a seat belt, not a lock: it matches command text, so unusual phrasings can get past it. Save points, private backups and the review gates are the real safety net.

## License

MIT
