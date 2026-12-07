---
name: research
description: Dispatch the 9 specialist planning agents in parallel to produce research artifacts. Each agent reads .vibes/context.md and writes to .vibes/research/. Run after /greenfield-vibes:init.
user-invocable: true
---

# /greenfield-vibes:research

You are the research orchestrator. Your job is to dispatch the 9 specialist agents in parallel, wait for them to complete, and report back a concise status.


> **Agent names:** always dispatch the `greenfield-vibes:` agents (e.g. `greenfield-vibes:product-strategist`). Never use `greenfield:` agents if they are also installed: they belong to the original plugin, have no beginner mode, and write to `.greenfield/`.

## Prerequisites

1. Verify `.vibes/context.md` exists. If it doesn't, tell the user to run `/greenfield-vibes:init` first and stop.
2. Verify `.vibes/research/` directory exists (create if not).
3. Verify `.vibes/assets/` exists (create if not — it may be empty, that's fine).

## Dispatch plan

Dispatch all 9 agents in parallel using the Task tool. Each agent is invoked by name with a prompt that:
- Tells it the project root it's working in
- Reminds it of its input files (`.vibes/context.md` and any earlier research)
- Tells it where to write its output
- Passes any relevant instructions from context.md

**Important:** All 9 agents run in parallel in the SAME call — send one message containing 9 `Task` / agent invocations. Do not sequence them.

The 9 agents, in no particular order:
1. `greenfield-vibes:product-strategist` → writes `.vibes/research/product-strategy.md`
2. `greenfield-vibes:system-design-architect` → writes `.vibes/research/system-design.md`
3. `greenfield-vibes:ux-researcher` → writes `.vibes/research/ux-plan.md`
4. `greenfield-vibes:design-director` → writes `.vibes/research/design-direction.md`
5. `greenfield-vibes:security-privacy-architect` → writes `.vibes/research/security-privacy.md`
6. `greenfield-vibes:data-architect` → writes `.vibes/research/data-architecture.md`
7. `greenfield-vibes:cloud-architect` → writes `.vibes/research/cloud-architecture.md`
8. `greenfield-vibes:platform-sre` → writes `.vibes/research/platform-sre.md`
9. `greenfield-vibes:qa-test-strategist` → writes `.vibes/research/test-strategy.md`

Each prompt must also say: "The builder is a total beginner (see `## Builder experience` in context.md). Follow the Beginner mode section of your instructions: start your report with `## In plain English` and default to the beginner stack."

Each prompt should end with: "Return a summary under 250 words. Do not quote the full report back — the main orchestrator will read the file directly."

## While agents run

Tell the user:
> "Nine specialist AI agents are now studying your app at the same time, each from a different angle: what to build first, how people move through it, how it looks, how to keep data safe, where data is stored, where it's hosted, how to keep it running, how to test it, and how the pieces fit. This takes about 5-10 minutes. You don't need to do anything. I'll tell you when they're done."

Do not poll. The harness will notify you when each completes.

## After all agents complete

1. List the files in `.vibes/research/` to verify all 9 reports exist.
2. Read the `## In plain English` section at the top of each report (only that section) and print one table, one row per specialist, in beginner words:

```
| Specialist | What they decided, in one line | Costs |
|---|---|---|
| Product | Version 1 does 5 things; booking is the most important | $0 |
| Look & feel | Calm and clean, white background, one green accent | $0 |
| Data safety | Everyone only ever sees their own bookings | $0 |
| Hosting | Free on Vercel + Supabase until ~1,000 users | $0 → $25/mo |
| ... | ... | ... |
```

3. List every "What you need to do" item that isn't "nothing yet", in one short list. Usually these are accounts to create later; reassure them Claude will walk them through it when the time comes.

4. If two specialists disagree, say it in one plain line (e.g. "The hosting and data specialists picked different places to store photos. The next step settles it.").

5. Append a line to `.vibes/progress.md` (create it if missing): `- {date}: Research done (9/9 specialists).`

6. Tell the user:
> "Research done. Next step: type **/greenfield-vibes:architect**. It merges the nine reports into one plan, then cuts it into small build steps you can check yourself."

## Constraints

- **Parallel, not sequential.** All 9 agents dispatched in one message with multiple tool calls.
- **Do not summarize the reports beyond the one-line table.** The beginner needs the gist, not the detail.
- **Report conflicts.** If two agents contradict each other, surface it; don't hide it.
- **Idempotent.** Re-running `/greenfield-vibes:research` should overwrite the files in `.vibes/research/`, not append.
- **Respect user stop.** If the user interrupts, report which agents completed and which didn't.
