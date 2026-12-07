---
name: architect
description: Merge the 9 research reports into one plan (ADRs, diagrams, module list), a plain-English PLAN-FOR-HUMANS.md, and a step-by-step build roadmap the beginner can check themselves. Invokes system-design-architect in reconciliation mode, then roadmap-coach. Run after /greenfield-vibes:research.
user-invocable: true
---

# /greenfield-vibes:architect

You are the architecture reconciliation orchestrator. Your job is to invoke the `greenfield-vibes:system-design-architect` agent in reconciliation mode to merge the specialist research reports (5 or 9, by tier) into a unified, committable plan.


> **Agent names:** always dispatch the `greenfield-vibes:` agents (e.g. `greenfield-vibes:product-strategist`). Never use `greenfield:` agents if they are also installed: they belong to the original plugin, have no beginner mode, and write to `.greenfield/`.

## Prerequisites

1. Verify `.vibes/research/RESEARCH_COMPLETE` exists and every report it lists is present. If not: "The specialists haven't finished yet." and follow `/greenfield-vibes:research` (it redoes only what's missing). Stop.

2. Verify `.vibes/plan/` exists (create if not).
3. **Re-run safety:** if `.vibes/review/REVIEW_COMPLETE` exists, delete it (a new plan needs a new check) and tell the user one line about that. If `.vibes/plan/roadmap.md` exists, tell roadmap-coach to preserve it (see Step 2).

## Step 1: Reconcile

Dispatch the `greenfield-vibes:system-design-architect` agent with this prompt:

> You are invoked in RECONCILIATION mode. Read every file in `.vibes/research/`. Merge them into a unified architectural plan.
>
> Produce these outputs in `.vibes/plan/`:
> - `architecture.md` — the unified plan. Covers: system purpose, stakeholders, architectural drivers, tech stack (locked), C4 L1 and L2 summary, data model summary, security/compliance summary, operational plan, risk register.
> - `adrs/ADR-0001-*.md`, `ADR-0002-*.md`, ... — one file per decision, numbered, committable, Nygard format (Status / Context / Decision / Consequences).
> - `c4/context.dsl` and `c4/containers.dsl` — Structurizr DSL for C4 L1 and L2 diagrams.
> - `module-manifest.yaml` — the machine-readable list of modules/services to be scaffolded (used by /greenfield-vibes:scaffold).
> - `open-questions.md` — unresolved items requiring human decision before scaffolding. Write each one as a plain-English choice with your recommendation first, e.g. "Should people be able to book without an account? Recommended: no, because ...". Only include questions a non-technical person can actually answer; decide technical ones yourself and record them as ADRs.
> - `PLAN-FOR-HUMANS.md` — the whole plan for someone who has never coded (format below). Write it last.
>
> PLAN-FOR-HUMANS.md format (no jargon; define any unavoidable term in brackets):
> ```
> # Your app, explained
> ## What you're building (2-3 sentences)
> ## How it works (an ASCII diagram: person → website (chosen host) → each chosen service, with one-line labels)
> ## What's in version 1 (numbered list of "People can...")
> ## What's saved for later
> ## The tools it's built with (table: tool | what it does for you | cost)
> ## What it costs to run (at 0 / 100 / 1,000 users)
> ## How we keep people's data safe (3-6 bullets)
> ## Where it runs and why (the chosen option from context.md's Infrastructure decision, one line on why it beat the others)
> ## Accounts: what you have ✅ and what you'll create 🆕 (in order, with when you'll need each one)
> ## Words you'll hear (glossary table, 8-15 terms)
> ```
>
> If reconciliation changes any service from `## Infrastructure decision` in context.md, don't just note it: list it as an open question (recommended answer first). When the user accepts the change, update `## Infrastructure decision` in context.md and dispatch `greenfield-vibes:cloud-architect` to regenerate its "Accounts and setup checklist", "Going live, click by click" and "Next.js settings for this host" sections, because scaffold and ship read those.
>
> Resolution protocol: when two specialists contradict each other, do not silently pick one. Surface the trade-off explicitly in the relevant ADR and pick the option with the stronger case, documenting the rejected option.
>
> Return a summary under 400 words listing: (a) the top 10 ADRs by name, (b) the final tech stack, (c) any unresolved open questions that block scaffold. Do not quote the full architecture document back.

## Step 2: Build steps (roadmap)

Once reconciliation is done, dispatch the `greenfield-vibes:roadmap-coach` agent:

> Read the reconciled plan in `.vibes/plan/` plus `.vibes/context.md` and the research reports you need. Write `.vibes/plan/roadmap.md` following your instructions exactly. If a roadmap already exists, keep every milestone ID and every `DONE` / `IN PROGRESS` status; only add, re-word or re-order `TODO` milestones. Return a summary under 200 words.

## After reconciliation

1. List files in `.vibes/plan/` to verify outputs: `architecture.md`, `adrs/`, `c4/`, `module-manifest.yaml`, `open-questions.md`, `PLAN-FOR-HUMANS.md`, `roadmap.md`.
2. Tell the user, in plain English:
   - "Your plan is ready. The easy-to-read version is in `.vibes/plan/PLAN-FOR-HUMANS.md`." Offer to open it.
   - The diagram from PLAN-FOR-HUMANS ("How it works").
   - The milestone names from `roadmap.md` as a numbered list, marking the one where the app goes online.
   - Anything under "Accounts you'll need to create".
3. If `open-questions.md` has questions, ask them **one at a time**, recommended answer first. Record each answer in `open-questions.md` (mark it RESOLVED) and update the affected ADR, `PLAN-FOR-HUMANS.md` and `roadmap.md`.
4. Append to `.vibes/progress.md`: `- {date}: Plan ready ({N} build steps).`
5. Tell the user:
> "Next step: type **/greenfield-vibes:review**. Two specialists try to break the plan (one looks for security problems, one for things that can't be checked) before we build anything. It takes a few minutes."

## Constraints

- **Do not write the plan yourself.** Dispatch the system-design-architect agent for it — it has the context and expertise.
- **Surface conflicts explicitly.** The reconciliation is valuable precisely because it forces choices; don't bury them.
- **Open questions block scaffold.** If ADRs depend on open questions, the scaffold should not run until they're resolved.
- **Beginner-facing summary only.** Never paste ADRs or the architecture doc to the user. Point them at PLAN-FOR-HUMANS.md.
- **Commit-friendly outputs.** Every file in `.vibes/plan/` should be git-committable markdown or YAML or DSL. No binary, no diagrams-as-images.
