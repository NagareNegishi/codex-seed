#!/usr/bin/env bash
# Codex PreToolUse hook (matchers: Bash, apply_patch): env file guard.
# Denies any shell command that names a file holding secrets, and any patch that
# targets one. Port of .claude/hooks/env-file-guard.sh.
# No escape marker: the user reads or edits these files themselves.
#
# Fails closed: hooks.json sets onFailure "block", and a missing jq exits 1.
# Deny JSON on exit 0 blocks the call; silent exit 0 lets it run.

if ! command -v jq >/dev/null 2>&1; then
  echo "env-file-guard: jq not found, cannot inspect the call - failing closed." >&2
  exit 1
fi

pattern='(^|[^[:alnum:]_])\.env(\.[[:alnum:]_.-]+)?([^[:alnum:]_.-]|$)|appsettings\.[[:alnum:]_-]+\.json|creds\.json|/etc/secrets|docker-compose\.override\.yml'

input=$(jq -r '.tool_input.command // ""')

if printf '%s\n' "$input" | head -n 1 | grep -q '^\*\*\* Begin Patch'; then
  # Only the file-path header lines: a patch body that mentions .env in prose
  # (a doc about this guard) touches no secret file.
  text=$(printf '%s\n' "$input" | grep -E '^\*\*\* [[:alpha:] ]+: ')
else
  text=$input
fi

# Templates carry no secrets; drop them before matching.
text=$(printf '%s' "$text" | sed -E 's/\.env\.example//g; s/appsettings\.[[:alnum:]_.-]*\.example\.json//g')

if printf '%s' "$text" | grep -qE "$pattern"; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:"Env file guard: this call touches a file that holds secrets (.env*, appsettings.<Env>.json, creds.json, /etc/secrets, docker-compose.override.yml). Do not read or change it by any route. Ask the user to supply or edit the value themselves."}}'
fi
