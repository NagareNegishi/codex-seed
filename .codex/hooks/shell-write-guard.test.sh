#!/usr/bin/env bash
# Checks shell-write-guard.sh against synthetic Codex PreToolUse inputs.
# Run from anywhere in the repo: bash .codex/hooks/shell-write-guard.test.sh

# Runs the guard through the hooks.json command with sh -c, as Codex does, so the wiring is checked too.
hook_cmd=$(jq -r '.hooks.PreToolUse[] | select(.matcher == "^Bash$") | .hooks[0].command' "$(dirname "$0")/../hooks.json")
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
DENY {"tool_name":"Bash","tool_input":{"command":"sed -i 's/a/b/' f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"sed -Ei.bak 's/a/b/' f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"sed --in-place 's/a/b/' f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"perl -pi -e 's/a/b/' f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"awk -i inplace '{print}' f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"echo x | tee f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"echo x > f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"echo x >> f.txt 2>/dev/null"}}
DENY {"tool_name":"Bash","tool_input":{"command":"cat > f.txt <<'EOF'\nx\nEOF"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git restore f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"git -C . checkout HEAD -- f.txt"}}
DENY {"tool_name":"Bash","tool_input":{"command":"sed \\\n-i 's/a/b/' f.txt"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"sed -n 's/a/b/p' f.txt | grep -i x"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"perl -Mstrict -e 'print 1'"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"ls missing >/dev/null 2>&1"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"echo oops >&2"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git checkout main"}}
ALLOW {"tool_name":"Bash","tool_input":{"command":"git status"}}
CASES

# A missing jq must exit non-zero, so onFailure "block" in hooks.json denies the call.
if printf '{}' | PATH=/nonexistent /bin/bash "$(dirname "$0")/shell-write-guard.sh" 2>/dev/null; then
  echo "FAIL  missing jq exited 0"
  fails=$((fails + 1))
else
  echo "ok    missing jq exits non-zero"
fi

[ "$fails" -eq 0 ]
