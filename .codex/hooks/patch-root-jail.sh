#!/usr/bin/env bash
# Codex PreToolUse hook (matcher: apply_patch): repo-root jail.
# Denies a patch that would add, change, delete or move a file outside the repo root.
# Codex port of .claude/hooks/repo-root-jail.sh, without its scratchpad exception.
#
# Fails closed: hooks.json sets onFailure "block", and a missing jq or cwd exits 1.
# A patch with no path header it can read is denied, not passed.
# Deny JSON on exit 0 blocks the call; silent exit 0 lets it run.
# Research: docs/plans/codex-repo-setup/research/rules-and-patch-paths.md.

if ! command -v jq >/dev/null 2>&1; then
  echo "patch-root-jail: jq not found, cannot inspect the patch - failing closed." >&2
  exit 1
fi

payload=$(cat)
patch=$(printf '%s' "$payload" | jq -r '.tool_input.command // ""')
# Codex resolves relative patch paths against this cwd, which can differ from the
# directory the hook process runs in.
cwd=$(printf '%s' "$payload" | jq -r '.cwd // ""')
if [ -z "$cwd" ]; then
  echo "patch-root-jail: no cwd in the hook input, cannot resolve patch paths - failing closed." >&2
  exit 1
fi

# Taken from this script's location, so a patch cwd outside the repo cannot move it.
root=$(realpath -m -- "$(dirname "$0")/../..")

# Prints each file path named in a patch header, one per line.
patch_paths() {
  printf '%s\n' "$1" | sed -n -E 's/^[[:space:]]*\*\*\* (Add File|Update File|Delete File|Move to):[[:space:]]*//p' | sed -E 's/[[:space:]]+$//'
}

paths=$(patch_paths "$patch")

reason=""
if [ -z "$paths" ]; then
  reason="no file path header found in the patch"
else
  while IFS= read -r p; do
    case "$p" in
      /*) abs=$(realpath -m -- "$p") ;;
      *) abs=$(realpath -m -- "$cwd/$p") ;;
    esac
    if [ "$abs" != "$root" ] && [ "${abs#"$root"/}" = "$abs" ]; then
      reason="'$p' resolves to $abs, outside $root"
      break
    fi
  done <<EOF
$paths
EOF
fi

if [ -n "$reason" ]; then
  jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:("Repo-root jail: patches may only touch files inside the repo. Blocked: " + $r + ". If a file outside the repo needs to change, ask the user. See AGENTS.md (Non-negotiable rules).")}}'
fi
