# Codex CLI install

Research for `docs/plans/codex-repo-setup.md`, section 3: how the Codex CLI installs in the container and what blocks a first run. Checked 2026-12-12 against Codex CLI `0.177.3`.

## Install methods (Linux)

- The CLI guide lists three methods: `curl -fsSL https://chatgpt.com/codex/install.sh | sh`, `npm install -g @openai/codex`, `brew install --cask codex`. The standalone installer comes first, labelled macOS/Linux. Npm and Homebrew are listed as alternatives, with no preference stated between them. Source: https://learn.chatgpt.com/docs/codex/cli.md ("Choose one of these install methods:")
- The npm package requires Node.js 16 or newer: `"node": ">=16"`. Source: `package/package.json` in https://registry.npmjs.org/@openai/codex/-/codex-0.177.3.tgz
- The standalone installer needs no Node.js. It installs the native binary.

## Hosts contacted during install

- npm: only `registry.npmjs.org`. The native binary comes inside an optional platform package (`"@openai/codex-linux-x64": "npm:@openai/codex@0.177.3-linux-x64"`). The x64 and arm64 platform packages declare no install scripts. The launcher finds the binary locally (`require.resolve(`${platformPackage}/package.json`)`). Source: the `0.177.3` tarballs on registry.npmjs.org.
- Standalone, normal path: `chatgpt.com` returns 302 to `https://releases.openai.com/codex/install.sh`. The script then gets release metadata, checksums and the archive from `releases.openai.com`. Source: https://releases.openai.com/codex/install.sh (`metadata_url="$RELEASES_BASE_URL/channels/latest"`)
- Standalone, fallback: `api.github.com`, `github.com`, `release-assets.githubusercontent.com`. Source: same script (`metadata_url="https://api.github.com/repos/openai/codex/releases/latest"`). The GitHub asset URL returns 302 to `release-assets.githubusercontent.com`.
- Standalone install location: a symlink at `~/.local/bin/codex` (`BIN_DIR="${CODEX_INSTALL_DIR:-$HOME/.local/bin}"`). The binary itself lives under `${CODEX_HOME:-$HOME/.codex}/packages/standalone/`. Source: same script.
- Standalone unattended install: `CODEX_NON_INTERACTIVE=1` skips installer prompts ("Start Codex now?"). Source: same script.

## First run

- Sign-in: with no valid credentials, interactive `codex` opens sign-in. "The first time you run Codex, choose Sign in with ChatGPT or another available sign-in method." Source: https://learn.chatgpt.com/docs/codex/cli
- Headless sign-in options: `printenv OPENAI_API_KEY | codex login --with-api-key`, `codex login --device-auth`, or "Copy `~/.codex/auth.json` to `~/.codex/auth.json` on the headless machine." Source: https://learn.chatgpt.com/docs/auth.md
- Folder trust: startup can pause at "Trust this folder?". To pre-answer, put this in `~/.codex/config.toml`: `[projects."/absolute/path/to/repo"]` with `trust_level = "trusted"`. Use the repo root. Sources: https://learn.chatgpt.com/docs/config-file/config-reference (`projects.<path>.trust_level`); `codex-rs/tui/src/onboarding/trust_directory.rs` and `directory_trust.rs` at tag `rust-v0.177.3`.
- Update check: the first check runs in the background. A later startup can pause at an update prompt. `check_for_update_on_startup = false` in `~/.codex/config.toml` turns the check off: "Check for Codex updates on startup (set to false only when updates are centrally managed)." Sources: https://learn.chatgpt.com/docs/config-file/config-reference.md; `codex-rs/tui/src/updates.rs` and `update_prompt.rs` at tag `rust-v0.177.3`.
