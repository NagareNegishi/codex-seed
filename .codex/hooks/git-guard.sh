#!/usr/bin/env bash
# Codex PreToolUse hook (matcher: Bash): git guard.
# Denies git commands that change branches, history, remotes or the index in bulk.
# Port of the git deny rules in .claude/settings.json and of .claude/hooks/fetch-guard.sh.
#
# Fails closed: hooks.json sets onFailure "block", and a missing jq exits 1.
# Deny JSON on exit 0 blocks the call; silent exit 0 lets it run.

if ! command -v jq >/dev/null 2>&1; then
  echo "git-guard: jq not found, cannot inspect the call - failing closed." >&2
  exit 1
fi

# The one command that may transfer from a remote, compared byte-exact per segment.
allowed_fetch='git fetch origin main'

# git, then optional global options (each may carry one value token), then the subcommand.
# A leading / admits a path-qualified /usr/bin/git.
git='(^|[;&|(`/]|[[:space:]])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+'
denied_sub='(push|pull|checkout|switch|merge|rebase|reset|clean|stash|branch|tag|clone|submodule|fetch|remote[[:space:]]+update)([[:space:]]|$)'
# git add with ., ./, --all, --update, --force, or a short-flag cluster holding A, u or f.
bulk_add='add([[:space:]]+[^[:space:]]+)*[[:space:]]+(\.|\./|-[[:alpha:]]*[Auf][[:alpha:]]*|--all|--update|--force)([[:space:]]|$)'

# Prints the reason one command segment is denied, or nothing when it may run.
judge_segment() {
  local seg
  seg=$(printf '%s' "$1" | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//')
  [ "$seg" = "$allowed_fetch" ] && return
  local sub
  sub=$(printf '%s' "$seg" | grep -oE "${git}${denied_sub}" | head -n 1 | sed -E 's/[[:space:]]+$//; s/.*[[:space:]]remote update$/remote update/; t; s/.*[[:space:]]//')
  if [ -n "$sub" ]; then
    echo "git $sub"
  elif printf '%s' "$seg" | grep -qE "${git}${bulk_add}"; then
    echo "a bulk or forced git add"
  fi
}

input=$(jq -r '.tool_input.command // ""')

# Join backslash-newline continuations, as the shell does before running it.
cmd=$(printf '%s' "$input" | sed -e ':a' -e 'N' -e '$!ba' -e 's/\\\n//g')

# Each command in a chain is judged on its own, so the allowed fetch can sit beside
# other commands; splitting at $( and backticks exposes a command hidden in a substitution.
segments=$(printf '%s' "$cmd" | sed -E 's/(&&|\|\||;|\||`|\$\(|&)/\n/g')

reason=""
while IFS= read -r seg; do
  reason=$(judge_segment "$seg")
  [ -n "$reason" ] && break
done <<EOF
$segments
EOF

if [ -n "$reason" ]; then
  jq -n --arg r "$reason" --arg a "$allowed_fetch" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:("Git policy: branch, history, remote and bulk-index commands are blocked; the only fetch allowed is the exact `" + $a + "`. Blocked: " + $r + ". Stage files by name with git add <path>. If the words are message or file text rather than a command, reword them. For anything else, ask the user.")}}'
fi
