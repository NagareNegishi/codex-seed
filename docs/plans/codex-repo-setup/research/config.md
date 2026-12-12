# Codex config and instruction files

Research for `docs/plans/codex-repo-setup.md`, section 3, "Codex verifies in the new repo" rows: config keys and instruction files beyond what `login.md`, `install.md`, `skills.md` and `firewall-domains.md` already cover. Checked 2026-12-13 against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`) and the official Codex docs. Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

Already covered elsewhere: `CODEX_HOME` and `cli_auth_credentials_store` (`login.md`); `trust_level`, `check_for_update_on_startup` (`install.md`); `.agents/skills/`, `agents/openai.yaml` (`skills.md`); `web_search` and the network off-switches (`firewall-domains.md`).

Claude equivalent: `none` until checked.

## Config files

| Item | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `<repo>/.codex/config.toml` | verified | Project-scoped settings | "Project config files: `.codex/config.toml`" (https://learn.chatgpt.com/docs/config-file/config-basic) | Trusted projects only; loaded from project root to cwd, closest wins | none |
| `$CODEX_HOME/<name>.config.toml` | verified | Profile overrides, picked with `--profile <name>` | "Profile files selected with `--profile profile-name`" (same page) | Above user config, below project config | none |
| `requirements.toml` | verified | Organisation constraints on user and project settings | "your organization may also enforce constraints via `requirements.toml`" (same page) | Managed deployments; fields include `allowed_approval_policies`, `allowed_sandbox_modes`, `allowed_permission_profiles` (`codex-rs/config/src/config_requirements.rs:1270-1273`) | none |

## Instruction files

| Item | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `AGENTS.md` | verified | User and repo instructions | "Project-level documentation is primarily stored in files named `AGENTS.md`." (`codex-rs/core/src/agents_md.rs:3`) | Global file under `$CODEX_HOME`; project files collected root to cwd; skipped for an untrusted project or a zero budget (`agents_md.rs:7-18`, `:74`) | none |
| `AGENTS.override.md` | verified | Wins over `AGENTS.md` in the same directory | "Preferred local override for AGENTS.md instructions." (`codex-rs/core/src/agents_md.rs:50`) | Search order `agents_md.rs:391-395`; global `codex-rs/codex-home/src/instructions/mod.rs:43` | none |
| `project_doc_fallback_filenames = ["<file>"]` | verified | Extra instruction filenames to try when `AGENTS.md` is missing | "Ordered list of fallback filenames to look for when AGENTS.md is missing." (`codex-rs/config/src/config_toml.rs:350`) | Empty by default; filenames only, no paths (`:86-87`) | none |
| `project_doc_max_bytes = <n>` | verified | Byte budget for project instruction text | "Maximum total bytes of project instruction content across all selected environments." (`codex-rs/config/src/config_toml.rs:346`) | Default `32 * 1024` (`:76`); `0` skips loading (`codex-rs/core/src/agents_md.rs:74`) | none |

## Model

| Item | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `model = "<id>"` | verified | Default model | "Optional override of model selection." (`codex-rs/config/src/config_toml.rs:178`) | Model must be available | none |
| `model_reasoning_effort = "<effort>"` | verified | Default reasoning effort | `model_reasoning_effort = "medium"` (https://learn.chatgpt.com/docs/config-file/config-basic) | Model support | none |

## Sandbox and permissions

| Item | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `sandbox_mode = "<mode>"` | verified | Local sandbox mode | "Sandbox mode to use." (`codex-rs/config/src/config_toml.rs:234`) | Managed requirements | none |
| `[sandbox_workspace_write]` `writable_roots`, `network_access` | verified | Extra write roots and network access under `workspace-write` | "Sandbox configuration to apply if `sandbox` is `WorkspaceWrite`." (`codex-rs/config/src/config_toml.rs:244`) | Defaults: empty list, `false` (`codex-rs/config/src/types.rs:1347-1353`) | none |
| `[permissions.<name>]` | verified | Named filesystem and network permission profile | "Create a named profile under `[permissions.<name>]`" (https://learn.chatgpt.com/docs/permissions) | Domain rules need the network proxy | none |
| `default_permissions = "<profile-id>"` | verified | Profile applied at launch | "Default permissions profile to apply." (`codex-rs/config/src/config_toml.rs:247`) | Built-ins `:read-only`, `:workspace`, `:danger-full-access` (`:247-254`) | none |
| `approvals_reviewer = "user"\|"auto_review"` | verified | Who reviews approval requests | "Configures who approval requests are routed to for review" (`codex-rs/config/src/config_toml.rs:208`) | Managed policy | none |
| `rules/*.rules` with `prefix_rule(pattern=[...], decision="prompt")` | verified | Policy decision for a command prefix | `~/.codex/rules/default.rules` with a `prefix_rule` example (https://learn.chatgpt.com/docs/agent-configuration/rules) | Read beside active config layers; project rules need a trusted layer (`codex-rs/core/src/exec_policy.rs:762-770`) | none |
| `[shell_environment_policy]`, `[shell_environment_policy.filters]` | verified | Environment variables passed to spawned commands | "Policy for building the `env` when spawning a process via shell-like tools." (`codex-rs/config/src/shell_environment_policy.rs:12`) | Keyed filter table is the canonical form (`:28-35`) | none |

## Hooks

| Item | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `hooks.json` | verified | Lifecycle hooks beside a config layer | "Codex discovers hooks next to active config layers" (https://learn.chatgpt.com/docs/hooks) | `features.hooks` defaults to `true` (`codex-rs/features/src/lib.rs:1712-1715`); project and non-managed hooks need trust (see `/hooks` in `cli-surface.md`) | none |
| `[[hooks.<Event>]]`, `[[hooks.<Event>.hooks]]` | verified | The same hooks inline in TOML, for events such as `PreToolUse`, `PostToolUse`, `Stop` | `[[hooks.PreToolUse.hooks]]` example (https://learn.chatgpt.com/docs/hooks) | Both forms in one layer are merged with a warning | none |

## MCP and subagents

| Item | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `[mcp_servers.<name>]` | verified | Declares an MCP server | "Definition for MCP servers that Codex can reach out to for tool calls." (`codex-rs/config/src/config_toml.rs:306`) | Stdio or streamable HTTP (https://learn.chatgpt.com/docs/extend/mcp?surface=cli) | none |
| `[agents.<role>]` with `description`, `config_file` | verified | Named subagent role backed by a TOML file | "User-defined role declarations keyed by role name." (`codex-rs/config/src/config_toml.rs:828`, example `:832-835`) | Subagent tools on and role selection exposed | none |
| `agents.max_concurrent_threads_per_session = <n>` | verified | Cap on concurrent subagent threads | "Maximum number of spawned agent threads that can be open concurrently per session." (`codex-rs/config/src/config_toml.rs:810`) | Minimum 1; `max_threads` is an alias (`:811-814`) | none |
