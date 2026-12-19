# Codex CLI edits and VS Code

Research for the `AGENTS.md` rule "Every file change shows in VS Code as a before/after diff". Target: the Claude Code equivalent, where the CLI in the terminal is the agent and connects to VS Code. Checked 2026-12-13 against tag `rust-v0.177.3` and the official Codex docs, through the browser relay. Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

## CLI and VS Code

- `/ide`: "Include open files, current selection, and other IDE context." Source: https://learn.chatgpt.com/docs/developer-commands?surface=cli
- `/ide` connects to the Codex IDE extension (`openai.chatgpt`) over a Unix socket: `$CODEX_HOME/ipc/ipc.sock` first, then `<temp-dir>/codex-ipc/ipc-<uid>.sock`. Length-prefixed JSON, method `ide-context`, parameter `workspaceRoot`. No TCP port or network host. Hint shown by the CLI: "Open this project in VS Code or Cursor with the Codex extension active." Sources: `codex-rs/tui/src/ide_context/ipc.rs:16-26`, `:141-191`, `:278-302`, `:530-591`, `:680-714`; https://learn.chatgpt.com/docs/codex/ide.md
- `/ide` sends editor context to the CLI only: "Fetches fresh IDE context for the outgoing user turn and folds it into the prompt." File changes go to the terminal transcript (`self.add_to_history(history_cell::new_patch_event(changes, &self.config.cwd));`), not to VS Code. Sources: `codex-rs/tui/src/chatwidget/ide_context.rs:66-88`; `codex-rs/tui/src/chatwidget/protocol.rs:755-761`; `codex-rs/tui/src/chatwidget/tool_lifecycle.rs:10-13`.
- `/diff`: "Scroll through the output inside the CLI to review edits and added files." Source: https://learn.chatgpt.com/docs/developer-commands?surface=cli
- `file_opener` only hyperlinks file citations in model output: "If set, citations to files in the model output will be hyperlinked using the specified URI scheme." Source: `codex-rs/core/config.schema.json:9228-9235`.
- A search of the docs and source at the tag found no config key, flag or feature that opens each CLI edit as a before/after diff in VS Code.

## Edit routes

- `apply_patch` emits a file-change item with a unified diff (`&TurnItem::FileChange(FileChangeItem {`, `unified_diff: unified_diff.clone(),`). Source: `codex-rs/core/src/tools/events.rs:250-272`.
- `apply_patch` can apply without waiting (`SafetyCheck::AutoApprove => Ok(ExecApprovalRequirement::Skip {`). Source: `codex-rs/core/src/apply_patch.rs:21-68`.
- `exec_command` reports a command execution, not a file change (`TurnItem::CommandExecution(CommandExecutionItem {`). A shell write such as `sed -i` or a `>` redirect produces no file-change diff. Source: `codex-rs/core/src/tools/events.rs:570-597`.
- An `apply_patch` call sent through the shell is intercepted and handled as a patch ("apply_patch should be intercepted before exec_command begin"). Source: `codex-rs/core/tests/suite/unified_exec.rs:703-748`.

## Keeping Codex off shell writes

| Option | Effect | Source |
|---|---|---|
| `[features]` `shell_tool = false` in `.codex/config.toml`, or `codex --disable shell_tool` | Removes `exec_command` and `write_stdin`, read-only commands included. `apply_patch` stays | https://learn.chatgpt.com/docs/config-file/config-basic; `codex-rs/cli/src/main.rs:953-961`; `codex-rs/core/src/tools/spec_plan_tests.rs:1180-1222`; `codex-rs/core/src/tools/spec_plan.rs:1698-1701` |
| `prefix_rule(pattern = ["sed", "-i"], decision = "forbidden")` in `.codex/rules/default.rules` | Blocks that exact prefix: "Block the request without prompting." Redirection is not split out: "Codex doesn't try to interpret or split it." | https://learn.chatgpt.com/docs/agent-configuration/rules |
| `PreToolUse` hook in `.codex/hooks.json`, matcher `^Bash$`, command exits `2` | Blocks a matching shell call: "Match as `Bash`." "You can also use exit code `2` and write the blocking reason to `stderr`." Can read `tool_input.command`. `write_stdin` to an existing session does not rerun it | https://learn.chatgpt.com/docs/hooks.md |

Project `.codex/config.toml`, rules and hooks load only for a trusted project (`config.md`).
