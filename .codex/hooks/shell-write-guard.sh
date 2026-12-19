#!/usr/bin/env bash
# Codex PreToolUse hook (matcher: Bash): shell-write guard.
# Denies shell commands that change files, so every edit goes through apply_patch
# and shows as a diff. Sees only the command text: scripts that write, and input
# sent into an open shell session, pass unchecked.
#
# Fails closed: hooks.json sets onFailure "block", and a missing jq exits 1.
# Deny JSON on exit 0 blocks the call; silent exit 0 lets it run.
# Policy: AGENTS.md (Non-negotiable rules); research: docs/plans/codex-repo-setup/research/ide-diff.md.

if ! command -v jq >/dev/null 2>&1; then
  echo "shell-write-guard: jq not found, cannot inspect the call - failing closed." >&2
  exit 1
fi

input=$(jq -r '.tool_input.command // ""')

# Join backslash-newline continuations, as the shell does before running it.
cmd=$(printf '%s' "$input" | sed -e ':a' -e 'N' -e '$!ba' -e 's/\\\n//g')

# Command name at a word start; flags searched up to the next | ; or &.
start='(^|[^[:alnum:]_./-])'
args='([[:space:]][^|;&]*)?[[:space:]]'
# A short-flag cluster ending in i, with an optional backup suffix (-i, -pi, -i.bak).
iflag='-[[:alpha:]]*i([^[:alpha:][:space:]][^[:space:]]*)?([[:space:]]|$)'
git="${start}git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+"

# Redirects that write no file: /dev/null targets and fd duplication.
other_redirects=$(printf '%s' "$cmd" | sed -E -e 's#[0-9&]?>>?[[:space:]]*/dev/null##g' -e 's#[0-9]?>&[0-9-]##g')

reason=""
if printf '%s' "$cmd" | grep -qE "${start}sed${args}(${iflag}|--in-place)"; then
  reason="sed in-place edit"
elif printf '%s' "$cmd" | grep -qE "${start}perl${args}${iflag}"; then
  reason="perl in-place edit"
elif printf '%s' "$cmd" | grep -qE "${start}g?awk${args}-i[[:space:]]*inplace"; then
  reason="awk in-place edit"
elif printf '%s' "$cmd" | grep -qE "${start}tee([[:space:]]|$)"; then
  reason="tee"
elif printf '%s' "$other_redirects" | grep -q '>'; then
  reason="a > or >> redirect"
elif printf '%s' "$cmd" | grep -qE "${git}restore([[:space:]]|$)"; then
  reason="git restore"
elif printf '%s' "$cmd" | grep -qE "${git}checkout${args}--([[:space:]]|$)"; then
  reason="git checkout on a file"
fi

if [ -n "$reason" ]; then
  jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:("File changes must go through apply_patch so they show as a diff. Blocked: " + $r + ". Make the change with apply_patch. See AGENTS.md (Non-negotiable rules).")}}'
fi
