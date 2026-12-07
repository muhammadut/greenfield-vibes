> **Note (greenfield-vibes):** this document is inherited from the original greenfield plugin and describes its enterprise workflow and 9 agents. Paths were updated to `.vibes/` and commands to `/greenfield-vibes:`. For what greenfield-vibes changes and adds, see `docs/vibes-changes.md` and the top-level `README.md`.

# Greenfield Workflow

## State machine

```
      ┌──────────────┐
      │  empty dir   │
      └──────┬───────┘
             │
             │ /greenfield-vibes:init
             ▼
      ┌──────────────┐
      │   INIT       │──── .vibes/context.md
      │              │──── .vibes/assets/
      └──────┬───────┘
             │
             │ /greenfield-vibes:research
             ▼
      ┌──────────────┐
      │  RESEARCH    │──── 9 parallel agents
      │              │──── .vibes/research/*.md (9 files)
      └──────┬───────┘
             │
             │ /greenfield-vibes:architect
             ▼
      ┌──────────────┐
      │  ARCHITECT   │──── system-design-architect reconciliation
      │              │──── .vibes/plan/architecture.md
      │              │──── .vibes/plan/adrs/
      │              │──── .vibes/plan/c4/
      │              │──── .vibes/plan/module-manifest.yaml
      └──────┬───────┘
             │
             │ /greenfield-vibes:review
             ▼
      ┌──────────────┐
      │   REVIEW     │──── security + qa adversarial pair
      │              │──── .vibes/review/security-review.md
      │              │──── .vibes/review/test-review.md
      └──────┬───────┘
             │
             ├── BLOCKED ──▶ revise plan, re-run architect
             │
             │ /greenfield-vibes:scaffold --template <name>
             ▼
      ┌──────────────┐
      │  SCAFFOLD    │──── hydrate templates/<name>/
      │              │──── writes source tree, infra, CI/CD, compliance
      │              │──── .vibes/SCAFFOLD_COMPLETE
      └──────┬───────┘
             │
             │ user reviews, installs deps, git init, git commit
             ▼
      ┌──────────────┐
      │  BROWNFIELD  │──── hand off to Rival for features
      └──────────────┘
```

## Time budget

| Phase | Command | Agent count | Wall time |
|---|---|---|---|
| Init | /greenfield-vibes:init | 0 (interview only) | 5-10 min (human input) |
| Research | /greenfield-vibes:research | 9 parallel | 5-10 min |
| Architect | /greenfield-vibes:architect | 1 (system-design-architect reconcile) | 2-5 min |
| Review | /greenfield-vibes:review | 2 parallel (security + qa) | 2-5 min |
| Scaffold | /greenfield-vibes:scaffold --template <name> | 0 (template hydration) | 1-3 min |
| **Total** | | | **~20-35 min** |

Plus human review time between phases. Expect a real first-time run on a non-trivial project to be 1-2 hours end-to-end.

## Checkpoints

The user can exit and resume at any phase. Re-running `/greenfield-vibes:status` shows where you are. Re-running a phase command overwrites only that phase's outputs.

The only irreversible step is `/greenfield-vibes:scaffold` (it writes to the target directory). Everything before it lives in `.vibes/` and is scoped.

## Failure modes

### Research agent produces empty/thin output
Cause: context.md is too vague. Fix: re-run `/greenfield-vibes:init` and push the user for more specifics in the weak section.

### Architect finds unresolvable contradictions
Cause: two specialists made contradictory assumptions about the stack or scale. Fix: architect surfaces the conflict in `open-questions.md`, user resolves, re-run architect.

### Review finds blockers
Cause: plan has unshippable issues (e.g., missing DSR endpoints, long-lived secrets). Fix: revise plan, re-run architect, re-run review. Do not scaffold with unresolved blockers.

### Scaffold target has conflicting files
Cause: target directory is not clean. Fix: scaffold aborts; user cleans and retries.

## Reentrancy

The entire workflow is reentrant — every skill is idempotent on its inputs. If the harness crashes mid-research, re-run `/greenfield-vibes:research` and only the missing agents will actually do work (they'll see existing files and skip). Same for architect and review.

The exception: scaffold. Once scaffolded, the project is brownfield and the workflow ends.
