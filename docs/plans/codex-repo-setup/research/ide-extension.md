# Codex VS Code extension and the container setup

Research for `docs/plans/codex-repo-setup.md`, section 3: does the Codex VS Code extension `openai.chatgpt` follow the setup the dev container applies to the Codex CLI (`CODEX_HOME`, `config.toml`, sign-in, repo instruction files, firewall)? Checked 2026-12-13, through the browser relay, against extension release `26.51209.41427` (bundles Codex `0.177.4`), tag `rust-v0.177.4` and the official Codex docs.

Sources:

- VSIX: the Linux x64 package, https://marketplace.visualstudio.com/_apis/public/gallery/publishers/openai/vsextensions/chatgpt/26.51209.41427/vspackage?targetPlatform=linux-x64. Paths are inside the package.
- Codex source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.4.

## Where it runs

- Workspace extension: in a Dev Container it runs inside the container, and the extension host spawns the bundled Codex. Sources: VSIX `extension.vsixmanifest:15` (`<Property Id="Microsoft.VisualStudio.Code.ExtensionKind" Value="workspace" />`); VSIX `extension/out/extension.js:1289` (`c=(0,k1.spawn)(s,r,{stdio:["pipe","pipe","pipe"],env:u})`).

## Home, config and sign-in

- `CODEX_HOME`: the extension passes its environment to the bundled Codex (`let u={...process.env,...o,PATH:l,RUST_LOG:"warn",CODEX_INTERNAL_ORIGINATOR_OVERRIDE:vP}`), and Codex reads `CODEX_HOME` (`let codex_home_env = std::env::var("CODEX_HOME")`). Sources: VSIX `extension/out/extension.js:1289`; `codex-rs/utils/home-dir/src/lib.rs:9-17`.
- `$CODEX_HOME/config.toml` is the user config layer. Source: `codex-rs/config/src/loader/mod.rs:163-175`, `:333-345`.
- Keys written by `.devcontainer/codex-config.sh`, each read and honoured:

  | Key | Source |
  |---|---|
  | `analytics.enabled` | `codex-rs/core/src/config/mod.rs:5088`; the extension also checks it: `analyticsEnabled:f.get().then(Z=>Z.analytics?.enabled!==!1)` (VSIX `extension/out/extension.js:1704`) |
  | `features.plugins` | `codex-rs/features/src/lib.rs:2115-2120`; `codex-rs/app-server/src/request_processors/plugins.rs:1543-1549` |
  | `features.apps` | `codex-rs/features/src/lib.rs:1935-1940`; `codex-rs/ext/mcp/src/lib.rs:41-46` |
  | `feedback.enabled` | `codex-rs/core/src/config/mod.rs:5089-5093`; `codex-rs/app-server/src/request_processors/feedback_processor.rs:56-64` ("sending feedback is disabled by configuration") |
  | `features.omit_skill_descriptions` | `codex-rs/features/src/lib.rs:2337-2342`; `codex-rs/app-server/src/extensions.rs:148-150` |
  | `projects.<path>.trust_level` | `codex-rs/config/src/loader/mod.rs:1154-1166`; https://learn.chatgpt.com/docs/config-file/config-reference |

- Sign-in: the default store `File` is "Persist credentials in CODEX_HOME/auth.json." Sources: `codex-rs/config/src/types.rs:151-157`; `codex-rs/login/src/auth/storage.rs:167-169`, `:264-271`.

## Repo files

| Item | Loaded | Source |
|---|---|---|
| `AGENTS.md` | Yes, project root down to the working directory | `codex-rs/core/src/agents_md.rs:15-17` |
| `.agents/skills/` | Yes | `codex-rs/ext/skills/src/host_roots.rs:28-29`, `:233-248` |
| `.codex/config.toml` | Trusted project only: "loaded but disabled when untrusted" | `codex-rs/config/src/loader/mod.rs:172-174` |
| `.codex/rules/*.rules` | Trusted project only | https://learn.chatgpt.com/docs/agent-configuration/rules |
| `.codex/hooks.json` | Trusted project only; each hook also needs trust: "Non-managed hooks must be reviewed and trusted before they run." | `codex-rs/hooks/src/engine/discovery.rs:393-403`; https://learn.chatgpt.com/docs/hooks |

## Hosts the extension itself contacts

Beyond `chatgpt.com` and `auth.openai.com`. None of these is on the container's allowlist (`.devcontainer/project-firewall.sh:76-80`).

| Host | Off setting | Source |
|---|---|---|
| `chat.openai.com` (telemetry, `https://chat.openai.com/ces/v1/telemetry/intake`) | `analytics.enabled = false` | VSIX `extension/out/extension.js:754-755`, `:1704` |
| `o33249.ingest.us.sentry.io` (exception reports) | None found | VSIX `extension/out/extension.js:241`, `:1664` |
| `ab.chatgpt.com` (`api:"https://ab.chatgpt.com/v1"`) | `analytics.enabled = false` turns off logging and the SDK exception request; no setting found that stops all requests | VSIX `extension/webview/assets/async/52605.f7d12f4282.js:38`; `extension/webview/assets/async/545142.955cb5325e.js:147` |
| Any host a link points to (website previews: `websitePreviews:new ON(fetch)`) | None found | VSIX `extension/out/extension.js:273`, `:1702` |

Searched for off settings and a complete host list: VSIX `extension/package.json`, `extension/out/extension.js`, `extension/webview/index.html`, webview chunks `52605.f7d12f4282.js`, `545142.955cb5325e.js`, `710223.90bc32754d.js`, `975069.7bbae2d3df.js`; https://learn.chatgpt.com/docs/developer-settings?surface=ide; https://learn.chatgpt.com/docs/config-file/config-reference.
