#!/usr/bin/env bash
# greenfield-vibes PreToolUse guard for Bash and PowerShell commands.
# - Risky commands (delete folders, wipe git history, drop tables): ask the human first.
# - git add/commit while a secrets file (.env*) isn't git-ignored: deny, and tell Claude to fix .gitignore.
# Reads the hook JSON on stdin. Works without jq: it pattern-matches the raw JSON text.
# Turn off: GREENFIELD_VIBES_BEGINNER=off.

[ "${GREENFIELD_VIBES_BEGINNER:-on}" = "off" ] && exit 0

input="$(cat)"
project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"

decide() {  # $1 = ask|deny, $2 = reason (no double quotes or backslashes)
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"%s"}}\n' "$1" "$2"
  exit 0
}

has() { printf '%s' "$input" | grep -Eiq -- "$1"; }

# 1. Secrets about to be saved into git history.
if has 'git (add|commit)'; then
  if command -v git >/dev/null 2>&1 && [ -d "$project_dir/.git" ]; then
    for f in .env .env.local .env.development.local .env.production .env.production.local; do
      if [ -f "$project_dir/$f" ] && ! git -C "$project_dir" check-ignore -q "$f" 2>/dev/null; then
        decide deny "greenfield-vibes guard: $f holds secret keys and is not in .gitignore, so this would save the secrets into git history (and to GitHub on the next push). Add .env* to .gitignore first (and keep !.env.example), then try again. Explain this to the user in one plain sentence."
      fi
    done
  fi
fi

# 2. Destructive commands: pause for a human yes/no.
if has 'rm +-[a-z]*r[a-z]*f|rm +-[a-z]*f[a-z]*r|rm +-r |Remove-Item[^|;]*-Recurse|rd +/s|rmdir +/s|del +/[sq]'; then
  decide ask "greenfield-vibes guard: this command deletes a folder and everything in it. Only say yes if you asked for something to be deleted. Not sure? Say no and ask Claude what it would delete."
fi
if has 'git +reset +--hard|git +clean +-[a-z]*f|git +checkout +(--|\.)([^a-zA-Z0-9_/-]|$)|git +restore +(\.|--staged +\.)|git +branch +-D'; then
  decide ask "greenfield-vibes guard: this command throws away changes in your app that may not be in a save point. It is expected right after /greenfield-vibes:undo made a safety copy. Otherwise, say no and ask Claude to make a save point first."
fi
if has 'git +push[^|;&]*(--force|-f([^a-zA-Z0-9_-]|$))'; then
  decide ask "greenfield-vibes guard: a force-push overwrites the online backup on GitHub and can permanently lose work. Say no unless you are sure; Claude should normally never need this."
fi
if has 'drop +(table|database|schema)|truncate +table|supabase +db +reset|delete +from +[a-z_."]+ *([^a-zA-Z0-9_ ]|$)'; then
  decide ask "greenfield-vibes guard: this command permanently deletes data from your database. Say no unless you asked for data to be wiped."
fi

exit 0
