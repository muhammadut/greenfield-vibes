---
name: research
description: Run the specialist planning agents: product-strategist first, then the rest in parallel (Light tier: 5 agents for simple/static apps; Full tier: all 9). Each reads .vibes/context.md and writes .vibes/research/; re-runs redo only missing or stale reports. Writes RESEARCH_COMPLETE. Run after /greenfield-vibes:init is COMPLETE.
user-invocable: true
---

# /greenfield-vibes:research

You are the research orchestrator. Your job is to run the specialist agents in two waves, wait for them to complete, and report back a concise status.


> **Agent names:** always dispatch the `greenfield-vibes:` agents (e.g. `greenfield-vibes:product-strategist`). Never use `greenfield:` agents if they are also installed: they belong to the original plugin, have no beginner mode, and write to `.greenfield/`.

## Prerequisites

1. `.vibes/context.md` exists **and its first line is `Init status: COMPLETE`**. Otherwise: "We haven't finished describing your app yet. Let's do that first." and follow `/greenfield-vibes:init` (it resumes where it stopped). Never research a half-finished description.
2. Create `.vibes/research/` and `.vibes/assets/` if missing.
3. If `.vibes/research/RESEARCH_COMPLETE` exists and context.md hasn't changed since (compare dates), say research is already done and point to `/greenfield-vibes:architect`, unless they ask to redo it.

## Pick the research tier

| Tier | When | Agents |
|---|---|---|
| **Light** | `## Site type` is `static`, or the app keeps no personal data, takes no money and has no logins | product-strategist, then design-director, ux-researcher, cloud-architect, qa-test-strategist |
| **Full** | everything else | product-strategist, then the other 8 |

Tell the user which tier and why in one line. Each specialist run uses Claude usage; say so once ("this uses a fair bit of your Claude usage, about as much as a long conversation per specialist").

## Dispatch plan

**Wave 1: product-strategist alone.** Every other specialist reads its report, so it must exist first:
- `greenfield-vibes:product-strategist` → `.vibes/research/product-strategy.md`

**Wave 2: the rest of the tier, in parallel** (one message, one agent call each), only after wave 1's file exists:
- `greenfield-vibes:system-design-architect` → `.vibes/research/system-design.md`
- `greenfield-vibes:ux-researcher` → `.vibes/research/ux-plan.md`
- `greenfield-vibes:design-director` → `.vibes/research/design-direction.md`
- `greenfield-vibes:security-privacy-architect` → `.vibes/research/security-privacy.md`
- `greenfield-vibes:data-architect` → `.vibes/research/data-architecture.md`
- `greenfield-vibes:cloud-architect` → `.vibes/research/cloud-architecture.md`
- `greenfield-vibes:platform-sre` → `.vibes/research/platform-sre.md`
- `greenfield-vibes:qa-test-strategist` → `.vibes/research/test-strategy.md`

Each prompt tells the agent: the project root; its inputs (`.vibes/context.md`, `.vibes/research/product-strategy.md`, anything in `.vibes/assets/`); its output path; and: "The builder is a total beginner (see `## Builder experience` in context.md). Follow the Beginner mode section of your instructions: start your report with `## In plain English`, design around `## Infrastructure decision`, and require only the controls and checks needed for the features and services this app actually has. This is the {Light|Full} research tier." End with: "Return a summary under 250 words. Do not quote the full report back."

**Re-runs:** only dispatch agents whose report is missing, empty, or older than `context.md`. Keep the others.

## While agents run

Tell the user:
> "The product specialist is working out what version 1 must do. Then {N} more specialists study your app at the same time, each from a different angle (how it looks, how people move through it, keeping data safe, where it runs, how we'll check it works...). This takes about 5-15 minutes. You don't need to do anything. I'll tell you when they're done."

Do not poll. The harness will notify you when each completes.

## After all agents complete

1. Verify every report for the tier exists and starts with `## In plain English`. Re-dispatch any that are missing (once). Then write `.vibes/research/RESEARCH_COMPLETE` with the date, the tier, and the list of reports.
2. Read the `## In plain English` section at the top of each report (only that section) and print one table, one row per specialist, in beginner words:

```
| Specialist | What they decided, in one line | Costs |
|---|---|---|
| Product | Version 1 does 5 things; booking is the most important | $0 |
| Look & feel | Calm and clean, white background, one green accent | $0 |
| Data safety | Everyone only ever sees their own bookings | $0 |
| Hosting | {host from the plan} covers the first few hundred users | {from the report, e.g. $0 now, about $X/mo at 10x} |
| ... | ... | ... |
```

3. List every "What you need to do" item that isn't "nothing yet", in one short list. Usually these are accounts to create later; reassure them Claude will walk them through it when the time comes.

4. If two specialists disagree, say it in one plain line (e.g. "The hosting and data specialists picked different places to store photos. The next step settles it.").

5. Append a line to `.vibes/progress.md` (create it if missing): `- {date}: Research done ({tier} tier, {N} specialists).`

6. Tell the user:
> "Research done. Next step: type **/greenfield-vibes:architect**. It merges the specialists' reports into one plan, then cuts it into small build steps you can check yourself."

## Constraints

- **Two waves.** Product strategist first; the rest in one parallel message.
- **Do not summarize the reports beyond the one-line table.** The beginner needs the gist, not the detail.
- **Report conflicts.** If two agents contradict each other, surface it; don't hide it.
- **Idempotent.** A re-run redoes only missing, empty or stale reports, overwriting (never appending), then rewrites `RESEARCH_COMPLETE`.
- **Respect user stop.** If the user interrupts, report which agents completed and which didn't.
