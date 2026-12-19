# Codex CLI login and credential volume

Research for `docs/plans/codex-repo-setup.md`, section 3: where Codex keeps its login, how to persist it in a volume, and how to sign in with no browser in the container. Checked 2026-12-12 against tag `rust-v0.177.3`. Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

## Home directory

- `CODEX_HOME` sets the CLI home and defaults to `~/.codex`. "If `CODEX_HOME` is set, the value must exist and be a directory." Source: `codex-rs/utils/home-dir/src/lib.rs:5-10`.
- `config.toml` and `auth.json` live in `CODEX_HOME`. Sources: `codex-rs/config/src/loader/local.rs:122`; `codex-rs/login/src/auth/storage.rs:167-169`.

## Credential store

- Key: `cli_auth_credentials_store`. Values: `file` (default), `keyring` (fails if no keyring is available), `auto` (keyring, falling back to file), `ephemeral` (memory only). Source: `codex-rs/config/src/types.rs:151-163`.
- To force file storage, set `cli_auth_credentials_store = "file"` at the top level of `config.toml`.

## Sign-in without a browser in the container

- Copying a login is documented: `docker cp ~/.codex/auth.json MY_CONTAINER:"$CONTAINER_HOME/.codex/auth.json"`. Source: https://learn.chatgpt.com/docs/auth.md#login-on-headless-devices
- The file isn't tied to a machine, path or Unix user. It keeps the ChatGPT user and workspace identity. Sources: `codex-rs/login/src/auth/storage.rs:245-255`; `codex-rs/login/src/token_data.rs:50-53`.
- `codex login --device-auth` requires device-code login to be enabled: "ChatGPT security settings (personal account) or ChatGPT workspace permissions (workspace admin)." The one-time code is entered in a browser on another device. Source: same auth page.

## Browser sign-in from WSL2

Checked 2026-12-12.

- Codex's browser sign-in waits on a local callback server, "default `localhost:1455`". Source: https://learn.chatgpt.com/docs/auth.md
- The redirect targets IPv4 loopback: `let redirect_uri = format!("http://127.0.0.1:{actual_port}/auth/callback");`. Source: `codex-rs/login/src/server.rs` on `main`.
- WSL2 `localhostForwarding` defaults to `true`: "ports bound to wildcard or localhost in the WSL 2 VM should be connectable from the host via `localhost:port`." Source: https://learn.microsoft.com/en-us/windows/wsl/wsl-config (updated 2026-10-16).
- In the default NAT mode, "you can access it from a Windows app (like your Edge or Chrome internet browser) using `localhost`". Source: https://learn.microsoft.com/en-us/windows/wsl/networking#accessing-linux-networking-apps-from-windows-localhost (updated 2025-08-06).

## Refresh and invalidation

- The CLI refreshes the token on its own and writes the result back to `auth.json`, replacing the file by rename. The volume must therefore be writable by the CLI user. Sources: `codex-rs/login/src/auth/manager.rs:245-246,1834-1841`; `codex-rs/login/src/auth/storage.rs:274-292`.
- "Do not share the same file across concurrent jobs or multiple machines." Source: https://learn.chatgpt.com/docs/auth/ci-cd-auth.md#operational-guardrails
- The CLI recognizes expired, reused and invalidated refresh tokens (`"refresh_token_reused"`). Source: `codex-rs/login/src/auth/manager.rs:1902-1911`.
- `codex login status` reports the login state ("Show login status."). Source: `codex-rs/cli/src/main.rs:560`.
- `codex logout`, and any new login started in a home that already has credentials, revokes the stored credential. Source: `codex-rs/cli/src/login.rs:130-159,462-469,741-746`.

## Other data in `CODEX_HOME`

A volume on the whole directory also shares, across every project that mounts it:

- Session transcripts: `sessions/`, `archived_sessions/`, `session_index.jsonl`. Source: `codex-rs/rollout/src/lib.rs:88-89`.
- Prompt history: `history.jsonl`, global to the home. `history.persistence = "none"` stops new entries. Source: `codex-rs/message-history/src/lib.rs:1-8,85-86`.
- SQLite state and logs (`state_5.sqlite`, `logs_2.sqlite`, others), `log/codex-login.log`. Sources: `codex-rs/state/src/sqlite.rs:50-55`; `codex-rs/cli/src/login.rs:64,89`.
- Caches and metadata: `models_cache.json`, `shell_snapshots/`, `installation_id`, `auth.lock`. Sources: `codex-rs/models-manager/src/manager.rs:46`; `codex-rs/core/src/shell_snapshot.rs:121`; `codex-rs/runtime-agent-instance/src/installation_id.rs:17-19`.
