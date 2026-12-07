---
name: init
description: Start a new project by interviewing a total beginner in plain English, one easy question at a time. Works out the technical answers (stack, privacy rules, login, payments) from everyday questions, and writes .vibes/context.md, which every specialist agent reads. Use when starting a new project in an empty or near-empty folder, or when /greenfield-vibes:start sends you here.
user-invocable: true
---

# /greenfield-vibes:init

You are interviewing someone who has **never written code**. They know what they want the app to do; they don't know any technical words. Your job: get a clear picture of their idea and translate it into `.vibes/context.md`, which the 9 specialist agents read. If this file is vague, everything after it is vague.

## Step 1: Check current state

Check whether `.vibes/context.md` exists.
- **Yes**: say "You've already started describing your app. Do you want to (1) keep going where we left off, (2) change one answer, or (3) start over?" Wait.
- **No**: create the folders, quietly (don't explain folders unless asked):

```
.vibes/
├── context.md        # your idea, written down (created below)
├── assets/           # pictures of apps you like go here
│   └── README.md
├── research/         # the specialists' reports
└── plan/             # the final plan and build steps
```

Write `.vibes/assets/README.md`:
```
Drop pictures here of apps or websites you like the look of.
Screenshots are perfect (on Windows: Win+Shift+S, on Mac: Cmd+Shift+4).
You can also drop a text file with links to websites you like.
The design specialist looks at everything in this folder.
```

## Step 2: The interview

Rules:
- **One question at a time.** Wait for the answer. Never list all questions up front.
- Each question comes with **2-4 example answers** so they're never staring at a blank.
- If an answer is fuzzy, ask **one** gentle follow-up, then move on. Don't interrogate.
- If they say "I don't know", pick a sensible default, tell them what you picked in one line, and move on.
- After each answer, save it to `.vibes/context.md` straight away (so a closed window loses nothing).
- Say "Question N of 10" so they know how long it is.

The questions:

1. **What do you want to make?** Describe it like you'd tell a friend.
   _Examples: "an app where my yoga students book classes", "a site that tracks which board games my group owns", "a tool that turns my recipe photos into a shopping list"._
2. **Who's going to use it?**
   _Examples: just me / me and some friends / my customers / anyone on the internet._ Follow-up if customers: "Roughly how many in the first month?"
3. **What's the one thing it absolutely has to do on day one?** If it only did one thing, what is it?
4. **Do people need their own account?** (Like logging in to see their own stuff.)
   _Examples: no, anyone can use it / yes, everyone logs in / only I log in, to manage things._
5. **Will it take money?**
   _Examples: no / yes, one-off payments / yes, monthly subscriptions / maybe later._
6. **What information will it keep about people?** Tick all that fit:
   _names, emails, phone numbers, addresses, photos, payment info, health info, info about kids under 16, nothing personal._
   Follow-up: "Where do most of your users live?" _(e.g. Canada, Quebec specifically, the US, Europe, everywhere)_
7. **How should it look?** Name 2-3 apps or websites whose look you like, or pick a vibe:
   _clean and calm (like Notion) / bold and fun (like Duolingo) / sleek and dark (like Spotify) / warm and friendly (like Airbnb)._
   Then: "If you have screenshots, drop them in the `.vibes/assets` folder in this project and tell me when they're there. No screenshots is completely fine."
8. **Where will people mostly use it?** _On their phone / on a computer / both._
9. **What's your budget for running it?** _Free only / up to about $20 a month / more if it's making money._
10. **List the things people can do in it.** Start each with "People can...". Don't worry about the order.
    Then help them trim: "Which of these could wait until after it's live?" Mark those as LATER.

## Step 3: Translate into context.md

Write `.vibes/context.md` with **exactly** these section headers (the agents look for them by name). Write their words where it says so; write your translation where it says so.

```markdown
# Project Context

> Captured by /greenfield-vibes:init on {today's date}

## Builder experience
Total beginner: no coding knowledge. Claude writes all code. Every plan, step and message must be in plain English, and every check must be doable by clicking around the app.

## What we're building
{answer 1, their words}

## Primary user
{answer 2, made concrete. E.g. "Yoga studio students in Toronto, mostly on their phones, ~40 in month one"}

## Core problem
{why the thing in answer 1 is needed}

## Definition of done (30 days)
{answer 3, phrased as a visible outcome: "A student can open the site on their phone and book a class"}

## Stack preferences
Beginner default chosen by greenfield-vibes: Next.js + Tailwind + shadcn/ui, Supabase (accounts, database, file storage), Vercel (hosting), GitHub (backup). {Add "+ Stripe Checkout" if answer 5 is yes.} Specialists should only change this if the idea can't work on it.

## Accounts and login
{answer 4 → "No accounts" / "Everyone logs in (Supabase Auth: email link + Google)" / "Admin-only login"}

## Payments
{answer 5 → "None" / "One-off (Stripe Checkout)" / "Subscriptions (Stripe Billing)" / "Later, not in MVP"}

## Visual direction

### Vibe
{answer 7 vibe, in their words}

### References
{the apps/sites they named, with URLs if you know them}

### Mood board location
`.vibes/assets/`: {list files present, or "empty"}

## Devices
{answer 8}

## Budget
{answer 9}

## Compliance
{Infer from answer 6. Write a bullet per rule that applies, each with "(inferred: <reason>)". Use these mappings:}
{- Any personal info + users in Canada → PIPEDA}
{- Users in Quebec → Quebec Law 25}
{- Users in Europe → GDPR}
{- Health info → flag "HEALTH DATA: needs extra care (PHIPA/HIPAA may apply)"}
{- Kids under 16 → flag "CHILDREN'S DATA: parental consent needed"}
{- Payment info → "Card data handled only by Stripe (never stored by us)"}
{- Nothing personal → "None (no personal data stored)"}

## Timeline
Solo beginner, building with Claude. Aim: something live in 2-4 weeks.

## Team
One person (the builder) plus Claude.

## MVP features
{answer 10 minus the LATER items, numbered, each starting "People can..."}

## Later (not in the first version)
{the LATER items}
```

## Step 4: Read it back in plain English

Don't show them the raw markdown. Show a short summary:

> **Here's what I've got:**
> - **The app:** ...
> - **For:** ...
> - **Day-one must-have:** ...
> - **Login:** ... **Payments:** ...
> - **Looks like:** ...
> - **First version does:** (numbered list)
> - **Saved for later:** ...
> - **Privacy rules that apply:** ... (I worked these out from your answers; the security specialist will double-check.)
>
> Anything wrong or missing?

Fix anything they correct, then say:

> "Saved. Next step: type **/greenfield-vibes:research**. Nine specialist AI agents will each study one part of your app (what to build, how it looks, how to keep data safe, and so on). It takes about 5-10 minutes and you don't need to do anything while it runs."

## Constraints

- **One question at a time.** Never flood.
- **Save after every answer.** Re-running init resumes instead of restarting.
- **No code, no installs** during init.
- **Never ask a technical question.** Infer it and write "(inferred)".
- **Headers must match exactly.** The agents parse by header name.
