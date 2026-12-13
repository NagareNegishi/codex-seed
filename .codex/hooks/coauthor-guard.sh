#!/usr/bin/env bash
# Codex PreToolUse hook (matchers: Bash, apply_patch): co-author guard.
# Denies tool calls that would put AI attribution into git history.
#
# Fails closed: hooks.json sets onFailure "block", so any failure of this script,
# a missing jq included, denies the call instead of letting it run unchecked.
#
# Deny JSON on exit 0 blocks the call; silent exit 0 lets it run.
# Policy: AGENTS.md (Attribution); research: docs/plans/codex-repo-setup/research/attribution.md.

if ! command -v jq >/dev/null 2>&1; then
  echo "coauthor-guard: jq not found, cannot inspect the call - failing closed." >&2
  exit 1
fi

input=$(jq -r '.tool_input.command // ""')

# Codex trailer and identity, Claude's as well, and both generated-with lines.
attribution='co-authored-by|noreply@(openai|anthropic)\.com|generated with .{0,8}(\[?codex|claude code)'

# Identity overrides, denied whatever value follows: the user's own identity is
# already in ~/.gitconfig, so nothing here needs to set one.
identity='git[[:space:]]+config[[:space:]]+(--[^[:space:]]+[[:space:]]+)*user\.(name|email)|[[:space:]]-c[[:space:]]*user\.(name|email)=|--author[=[:space:]]|GIT_(AUTHOR|COMMITTER)_(NAME|EMAIL)=|(^|[[:space:]])EMAIL='

# A git commit invocation, and a flag that supplies its message from elsewhere.
commit='(^|[^[:alnum:]_./-])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit([[:space:]]|$)'
fromfile='[[:space:]](-F|--file|-t|--template|-C|--reuse-message)([[:space:]]|=)'

reason=""
if printf '%s\n' "$input" | head -n 1 | grep -q '^\*\*\* Begin Patch'; then
  # Only added lines become file content, so a context line that quotes the
  # banned text (as AGENTS.md does) does not block an unrelated edit.
  if printf '%s\n' "$input" | grep '^+' | grep -qiE "$attribution"; then
    reason="a co-author trailer or generated-with line written to a file"
  fi
else
  # Join backslash-newline continuations: grep is line-oriented, so a trailer
  # wrapped across lines would match nothing while the shell still runs it joined.
  cmd=$(printf '%s' "$input" | sed -e ':a' -e 'N' -e '$!ba' -e 's/\\\n//g')
  if printf '%s' "$cmd" | grep -qiE "$attribution"; then
    reason="a co-author trailer or generated-with line"
  elif printf '%s' "$cmd" | grep -qiE "$identity"; then
    reason="an author or committer identity override"
  # A message file may predate this session, so its content was never seen here.
  elif printf '%s' "$cmd" | grep -qE "$commit" && printf '%s' "$cmd" | grep -qE "$fromfile"; then
    reason="a commit message read from a file, which this guard cannot inspect"
  fi
fi

if [ -n "$reason" ]; then
  jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:("Attribution policy: no AI tool may appear as author, co-author, or contributor in git history. Blocked: " + $r + ". Write the message inline with repeated -m and let git take the author from ~/.gitconfig. See AGENTS.md (Attribution).")}}'
fi
