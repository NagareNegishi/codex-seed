#!/usr/bin/env bash
# Codex PreToolUse hook (matcher: Bash): git guard.
# Denies git commands that change branches, history, remotes or the index in bulk,
# and any git commit the commit prompt rule in .codex/rules/default.rules cannot see.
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

# Sets unquoted to the command with every quoted character replaced by q, keeping the
# $ and backticks a double-quoted string still expands, and quoted to the quoted text.
# An unclosed quote leaves a trailing ' or " in unquoted.
split_quotes() {
  local s=$1 q="" c i
  unquoted="" quoted=""
  for ((i = 0; i < ${#s}; i++)); do
    c=${s:i:1}
    if [ "$q" = "'" ]; then
      if [ "$c" = "'" ]; then q=""; else unquoted+=q; quoted+=$c; fi
    elif [ "$q" = '"' ]; then
      if [ "$c" = '"' ]; then
        q=""
      elif [ "$c" = '$' ] || [ "$c" = '`' ]; then
        unquoted+=$c
      else
        [ "$c" = '\' ] && i=$((i + 1)) && c=${s:i:1}
        unquoted+=q
        quoted+=$c
      fi
    elif [ "$c" = "'" ] || [ "$c" = '"' ]; then
      q=$c
      quoted+=' '
    else
      unquoted+=$c
    fi
  done
  unquoted+=$q
}

# Prints why a git commit in the command would escape the commit prompt rule in
# .codex/rules/default.rules, or nothing. That rule matches only commands that start
# with git commit, in a script Codex can split into plain commands.
# Research: docs/plans/codex-repo-setup/research/rules-and-patch-paths.md.
judge_commit() {
  local unquoted quoted seg
  split_quotes "$1"
  if ! printf '%s' "$unquoted" | grep -qE "${git}commit([[:space:]]|$)"; then
    if printf '%s' "$quoted" | grep -qE "${git}commit([[:space:]]|$)" \
      && printf '%s' "$unquoted" | grep -qE '(^|[^[:alnum:]_-])(bash|sh|zsh|dash|ksh|eval)([[:space:]]|$)'; then
      echo "a git commit inside a nested shell"
    fi
    return
  fi
  # Codex leaves a script unsplit when it holds any of these outside single quotes.
  # An unquoted line break also counts, since only quoted ones were seen to split.
  if printf '%s' "$unquoted" | grep -qE "[\$\`<>(){}*?~^#'\"\\\\]|\[|\]|(^|[^&])&([^&]|$)" \
    || [ "$(printf '%s' "$unquoted" | wc -l)" -gt 0 ]; then
    echo "a git commit in a script Codex cannot split into plain commands"
    return
  fi
  while IFS= read -r seg; do
    seg=$(printf '%s' "$seg" | sed -E 's/^[[:space:]]+//')
    if printf '%s' "$seg" | grep -qE '^[[:alpha:]_][[:alnum:]_]*='; then
      echo "a git commit in a script that sets a variable before a command"
      return
    fi
    if printf '%s' "$seg" | grep -qE "${git}commit([[:space:]]|$)" \
      && ! printf '%s' "$seg" | grep -qE '^([^[:space:]]*/)?git[[:space:]]+commit([[:space:]]|$)'; then
      echo "a git commit that does not start its command, or has options before commit"
      return
    fi
  done <<EOF
$(printf '%s' "$unquoted" | sed -E 's/(&&|\|\||;|\|)/\n/g')
EOF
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

[ -z "$reason" ] && reason=$(judge_commit "$cmd")

if [ -n "$reason" ]; then
  jq -n --arg r "$reason" --arg a "$allowed_fetch" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:("Git policy: branch, history, remote and bulk-index commands are blocked; the only fetch allowed is the exact `" + $a + "`. Blocked: " + $r + ". Stage files by name with git add <path>. Commit with a plain git commit -m \"...\" at the start of its command, so the commit prompt applies. If the words are message or file text rather than a command, reword them. For anything else, ask the user.")}}'
fi
