#!/usr/bin/env bash
# Checks patch-root-jail.sh against synthetic Codex PreToolUse inputs.
# Run from anywhere in the repo: bash .codex/hooks/patch-root-jail.test.sh

# Runs the guard through the hooks.json command with sh -c, as Codex does, so the wiring is checked too.
hook_cmd=$(jq -r '.hooks.PreToolUse[].hooks[].command | select(contains("/patch-root-jail.sh"))' "$(dirname "$0")/../hooks.json")
root=$(realpath -m -- "$(dirname "$0")/../..")
fails=0

# ROOT in a case stands for the repo root.
while IFS= read -r line; do
  want=${line%% *}
  json=${line#* }
  json=${json//ROOT/$root}
  if [ -n "$(printf '%s' "$json" | /bin/sh -c "$hook_cmd" 2>/dev/null)" ]; then got=DENY; else got=ALLOW; fi
  if [ "$got" = "$want" ]; then
    echo "ok    $want  $json"
  else
    echo "FAIL  want $want, got $got  $json"
    fails=$((fails + 1))
  fi
done <<'CASES'
DENY {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Add File: /etc/x.conf\n+x\n*** End Patch"}}
DENY {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: ../outside.txt\n@@\n-a\n+b\n*** End Patch"}}
DENY {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Delete File: docs/../../outside.txt\n*** End Patch"}}
DENY {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: docs/a.md\n*** Move to: /tmp/a.md\n@@\n-a\n+b\n*** End Patch"}}
DENY {"cwd":"/tmp","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Add File: a.txt\n+x\n*** End Patch"}}
DENY {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Add File: docs/a.md\n+x\n  *** Add File: /etc/y\n+y\n*** End Patch"}}
DENY {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** End Patch"}}
ALLOW {"cwd":"ROOT","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: docs/a.md\n@@\n-a\n+b\n*** End Patch"}}
ALLOW {"cwd":"ROOT/docs","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Update File: ../README.md\n*** Move to: ../README2.md\n@@\n-a\n+b\n*** End Patch"}}
ALLOW {"cwd":"/tmp","tool_name":"apply_patch","tool_input":{"command":"*** Begin Patch\n*** Delete File: ROOT/old.txt\n*** End Patch"}}
CASES

# A missing cwd must exit non-zero, so onFailure "block" in hooks.json denies the call.
if printf '{"tool_input":{"command":"*** Begin Patch\\n*** Add File: a\\n+x\\n*** End Patch"}}' | /bin/bash "$(dirname "$0")/patch-root-jail.sh" 2>/dev/null; then
  echo "FAIL  missing cwd exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing cwd exits non-zero"
fi

# A missing jq must exit non-zero, for the same reason.
if printf '{}' | PATH=/nonexistent /bin/bash "$(dirname "$0")/patch-root-jail.sh" 2>/dev/null; then
  echo "FAIL  missing jq exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing jq exits non-zero"
fi

[ "$fails" -eq 0 ]
