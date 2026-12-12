#!/bin/bash
# Writes Codex CLI settings to $CODEX_HOME/config.toml on container create.
# The file lives on the shared codex-credentials volume: global settings are
# written once, by the first project created; every project appends its own
# trust entry. Settings and sources: docs/plans/codex-repo-setup.md, section 3.
# Usage: codex-config.sh <repo root>

set -euo pipefail

repo_root="$1"
config="$CODEX_HOME/config.toml"

if [ ! -f "$config" ]; then
    # Top-level keys must precede any [table], so they go in first.
    # The update check is off because a container rebuild updates Codex.
    # The next four stop traffic to analytics, plugin sync, ChatGPT apps and feedback upload.
    # The last puts skill descriptions in the catalog, so skills match on them, not only on names.
    cat > "$config" <<'EOF'
check_for_update_on_startup = false
analytics.enabled = false
features.plugins = false
features.apps = false
feedback.enabled = false
features.omit_skill_descriptions = false
EOF
fi

# Pre-answers the "Trust this folder?" prompt for this repo
header="[projects.\"$repo_root\"]"
if ! grep -qxF "$header" "$config"; then
    printf '\n%s\ntrust_level = "trusted"\n' "$header" >> "$config"
fi
