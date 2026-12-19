# Codex CLI runtime hosts

Research for `docs/plans/codex-repo-setup.md`, section 3: which hosts the Codex CLI reaches at runtime, and which settings turn each one off. Checked 2026-12-12 against tag `rust-v0.177.3`. Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

## Model requests

- ChatGPT sign-in: `https://chatgpt.com/backend-api/codex/responses`. Source: `codex-rs/model-provider-info/src/lib.rs:88,492-505` (`"https://chatgpt.com/backend-api/codex"`, selected for `AuthMode::Chatgpt`).
- API key: `https://api.openai.com/v1/responses`. Source: `codex-rs/model-provider-info/src/lib.rs:492-510`.
- Streaming can use WebSocket: "Codex | wss://chatgpt.com/ | Codex model sampling and streaming", TCP 443. Source: https://help.openai.com/en/articles/9247338-network-recommendations-for-chatgpt-errors-on-web-and-apps

## Sign-in and refresh

- `codex login` exchanges credentials at `https://auth.openai.com/oauth/token`. The browser starts at `/oauth/authorize` and returns to a callback on `127.0.0.1`. Source: `codex-rs/login/src/server.rs:78,197,609,722`.
- `codex login --device-auth`: the container calls `auth.openai.com` (`/api/accounts/deviceauth/usercode`, `/api/accounts/deviceauth/token`, `/oauth/token`). Approval happens on another machine at `https://auth.openai.com/codex/device`. Source: `codex-rs/login/src/device_code_auth.rs:165-175,182-215`.
- `codex login --with-api-key`: no remote host. The key is read from stdin and stored locally. Source: `codex-rs/cli/src/main.rs:1779-1781`.
- Token refresh of ChatGPT credentials in `~/.codex/auth.json`: `https://auth.openai.com/oauth/token` (`const REFRESH_TOKEN_URL`). API-key credentials have no refresh. Source: `codex-rs/login/src/auth/manager.rs:254,1144,1945-1950`.

## Other traffic and its off switch

| Traffic | Host | Default | Off switch (`~/.codex/config.toml`) | Source |
|---|---|---|---|---|
| Model catalog | `chatgpt.com/backend-api/codex/models` (both sign-in modes) | on | `features.api_key_model_discovery = false` (API key); `model_catalog_json = <local file>` (either mode) | `codex-rs/model-provider/src/models_endpoint.rs:229-240`; `codex-rs/features/src/lib.rs:1778-1781` |
| Analytics events | `chatgpt.com` | on | `analytics.enabled = false` | `codex-rs/analytics/src/client.rs:184-188,400-406`; https://learn.chatgpt.com/docs/config-file/config-advanced.md |
| Metrics exporter | `ab.chatgpt.com` | on | `analytics.enabled = false` | `codex-rs/otel/src/config.rs:12`; same doc |
| Statsig feature gates | `ab.chatgpt.com`, `chatgpt.com` | off | `features.statsig_gates = false` | `codex-rs/features/src/lib.rs:1260-1265` |
| Startup announcement tip | `raw.githubusercontent.com` | on, 2 s timeout | none documented | `codex-rs/tui/src/tooltips.rs:16-17,258-266` |
| Curated plugin sync | `github.com`, `api.github.com` -> `codeload.github.com`, `chatgpt.com` -> `files.openai.com` | on | `features.plugins = false` | `codex-rs/core-plugins/src/startup_sync.rs:23-30,118-155,785-827` |
| ChatGPT apps MCP | `chatgpt.com/backend-api/ps/mcp` | on | `features.apps = false` | `codex-rs/codex-mcp/src/mcp/mod.rs:410-411,471-474,700-707`; `codex-rs/features/src/lib.rs:1936-1939` |
| Web search | none (sent with the model request) | on (cached) | `web_search = "disabled"` | https://learn.chatgpt.com/docs/web-search.md; `codex-rs/core/src/tools/hosted_spec.rs:14-33` |
| Feedback upload | `o33249.ingest.us.sentry.io` | on explicit use | `feedback.enabled = false` | `codex-rs/feedback/src/lib.rs:64-65` |
| Update check | (off in this setup) | on | `check_for_update_on_startup = false` | `codex-rs/tui/src/updates.rs:27-30` |

## Official allowlist

- OpenAI publishes no complete hostname list for the CLI. The Help Center page above has only the `wss://chatgpt.com/` Codex entry.
