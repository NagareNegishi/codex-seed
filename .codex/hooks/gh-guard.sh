#!/usr/bin/env bash
# Codex PreToolUse hook (matcher: Bash): GitHub CLI allowlist guard.
# Default-deny. Ten (group, verb) pairs may run with args:
#   pr create|edit|list      issue create|edit|view
#   label create|edit|list   repo view
# Plus one exact form with no flags or args: a bare `issue list`.
# Port of .claude/hooks/gh-guard.sh.
#
# Fails closed: hooks.json sets onFailure "block", and a missing jq exits 1.
# Deny JSON on exit 0 blocks the call; silent exit 0 lets it run.

if ! command -v jq >/dev/null 2>&1; then
  echo "gh-guard: jq not found, cannot inspect the call - failing closed." >&2
  exit 1
fi

input=$(jq -r '.tool_input.command // ""')

# Join backslash-newline continuations, as the shell does before running it.
cmd=$(printf '%s' "$input" | sed -e ':a' -e 'N' -e '$!ba' -e 's/\\\n//g')

# The CLI name at a word boundary; a leading / or . admits a path-qualified call.
present='(^|[^[:alnum:]_-])gh([[:space:]]|$)'

# Anchored at segment start, so a permitted pair later in the segment (in a title or
# quoted body) cannot whitelist a denied call before it. Global flags may come first,
# each with one value token, so `-R owner/repo issue create` resolves to `issue create`.
allowed='^[[:space:]]*gh([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+(pr[[:space:]]+(create|edit|list)|issue[[:space:]]+(create|edit|view)|label[[:space:]]+(create|edit|list)|repo[[:space:]]+view)([[:space:]]|$)'

# Bare `issue list` only: listing stays open issues and titles, with no bulk body dump.
issue_list='^[[:space:]]*gh[[:space:]]+issue[[:space:]]+list[[:space:]]*\)?[[:space:]]*$'

# Each call is judged on its own; a call inside $( ) or backticks is split out too.
segments=$(printf '%s' "$cmd" | sed -E 's/(&&|\|\||;|\||`|\$\(|&)/\n/g')

deny=0
while IFS= read -r seg; do
  if printf '%s' "$seg" | grep -qE "$present" \
    && ! printf '%s' "$seg" | grep -qE "$allowed" \
    && ! printf '%s' "$seg" | grep -qE "$issue_list"; then
    deny=1
    break
  fi
done <<EOF
$segments
EOF

if [ "$deny" = 1 ]; then
  jq -n '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:"GitHub CLI allowlist: only these pairs may run, with args - pr create|edit|list, issue create|edit|view, label create|edit|list, repo view - plus a bare issue list with no flags or args. Every other subcommand, group, extension and alias is blocked. If the CLI name is message or file text rather than a command, reword it. If you need a blocked form, ask the user."}}'
fi
