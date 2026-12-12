# Codex tools

Research for `docs/plans/codex-repo-setup/skills-port.md`, group 4: the Codex equivalent of each Claude Code tool or variable named in the skills. Checked 2026-12-13 against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`). Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

## Web search and fetch (Claude: WebSearch, WebFetch)

- Default model path: one tool, `web.run`. `search_query` runs a search; `open` with a URL in `ref_id` reads a page. No separate fetch tool. Sources: `codex-rs/ext/web-search/src/tool.rs:48-67`; `codex-rs/ext/web-search/web_run_description.md:3-9` (`{"open": [{"ref_id": "turn0search0"}, {"ref_id": "https://www.openai.com", "lineno": 120}]}`).
- Hosted `web_search` tool on other configurations (`ToolSpec::WebSearch { .. } => "web_search",`). Sources: `codex-rs/tools/src/tool_spec.rs:63`; `codex-rs/core/src/tools/spec_plan.rs:1408-1415`.
- 0.177.3 default model: "GPT-6.3 Astra is now the default model in the bundled catalog." Source: https://github.com/openai/codex/releases/tag/rust-v0.177.3.

## Shell (Claude: Bash)

- `exec_command`, one `cmd` string per call, run through the shell with `-c` or `-lc`, so one call can hold a pipeline or `&&` chain. Sources: `codex-rs/core/src/tools/handlers/shell_spec.rs:20-93` ("Shell command to execute."); `codex-rs/core/src/shell.rs:22-32`.
- The default model's catalog entry sets `"tool_mode": "code_mode_only"`: the visible tool is `exec`, with `exec_command` and `apply_patch` reached through it. Sources: `codex-rs/models-manager/models.json:4-26`; `codex-rs/core/src/tools/spec_plan_tests.rs:1899-1926`.

## File edits (Claude: Edit, Write)

- `apply_patch` creates, updates and deletes files ("The `apply_patch` tool can be used to edit files."; grammar `*** Add File:`, `*** Update File:`, `*** Delete File:`). Sources: `codex-rs/core/src/tools/handlers/apply_patch_spec.rs:18-20`; `codex-rs/core/assets/tools/apply_patch.lark:1-8`.
- Review before writing depends on the approval policy. No setting forces a review of every change. With `workspace-write` and `on-request`, patches to writable workspace paths apply without a prompt (`Ok(SafetyCheck::AutoApprove)`). Source: `codex-rs/core/src/safety.rs:79-124`.
- Prompt text: "Would you like to make the following edits?", choices "Yes, proceed" or decline. Source: `codex-rs/tui/src/bottom_pane/approval_overlay.rs:321-324,1068-1084`.
- Prompt before every patch: project `trust_level = "untrusted"` in `~/.codex/config.toml` with no explicit `approval_policy` gives `AskForApproval::UnlessTrusted`, and the patch check returns `SafetyCheck::AskUser`. `approval_policy = "untrusted"` is retired. Sources: `codex-rs/core/src/config/mod.rs:4227-4253`; `codex-rs/core/src/safety.rs:79-87`; https://learn.chatgpt.com/docs/agent-approvals-security.md#migrate-from-the-retired-untrusted-approval-policy.

## Reading part of a file, listing files (Claude: Read with a limit, Glob)

- No dedicated read or glob tool; both go through `exec_command`. Source: `codex-rs/core/src/tools/spec_plan.rs:1366-1395`.
- First N lines: `head -n 50 <file>` (`let inner = "head -n 50 Cargo.toml";`, `codex-rs/shell-command/src/parse_command.rs:504-514`). File search: "When searching for text or files, prefer using `rg` or `rg --files` respectively" (`codex-rs/models-manager/prompt.md:264`).

## Project root (Claude: `$CLAUDE_PROJECT_DIR`)

- No project-root variable is injected; commands inherit the process environment (`create_env_from_vars(std::env::vars(), policy, thread_id)`). Source: `codex-rs/protocol/src/shell_environment.rs:74-81`.
- Working root: `codex -C <dir>` ("Tell the agent to use the specified directory as its working root."); per command, `workdir` ("Defaults to the turn cwd."). Sources: `codex-rs/utils/cli/src/shared_options.rs:70-72`; `codex-rs/core/src/tools/handlers/shell_spec.rs:24-29`.
