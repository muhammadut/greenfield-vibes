#!/usr/bin/env bash
# greenfield-vibes PreToolUse guard for Bash and PowerShell commands.
# A seat belt, not a lock: it pattern-matches command text, so unusual phrasings can slip past.
#  - Secrets about to be committed (secret files not ignored, or already staged): DENY, tell Claude why.
#  - Commands that delete folders, throw away changes, rewrite/expose the online copy or wipe database data: ASK the human.
# Reads the hook JSON on stdin and inspects only tool_input.command (not descriptions). Works without jq.
# Turn off: GREENFIELD_VIBES_GUARD=off (separate from the beginner-context switch).

[ "${GREENFIELD_VIBES_GUARD:-on}" = "off" ] && exit 0

input="$(cat)"
project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"

# Extract the JSON string value of "command" (handles escaped quotes). Fallback: whole input.
cmd="$(printf '%s' "$input" | grep -oE '"command"[[:space:]]*:[[:space:]]*"([^"\\]|\\.)*"' | head -n 1 \
       | sed -E 's/^"command"[[:space:]]*:[[:space:]]*"//; s/"$//')"
[ -z "$cmd" ] && cmd="$input"
# Unescape common JSON escapes so patterns see the real text.
cmd="$(printf '%s' "$cmd" | sed -e 's/\\"/"/g' -e 's/\\\\/\\/g' -e 's/\\n/ /g' -e 's/\\t/ /g')"

decide() {  # $1 = ask|deny, $2 = reason (no double quotes or backslashes)
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"%s"}}\n' "$1" "$2"
  exit 0
}
has() { printf '%s' "$cmd" | grep -Eiq -- "$1"; }

SECRET_FILES='(^|/)(\.env(\..+)?|[^/]*\.pem|[^/]*\.key|[^/]*\.p12|[^/]*\.keystore|id_rsa[^/]*|credentials[^/]*\.json|service-account[^/]*\.json)$'
GIT='git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+'

# 1. Secrets about to be saved into git history.
if has "${GIT}(add|commit)"; then
  if command -v git >/dev/null 2>&1 && git -C "$project_dir" rev-parse --git-dir >/dev/null 2>&1; then
    # a) secret-looking files on disk that git would pick up (not ignored)
    loose="$(git -C "$project_dir" ls-files --others --modified --exclude-standard 2>/dev/null \
             | grep -E "$SECRET_FILES" | grep -v '\.env\.example$' | head -n 3 | tr '\n' ' ')"
    if [ -n "$loose" ]; then
      decide deny "greenfield-vibes guard: $loose looks like a secrets file and is not in .gitignore, so this would save it into git history (and to GitHub on the next push). Add it to .gitignore (keep !.env.example), then run the save gate again. Explain this to the user in one plain sentence."
    fi
    # b) secret-looking files already staged, at commit time
    if has "${GIT}commit"; then
      staged="$(git -C "$project_dir" diff --cached --name-only 2>/dev/null \
                | grep -E "$SECRET_FILES" | grep -v '\.env\.example$' | head -n 3 | tr '\n' ' ')"
      if [ -n "$staged" ]; then
        decide deny "greenfield-vibes guard: secret-looking file(s) are staged for this save point: $staged. Unstage them with git rm --cached (this keeps them on disk), add them to .gitignore, and run the save gate again."
      fi
    fi
  fi
fi

# 2. Deleting folders (bash, PowerShell, cmd, .NET, Node/Python helpers).
if has 'rm[[:space:]]+(-[a-z]*r|--recursive)|Remove-Item[^|;]*-(Recurse|r)([^a-z]|$)|(^|[;&|[:space:]])(ri|del|erase)[[:space:]][^|;]*-(Recurse|r)([^a-z]|$)|(rd|rmdir)[[:space:]]+/s|del[[:space:]]+/[sq]|Directory\]::Delete|shutil\.rmtree|rimraf|rmSync\([^)]*recursive'; then
  if ! has '^[[:space:]]*rm[[:space:]]+-rf?[[:space:]]+(\.next|node_modules|out)[[:space:]]*$'; then  # rebuildable caches
    decide ask "greenfield-vibes guard: this command deletes a folder and everything in it. Only say yes if you asked for something to be deleted. Not sure? Say no and ask Claude what it would delete."
  fi
fi

# 3. Throwing away changes that may not be in a save point.
discard=0
has "${GIT}reset[[:space:]]+[^|;&]*--hard" && discard=1
has "${GIT}clean[[:space:]]+-[a-z]*f" && discard=1
has "${GIT}(checkout|switch)[[:space:]]+[^|;&]*(-f([^a-z]|$)|--force|--discard-changes)" && discard=1
has "${GIT}checkout[[:space:]]+(--|\.)([^a-zA-Z0-9_/-]|$)" && discard=1
has "${GIT}stash[[:space:]]+(drop|clear)" && discard=1
has "${GIT}branch[[:space:]]+-D" && discard=1
# git restore discards edits, except the pure unstage form "git restore --staged <file>"
if has "${GIT}restore([[:space:]]|$)"; then
  if ! has "${GIT}restore[[:space:]]+--staged[[:space:]]" || has '--worktree'; then discard=1; fi
fi
if [ "$discard" = 1 ]; then
  decide ask "greenfield-vibes guard: this command throws away changes that may not be in a save point. It is expected inside /greenfield-vibes:undo after the safety copy is verified. Otherwise, say no and ask Claude to make a save point first."
fi

# 4. Rewriting, deleting or exposing the online copy.
if has "${GIT}push[^|;&]*(--force|[[:space:]]-f([^a-zA-Z0-9_-]|$)|--delete|[[:space:]]:[a-zA-Z0-9_/-]+)|gh[[:space:]]+repo[[:space:]]+(delete|edit[^|;&]*--visibility[[:space:]]+public)|gh[[:space:]]+repo[[:space:]]+create[^|;&]*--public"; then
  decide ask "greenfield-vibes guard: this command overwrites, deletes or makes public the online copy of your app on GitHub. Say no unless you asked for exactly this."
fi

# 5. Wiping database data.
if has 'drop[[:space:]]+(table|database|schema)|truncate[[:space:]]+(table[[:space:]]+)?[a-z_."]+|supabase[[:space:]]+db[[:space:]]+reset|firestore:delete|delete[[:space:]]+from[[:space:]]+[a-z_."]+[[:space:]]*([^a-zA-Z0-9_ ]|$)'; then
  decide ask "greenfield-vibes guard: this command permanently deletes data from your database. Say no unless you asked for data to be wiped."
fi

exit 0
