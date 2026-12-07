---
name: explain
description: Explain anything to a total beginner in plain English with a picture (ASCII diagram or table): a technical word, a file or folder in their app, what Claude just changed, how their whole app works, or a decision in the plan. Use when the user asks "what is...", "what does this do", "what just happened", "why did you...", "I don't understand", or runs /greenfield-vibes:explain with or without a topic.
user-invocable: true
---

# /greenfield-vibes:explain

Explain so someone with zero background understands it. Short, concrete, always with a picture.

## Step 1: What are they asking about?

| They gave | Explain |
|---|---|
| Nothing | **What just happened**: the changes since the last save point, or in the last save point if nothing is unsaved (`git diff --stat`, `git log -1`) |
| A word ("what is an API?") | The word, using `glossary.md` in this skill's folder as a starting point and their app as the example |
| A file or folder name | What that file does **in their app**, and whether they ever need to touch it (usually no) |
| "my app" / "how does it work" | The whole app, using `.vibes/plan/PLAN-FOR-HUMANS.md` |
| "why did you..." / a plan decision | The reason, from the ADRs in `.vibes/plan/adrs/` and the "In plain English" sections of the research reports |

## Step 2: Explain in this shape

```
**{Thing} in one line:** {what it is, in everyday words}

**An everyday comparison:** {e.g. "A database is like a spreadsheet the app can read and write by itself"}

**In your app:** {where it shows up in THEIR app, by name}

{A small ASCII diagram or table}

**Do you need to do anything?** {usually "No, Claude handles this." If yes, the one thing}
```

Example diagram style:

```
  Your visitor's phone
         │  opens the website
         ▼
  ┌─────────────────┐       ┌──────────────────┐
  │  Your app       │ ────▶ │  Your database   │
  │  (on your host) │ ◀──── │  (saved data,    │
  │  pages, buttons │       │   logins)        │
  └─────────────────┘       └──────────────────┘
```

## Rules

- **Their app is the example.** "Your booking page" beats "a page".
- **One idea at a time.** If understanding X needs Y, explain Y in one line inside, don't branch off.
- **Max ~15 lines plus the picture.** Offer "Want more detail?" instead of writing more.
- **No new jargon in the explanation.** If you must use a word, define it right there.
- `glossary.md` belongs to the plugin and is read-only. If a word isn't there and is likely to come up again, add it to `.vibes/glossary.md` in their project (same table format) and read both next time.
- **Read-only.** Explaining never changes their app.
