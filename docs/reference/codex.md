# Codex

How the Codex CLI is set up in this dev container. Decisions and dates:
`docs/plans/codex-repo-setup.md`, section 3.

## Setup in this container

- Install: `npm install -g @openai/codex` in `postCreateCommand` (`codex-install`).
  Not pinned. Rebuild the container to update. Source:
  `docs/plans/codex-repo-setup/research/install.md`.
- Home: `CODEX_HOME=/home/vscode/.codex`, on the `codex-credentials` volume shared
  by every project. The Dockerfile creates the directory owned by `vscode`, so a
  new volume is writable by the CLI. Sources: `research/login.md`,
  `research/volume-ownership.md`.
- Config: `.devcontainer/codex-config.sh` writes the global settings to
  `config.toml` once per volume (update check, analytics, plugin sync, ChatGPT
  apps and feedback upload off; skill descriptions on) and appends each repo's
  trust entry. Sources: `research/install.md`, `research/firewall-domains.md`,
  `research/skills.md`.
- Firewall: `chatgpt.com` (model requests) and `auth.openai.com` (sign-in, token
  refresh). Source: `research/firewall-domains.md`.
- Sign-in: run `codex login` in WSL on the host, copy `~/.codex/auth.json` into
  the `codex-credentials` volume, chown it to 1000:1000, then remove the CLI and
  `~/.codex` from WSL without `codex logout`. Steps:
  `docs/reference/codex-wsl-credential-extraction.md`. Source: `research/login.md`.

## Sandbox

- Codex constrains commands with its own sandbox. On Linux that is `bwrap` plus
  `seccomp`, and filesystem-restricted execution requires `bwrap`.
- The sandbox needs unprivileged user and mount namespaces plus `seccomp`; the
  bundled `bwrap` is not setuid. Docker's default seccomp profile blocks its
  `clone`, `mount` and `pivot_root` calls, so it does not start in this container
  as configured. Allowing them loosens the whole container. Source:
  `docs/plans/codex-repo-setup/research/sandbox.md`.
- Without its sandbox (`--sandbox danger-full-access`), Codex can read and write
  everything in the container, including `.claude/` and credentials. Claude's
  permissions and hooks do not bind it.
- Codex rules are experimental and apply only to commands outside the sandbox.
  They do not replace it.

### Sources (checked 2026-12-08)

- https://learn.chatgpt.com/docs/agent-approvals-security.md: "Linux uses `bwrap`
  plus `seccomp` by default." and "the sandbox may not work if the host or
  container configuration blocks the namespace, setuid `bwrap`, or `seccomp`
  operations that Codex needs."
- https://github.com/openai/codex/blob/main/codex-rs/linux-sandbox/README.md:
  "Filesystem-restricted execution requires bubblewrap."
- https://learn.chatgpt.com/docs/agent-configuration/rules.md: rules are
  experimental and apply to commands "outside the sandbox". They do not replace it.
