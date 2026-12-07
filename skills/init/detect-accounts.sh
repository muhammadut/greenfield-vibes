#!/usr/bin/env bash
# greenfield-vibes: which cloud/dev services is this computer already logged in to?
# Prints ONLY "<service>: yes|no|not-installed|unknown". Raw CLI output (which can contain
# emails, account IDs, subscription IDs) is discarded and never reaches the transcript.
# Read-only: no logins, no prompts (stdin closed, pagers and interactive prompts disabled).

export CI=1 GH_PROMPT_DISABLED=1 AWS_PAGER="" PAGER=cat NO_COLOR=1 \
       CLOUDSDK_CORE_DISABLE_PROMPTS=1 AZURE_CORE_NO_COLOR=1

run_quiet() {  # run a command with a time limit, no stdin, no output; return its exit code
  if command -v timeout >/dev/null 2>&1; then
    timeout 10 "$@" </dev/null >/dev/null 2>&1
  elif command -v gtimeout >/dev/null 2>&1; then
    gtimeout 10 "$@" </dev/null >/dev/null 2>&1
  else
    "$@" </dev/null >/dev/null 2>&1
  fi
}

output_has() {  # $1 = regex; rest = command. True if the command's output matches. Output is not printed.
  local pattern="$1"; shift
  local out
  if command -v timeout >/dev/null 2>&1; then
    out="$(timeout 10 "$@" </dev/null 2>&1)"
  else
    out="$("$@" </dev/null 2>&1)"
  fi
  printf '%s' "$out" | grep -Eqi -- "$pattern"
}

report() {  # $1 = label, $2 = cli name, $3.. = check command (exit 0 = logged in)
  local label="$1" cli="$2"; shift 2
  if ! command -v "$cli" >/dev/null 2>&1; then
    echo "$label: not-installed"; return
  fi
  if "$@"; then echo "$label: yes"; else echo "$label: no"; fi
}

report github   gh       run_quiet gh auth status
report vercel   vercel   run_quiet vercel whoami
report netlify  netlify  output_has 'current netlify user|email:' netlify status
report supabase supabase run_quiet supabase projects list
report firebase firebase output_has 'logged in as' firebase login:list
report gcloud   gcloud   output_has '@' gcloud auth list --filter=status:ACTIVE --format=value\(account\)
report azure    az       run_quiet az account show
report aws      aws      run_quiet aws sts get-caller-identity
report cloudflare wrangler output_has 'you are logged in|associated with the email' wrangler whoami
exit 0
