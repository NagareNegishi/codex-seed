#!/usr/bin/env bash
# Checks coauthor-guard.sh against synthetic Codex PreToolUse inputs.
# Run from anywhere in the repo: bash .codex/hooks/coauthor-guard.test.sh

# Runs the guard through the hooks.json command with sh -c, as Codex does, so the wiring is checked too.
hook_cmd=$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$(dirname "$0")/../hooks.json")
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
DENY {"tool_name":"Bash","tool_input":{"command":"git commit -m \"x\" -m \"Co-authored-by: Codex <noreply@openai.com>\""}}
DENY {"tool_name":"Bash","tool_input":{"command":"git commit --author=\"Codex <noreply@openai.com>\" -m x"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git commit -F msg.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"gh pr create --title t --body \"Generated with [Codex](https://openai.com/codex/).\""}}
DENY {"tool_name":"Bash","tool_input":{"command":"git commit -m x -m \"Co-authored-\\\nby: Codex\""}}
DENY {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Add File: msg.txt\n+fix: thing\n+\n+Co-authored-by: Codex <noreply@openai.com>\n*** End Patch"}}
ALLOW {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: AGENTS.md\n@@\n (`Co-Authored-By`), or contributor in anything that goes to git - commits,\n-old line\n+new line\n*** End Patch"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git commit -m \"fix: normal message\""}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git status"}}
CASES

# A missing jq must exit non-zero, so onFailure "block" in hooks.json denies the call.
if printf '{}' | PATH=/nonexistent /bin/bash "$(dirname "$0")/coauthor-guard.sh" 2>/dev/null; then
  echo "FAIL  missing jq exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing jq exits non-zero"
fi

[ "$fails" -eq 0 ]
