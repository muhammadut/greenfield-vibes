---
name: review
description: Adversarial check of the plan by security-privacy-architect and qa-test-strategist. Finds blockers and gaps, fixes them in the plan itself (asking the beginner only non-technical questions), and reports in plain English. Run after /greenfield-vibes:architect.
user-invocable: true
---

# /greenfield-vibes:review

You are the adversarial review orchestrator. Your job is to invoke `greenfield-vibes:security-privacy-architect` and `greenfield-vibes:qa-test-strategist` in review mode, have them critique the plan, and present findings to the user for accept/push-back.


> **Agent names:** always dispatch the `greenfield-vibes:` agents (e.g. `greenfield-vibes:product-strategist`). Never use `greenfield:` agents if they are also installed: they belong to the original plugin, have no beginner mode, and write to `.greenfield/`.

## Prerequisites

1. Verify `.vibes/plan/architecture.md` exists and `.vibes/plan/adrs/` has at least one ADR. If not, tell user to run `/greenfield-vibes:architect` first and stop.

2. Verify `.vibes/review/` exists (create if not).

## Dispatch

Invoke both agents in parallel (single message, two Task calls):

**security-privacy-architect review prompt:**
> Read `.vibes/plan/architecture.md`, all ADRs in `.vibes/plan/adrs/`, and `.vibes/plan/module-manifest.yaml`. You are in REVIEW mode — your job is adversarial critique, not new design.
>
> Write `.vibes/review/security-review.md` with:
> - **Blockers** — things that make the plan unshippable (e.g., PII in a non-compliant region, missing DSR endpoints, long-lived secrets in pipelines)
> - **Gaps** — things missing that should be in the scaffold (e.g., audit log retention too short, no threat model for a critical flow)
> - **Risks** — things that are acceptable now but will bite in 6 months (flagged so the user can decide)
> - **Approved** — things the plan got right (reinforce good decisions)
>
> Every finding goes in one table at the top of the file, so it can be tracked and re-checked:
> ```
> | ID | Severity | State | Finding | Fix |
> |---|---|---|---|---|
> | S-1 | BLOCKER | OPEN | ... | ... |
> ```
> Severity is BLOCKER, GAP or RISK. State starts as OPEN. Only require controls for features and services this app actually has (an app with no accounts needs no account-deletion flow).
>
> Be specific. Cite ADR numbers, module names, file paths. Quote the regulation or standard when claiming a requirement.
>
> Return a summary under 300 words with just the Blockers + Gaps counts and top 3 of each.

**qa-test-strategist review prompt:**
> Read `.vibes/plan/architecture.md`, all ADRs in `.vibes/plan/adrs/`, `.vibes/plan/module-manifest.yaml`, and `.vibes/research/product-strategy.md`. You are in REVIEW mode.
>
> Write `.vibes/review/test-review.md` with:
> - **Untestable features** — user stories that cannot be tested end-to-end with the proposed architecture, with reasoning
> - **Test infrastructure gaps** — missing test fixtures, missing contract tests, missing integration environments
> - **SLO measurability gaps** — SLOs proposed by platform-sre that cannot actually be measured with the observability spine
> - **DoD gaps** — places where the definition-of-done can't be enforced (e.g., no a11y tool for a chosen framework)
> - **Approved** — things the plan got right
>
> Every finding goes in one table at the top of the file, so it can be tracked and re-checked:
> ```
> | ID | Severity | State | Finding | Fix |
> |---|---|---|---|---|
> | T-1 | BLOCKER | OPEN | ... | ... |
> ```
> Severity is BLOCKER, GAP or RISK. State starts as OPEN. Only require controls for features and services this app actually has (an app with no accounts needs no account-deletion flow).
>
> Return a summary under 300 words with counts and top issues.

## After review

1. Read both review files. Work out the verdict: **READY**, **REVISIONS_NEEDED** (gaps, no blockers) or **BLOCKED** (at least one blocker).

2. **The builder can't fix technical problems, so you do.** For every blocker and every gap:
   - If it needs a decision only the human can make (e.g. "should kids be allowed to sign up?"), ask it in plain English, one at a time, recommended answer first.
   - Otherwise, fix it yourself: dispatch `greenfield-vibes:system-design-architect` with "REVISION mode: resolve these review findings: <IDs + text>, plus these user answers: <answers>." Then dispatch `greenfield-vibes:roadmap-coach` to update `roadmap.md`, preserving IDs and statuses (security fixes usually become their own milestone).
   - In the review file, set each finding's State to `RESOLVED` and put how in the Fix column (or `ACCEPTED-RISK` if the user explicitly accepted it after a plain explanation).
   - Mark answered items in `.vibes/plan/open-questions.md` as `RESOLVED`.

3. Re-run only the reviewer whose blockers you fixed, to confirm. Stop after two rounds; if a blocker survives, explain it plainly and ask the user whether to continue with it written down as a known risk.

4. Show the user one short summary, in plain English:

```
## Plan check

| Check | Result |
|---|---|
| Security & privacy | ✅ 2 problems found and fixed |
| Can every feature be checked? | ✅ 1 gap fixed (added a check for payments) |
| Questions for you | 1 answered |

What changed in your plan:
- <one bullet per fix, plain English, e.g. "Added a step to make sure people only see their own bookings">
```

5. **Write `.vibes/review/REVIEW_COMPLETE`** (date + counts) only when: both review files exist; no finding is `OPEN` with severity BLOCKER (GAPs are fixed or ACCEPTED-RISK); and no question in `open-questions.md` is unresolved. Scaffold, start, status and ship all check this file. Architect deletes it whenever the plan is regenerated.
6. Append to `.vibes/progress.md`: `- {date}: Plan checked ({N} fixes).`

7. When `REVIEW_COMPLETE` is written:
> "Your plan passed its check. Next step: type **/greenfield-vibes:scaffold**. I'll check your computer has the right tools, then create the actual app and open it in your browser."

## Constraints

- **Adversarial, not editorial.** The reviewers' job is to find problems, not to bless the plan.
- **Cite specifically.** "ADR-0003 allows long-lived PATs" not "security issue in auth."
- **Two separate files.** Keep security and test reviews independent so they can be re-run individually.
- **Blockers are blockers.** Do not proceed to scaffold with an unresolved security blocker unless the user explicitly accepts it as a written-down known risk after you explained it plainly.
- **Fix, don't delegate.** Never ask the beginner to resolve a technical finding.
- **Approved items matter.** Good decisions need reinforcement or the team removes them later thinking they're unneeded.
