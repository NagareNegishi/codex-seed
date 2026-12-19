# New Machine Setup Guide

Prerequisites: VS Code, Docker, Git, Dev Containers extension.

## 1. Fix Git Line Endings

Windows git often defaults to `core.autocrlf=true` at the system level, which converts shell scripts to CRLF on checkout. This breaks any `.sh` file inside the Linux container — the shebang `#!/bin/bash\r` is interpreted as a missing interpreter, producing `unable to execute ... No such file or directory`.

```powershell
# Check current settings
git config --global core.autocrlf
git config --system core.autocrlf

# Set global to 'input' (converts CRLF→LF on commit, no conversion on checkout)
git config --global core.autocrlf input
```

After cloning the repo (or if already cloned), force re-checkout to restore LF endings:

```powershell
git checkout -- .devcontainer/project-firewall.sh
```

Verify the fix:

```powershell
(Get-Content .devcontainer/project-firewall.sh -Raw) -match "`r`n"
# Should return False
```

## 2. Sign in to Codex

The dev container mounts a Docker volume called `codex-credentials` at `/home/vscode/.codex`. Sign in once per machine with the Codex CLI in WSL, then copy `auth.json` into that volume: `docs/reference/codex-wsl-credential-extraction.md`.

## 3. Build the Dev Container

Open the project in VS Code, then `Ctrl+Shift+P` → **Dev Containers: Rebuild Container Without Cache**.
