#!/usr/bin/env bash
# Checks gh-guard.sh against synthetic Codex PreToolUse inputs.
# Run from anywhere in the repo: bash .codex/hooks/gh-guard.test.sh

# Runs the guard through the hooks.json command with sh -c, as Codex does, so the wiring is checked too.
hook_cmd=$(jq -r '.hooks.PreToolUse[].hooks[].command | select(contains("/gh-guard.sh"))' "$(dirname "$0")/../hooks.json")
fails=0

while IFS= read -r line; do
  want=${line%% *}
  json=${line#* }
  if [ -n "$(printf '%s' "$json" | /bin/sh -c "$hook_cmd")" ]; then got=DENY; else got=ALLOW; fi
  if [ "$got" = "$want" ]; then
    echo "ok    $want  $json"
  else
    echo "FAIL  want $want, got $got  $json"
    fails=$((fails + 1))
  fi
done <<'CASES'
DENY {"tool_name":"Bash","tool_input":{"command":"gh api repos/o/r"}}
DENY {"tool_name":"Bash","tool_input":{"command":"gh auth token"}}
DENY {"tool_name":"Bash","tool_input":{"command":"gh pr merge 1"}}
DENY {"tool_name":"Bash","tool_input":{"command":"gh issue list --json body"}}
DENY {"tool_name":"Bash","tool_input":{"command":"/usr/bin/gh secret list"}}
DENY {"tool_name":"Bash","tool_input":{"command":"gh pr list && gh release create v1"}}
DENY {"tool_name":"Bash","tool_input":{"command":"echo $(gh api user)"}}
DENY {"tool_name":"Bash","tool_input":{"command":"gh run list # gh pr list"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"gh pr create --title t --body b"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"gh -R owner/repo issue create --title t"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"gh pr \\\n  create --title t"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"gh issue list"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"gh label list && gh repo view"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git status"}}
CASES

# A missing jq must exit non-zero, so onFailure "block" in hooks.json denies the call.
if printf '{}' | PATH=/nonexistent /bin/bash "$(dirname "$0")/gh-guard.sh" 2>/dev/null; then
  echo "FAIL  missing jq exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing jq exits non-zero"
fi

[ "$fails" -eq 0 ]
