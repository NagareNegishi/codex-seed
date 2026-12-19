#!/usr/bin/env bash
# Checks env-file-guard.sh against synthetic Codex PreToolUse inputs.
# Run from anywhere in the repo: bash .codex/hooks/env-file-guard.test.sh

# Runs the guard through the hooks.json command with sh -c, as Codex does, so the wiring is checked too.
hook_cmd=$(jq -r '.hooks.PreToolUse[].hooks[].command | select(contains("/env-file-guard.sh"))' "$(dirname "$0")/../hooks.json")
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
DENY {"tool_name":"Bash","tool_input":{"command":"cat .env"}}
DENY {"tool_name":"Bash","tool_input":{"command":"grep KEY .devcontainer/.env.local"}}
DENY {"tool_name":"Bash","tool_input":{"command":"cat appsettings.Production.json"}}
DENY {"tool_name":"Bash","tool_input":{"command":"head creds.json"}}
DENY {"tool_name":"Bash","tool_input":{"command":"ls /etc/secrets"}}
DENY {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: .devcontainer/.env\n@@\n-A=1\n+A=2\n*** End Patch"}}
DENY {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Add File: docker-compose.override.yml\n+x: 1\n*** End Patch"}}
DENY {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: notes.txt\n*** Move to: .env\n@@\n-a\n+b\n*** End Patch"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"cat .env.example"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"cat src/environment.ts"}}
ALLOW {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: docs/setup.md\n@@\n-old\n+Copy .env.example to .env and fill it in.\n*** End Patch"}}
ALLOW {"tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Add File: .env.example\n+A=\n*** End Patch"}}
CASES

# A missing jq must exit non-zero, so onFailure "block" in hooks.json denies the call.
if printf '{}' | PATH=/nonexistent /bin/bash "$(dirname "$0")/env-file-guard.sh" 2>/dev/null; then
  echo "FAIL  missing jq exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing jq exits non-zero"
fi

[ "$fails" -eq 0 ]
