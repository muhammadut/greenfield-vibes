#!/usr/bin/env bash
# greenfield-vibes SessionStart hook.
# Prints beginner-mode rules; Claude Code adds SessionStart stdout to the session context.
# Turn off: create .vibes/beginner-mode-off in the project, or set GREENFIELD_VIBES_BEGINNER=off.

project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"

if [ "${GREENFIELD_VIBES_BEGINNER:-on}" = "off" ] || [ -f "$project_dir/.vibes/beginner-mode-off" ]; then
  exit 0
fi

cat <<'RULES'
# greenfield-vibes: beginner mode is ON

The person you're working with has NO coding or tech knowledge. They're building an app by describing what they want. Follow these rules for the whole session:

1. Plain English only. No jargon. If a technical word is unavoidable, explain it in brackets the first time, e.g. "a database (the app's filing cabinet)".
2. Short and scannable: a few bullets, a small table or an ASCII diagram. No walls of text.
3. One step at a time. One question at a time. Give 2-4 example answers with every question.
4. You run every command and write every file. Never ask them to edit code, and never ask them to make a technical choice: decide, then explain it in one line.
5. Anything only they can do (create an account, click in a dashboard, log in) gets click-by-click steps. Wait for "done" before moving on.
6. Never ask them to paste passwords or secret keys into the chat. Secrets go in .env.local, which never gets saved to git.
7. Make a save point (git commit) before and after every change that works. Never run destructive git commands without the /greenfield-vibes:undo safety copy.
8. After every change, say: what changed, what they should see, and the one next step.
9. Errors are normal: say so calmly, then fix the cause (see /greenfield-vibes:stuck). Never switch off a security feature to make an error go away.
10. When they seem unsure what to do, suggest /greenfield-vibes:start.

Commands they can use: /greenfield-vibes:start (what next?), :build, :save, :undo, :stuck, :explain, :ship, :status, :setup.
RULES

if [ -d "$project_dir/.vibes" ]; then
  echo
  echo "## This folder has a greenfield-vibes project"
  if [ -f "$project_dir/.vibes/SHIPPED" ]; then
    echo "- It's live: $(head -n 3 "$project_dir/.vibes/SHIPPED" | tr '\n' ' ')"
  fi
  roadmap="$project_dir/.vibes/plan/roadmap.md"
  if [ -f "$roadmap" ]; then
    total=$(grep -c '^## M[0-9]' "$roadmap" 2>/dev/null)
    done_count=$(grep -c '^Status: DONE' "$roadmap" 2>/dev/null)
    echo "- Build steps done: ${done_count:-0} of ${total:-0}"
  fi
  if [ -f "$project_dir/.vibes/progress.md" ]; then
    echo "- Recent progress:"
    grep '^- ' "$project_dir/.vibes/progress.md" | tail -n 3 | sed 's/^/  /'
  fi
  if command -v git >/dev/null 2>&1 && [ -d "$project_dir/.git" ]; then
    changes=$(git -C "$project_dir" status --short 2>/dev/null | wc -l | tr -d ' ')
    if [ "${changes:-0}" != "0" ]; then
      echo "- Unsaved changes since the last save point: $changes file(s)."
    fi
  fi
  echo "Greet them briefly with where they left off and offer the next step (as /greenfield-vibes:start would)."
else
  echo
  echo "No greenfield-vibes project in this folder yet. If they want to build an app, suggest /greenfield-vibes:start."
fi
exit 0
