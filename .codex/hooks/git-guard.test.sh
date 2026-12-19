#!/usr/bin/env bash
# Checks git-guard.sh against synthetic Codex PreToolUse inputs.
# Run from anywhere in the repo: bash .codex/hooks/git-guard.test.sh

# Runs the guard through the hooks.json command with sh -c, as Codex does, so the wiring is checked too.
hook_cmd=$(jq -r '.hooks.PreToolUse[].hooks[].command | select(contains("/git-guard.sh"))' "$(dirname "$0")/../hooks.json")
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
DENY {"tool_name":"Bash","tool_input":{"command":"git push origin main"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git -C . push"}}
DENY {"tool_name":"Bash","tool_input":{"command":"/usr/bin/git pull"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git status && git checkout main"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git switch -c x"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git reset --hard"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git stash"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git branch -D x"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git tag v1"}}
DENY {"tool_name":"Bash","tool_input":{"command":"echo $(git clean -fd)"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git remote update"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git fetch"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git fetch origin main --tags"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git \\\npush"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git add ."}}
DENY {"tool_name":"Bash","tool_input":{"command":"git add -A"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git add src --all"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git add -fv secret.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git add --update"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git fetch origin main"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git fetch origin main && git log origin/main -1"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git add src/a.ts docs/b.md"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git add -p src/a.ts"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git commit -m \"fix: thing\""}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git status"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git log --oneline -5 | grep push"}}
CASES

# A missing jq must exit non-zero, so onFailure "block" in hooks.json denies the call.
if printf '{}' | PATH=/nonexistent /bin/bash "$(dirname "$0")/git-guard.sh" 2>/dev/null; then
  echo "FAIL  missing jq exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing jq exits non-zero"
fi

[ "$fails" -eq 0 ]
