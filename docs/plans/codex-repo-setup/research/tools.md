# Codex tools

Research for `docs/plans/codex-repo-setup/skills-port.md`, group 4: every built-in Claude Code tool, whether this repo uses it, and its Codex equivalent. Codex facts checked 2026-12-13 against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`). Codex source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

## Tool table

Scope: built-in tools only; MCP server tools (`mcp__*`) are left out. Repo scan covers every file under `.claude/` and `.devcontainer/`, plus `CLAUDE.md`. The OWASP cheat-sheet cache (`.claude/skills/owasp-guard/cache/`) was searched for the distinctive tool names only, with no hits. `.devcontainer/.env.example` is under a read-deny rule and was not read.

Marks:

- `[R]` used in this repo. Source: repo file and line.
- `[D]` not used in this repo, confirmed in the code.claude.com docs. Source: docs URL.
- `[M]` not used in this repo, not checked against the docs. Basis: this session's tool list, or memory.

Codex column `-`: not researched yet.

`tools-reference:N`: line N of https://code.claude.com/docs/en/tools-reference.md (raw text, opened 2026-12-13), in the built-in tools table.

### Files

| Tool | Mark | Source | Codex |
|---|---|---|---|
| Read | `[R]` | `.claude/settings.json:37`, `.claude/agents/researcher.md:7`, `.claude/skills/read/SKILL.md:23` | `exec_command` (`head -n N`); see Reading part of a file |
| Write | `[R]` | `.claude/settings.json:30`, `.claude/agents/implementer.md:29`, `CLAUDE.md:155` | `apply_patch` (`*** Add File:`); see File edits |
| Edit | `[R]` | `.claude/settings.json:31`, `.claude/agents/implementer.md:29`, `CLAUDE.md:155` | `apply_patch` (`*** Update File:`); see File edits |
| MultiEdit | `[R]` | `.claude/settings.json:141`, `.claude/hooks/repo-root-jail.sh:25` | - |
| NotebookEdit | `[R]` | `.claude/settings.json:141`, `.claude/hooks/repo-root-jail.sh:25` | - |
| Glob | `[R]` | `.claude/agents/researcher.md:7`, `.claude/skills/responsive-layout/SKILL.md:36` | `exec_command` (`rg --files`); see Reading part of a file |
| Grep | `[R]` | `.claude/agents/researcher.md:7`, `.claude/hooks/coauthor-guard.sh:51` | `exec_command` (`rg`); see Reading part of a file |

### Shell

| Tool | Mark | Source | Codex |
|---|---|---|---|
| Bash | `[R]` | `.claude/settings.json:11`, `.claude/settings.json:112`, `.claude/agents/debugger.md:6`, `.claude/skills/owasp-update/SKILL.md:6` | `exec_command`; see Shell |
| Monitor | `[D]` | "Runs a command in the background and feeds each output line back to Claude" (`tools-reference:49`) | - |
| TaskStop | `[D]` | "Stops a running background task by ID." (`tools-reference:74`) | - |
| BashOutput | `[D]` | Removed: an alias of TaskOutput ("with `BashOutput` accepted as an alias"), and the TaskOutput entry begins "Removed in Claude Code v2.1.277". https://code.claude.com/docs/en/agent-sdk/python | none needed |
| KillShell | `[D]` | Old name of TaskStop: "`KillShell` and `KillBash` map to `TaskStop`". https://code.claude.com/docs/en/agent-sdk/typescript | see TaskStop |

### Web

| Tool | Mark | Source | Codex |
|---|---|---|---|
| WebFetch | `[R]` | `.claude/agents/researcher.md:7`, `.claude/skills/browser-relay-verification/SKILL.md:4` | `web.run` with `open`; see Web search and fetch |
| WebSearch | `[R]` | `.claude/agents/researcher.md:7`, `.claude/skills/browser-relay-verification/SKILL.md:4` | `web.run` with `search_query`, or hosted `web_search`; see Web search and fetch |

### Subagents and messaging

| Tool | Mark | Source | Codex |
|---|---|---|---|
| Agent | `[R]` | Subagents spawned by name, tool not named: `.claude/skills/build-orchestration/SKILL.md:47`, `.claude/skills/simplify-audit/SKILL.md:87`; definitions in `.claude/agents/` | - |
| SendMessage | `[R]` | `.claude/skills/build-orchestration/SKILL.md:139`, `.claude/scripts/agent-worktree.sh:135` | - |
| ListAgents | `[D]` | "Lists the agents Claude can message with `SendMessage`" (`tools-reference:44`) | - |

### User interaction and planning

| Tool | Mark | Source | Codex |
|---|---|---|---|
| AskUserQuestion | `[R]` | Named to limit its use: `CLAUDE.md:42`, `CLAUDE.md:133` | - |
| SendFeedback | `[R]` | `.claude/skills/ide-selection-guard/SKILL.md:17` | - |
| EnterPlanMode | `[D]` | "Switches to plan mode to design an approach before coding" (`tools-reference:38`) | - |
| ExitPlanMode | `[D]` | "Presents a plan for approval and exits plan mode" (`tools-reference:40`) | - |
| TodoWrite | `[D]` | "Manages the session task checklist." "Disabled by default in favor of `TaskCreate`, `TaskGet`, `TaskList`, and `TaskUpdate`." (`tools-reference:76`) | - |
| PushNotification | `[D]` | "Sends a desktop notification from a local session" (`tools-reference:53`) | - |

### Skills and tool discovery

| Tool | Mark | Source | Codex |
|---|---|---|---|
| Skill | `[R]` | Skills invoked by name, tool not named: `.claude/skills/session-start/SKILL.md:22`, `.claude/skills/plan-verify/SKILL.md:49` | `$name` mention (`research/skills.md`, Triggering) |
| ToolSearch | `[D]` | "Searches for and loads deferred tools when tool search is enabled" (`tools-reference:77`) | - |

### Scheduling and background work

| Tool | Mark | Source | Codex |
|---|---|---|---|
| CronCreate | `[D]` | "Schedules a recurring or one-shot prompt within the current session." (`tools-reference:33`) | - |
| CronDelete | `[D]` | "Cancels a session-scoped scheduled task by ID" (`tools-reference:34`) | - |
| CronList | `[D]` | "Lists all session-scoped scheduled tasks" (`tools-reference:35`) | - |
| ScheduleWakeup | `[D]` | "Reschedules the next iteration of a self-paced `/loop`" (`tools-reference:59`) | - |
| RemoteTrigger | `[D]` | "Creates, updates, runs, and lists cloud scheduled tasks" (`tools-reference:56`) | - |

### Worktrees

| Tool | Mark | Source | Codex |
|---|---|---|---|
| EnterWorktree | `[D]` | "Creates an isolated git worktree and switches into it" (`tools-reference:39`) | - |
| ExitWorktree | `[D]` | "Exits a worktree session and returns to the original directory." (`tools-reference:41`) | - |

### Other

| Tool | Mark | Source | Codex |
|---|---|---|---|
| EndConversation | `[D]` | "Ends the session, in rare cases of sustained abusive input" (`tools-reference:37`) | - |
| ReportFindings | `[D]` | "Reports code-review findings as a structured list" (`tools-reference:58`) | - |
| LSP | `[D]` | "Code intelligence via language servers: jump to definitions, find references, report type errors and warnings." (`tools-reference:48`) | - |

### Tool names in the repo that match no row above

`web_search`, `web_fetch` (`.claude/skills/dev-research/SKILL.md:17`, `:34`) and `ask_user_input` (`.claude/skills/dev-research/SKILL.md:24`).

## File edits (Claude: Edit, Write)

- `apply_patch` creates, updates and deletes files ("The `apply_patch` tool can be used to edit files."; grammar `*** Add File:`, `*** Update File:`, `*** Delete File:`). Sources: `codex-rs/core/src/tools/handlers/apply_patch_spec.rs:18-20`; `codex-rs/core/assets/tools/apply_patch.lark:1-8`.
- Review before writing depends on the approval policy. No setting forces a review of every change. With `workspace-write` and `on-request`, patches to writable workspace paths apply without a prompt (`Ok(SafetyCheck::AutoApprove)`). Source: `codex-rs/core/src/safety.rs:79-124`.
- Prompt text: "Would you like to make the following edits?", choices "Yes, proceed" or decline. Source: `codex-rs/tui/src/bottom_pane/approval_overlay.rs:321-324,1068-1084`.
- Prompt before every patch: project `trust_level = "untrusted"` in `~/.codex/config.toml` with no explicit `approval_policy` gives `AskForApproval::UnlessTrusted`, and the patch check returns `SafetyCheck::AskUser`. `approval_policy = "untrusted"` is retired. Sources: `codex-rs/core/src/config/mod.rs:4227-4253`; `codex-rs/core/src/safety.rs:79-87`; https://learn.chatgpt.com/docs/agent-approvals-security.md#migrate-from-the-retired-untrusted-approval-policy.

## Reading part of a file, listing files (Claude: Read with a limit, Glob)

- No dedicated read or glob tool; both go through `exec_command`. Source: `codex-rs/core/src/tools/spec_plan.rs:1366-1395`.
- First N lines: `head -n 50 <file>` (`let inner = "head -n 50 Cargo.toml";`, `codex-rs/shell-command/src/parse_command.rs:504-514`). File search: "When searching for text or files, prefer using `rg` or `rg --files` respectively" (`codex-rs/models-manager/prompt.md:264`).

## Shell (Claude: Bash)

- `exec_command`, one `cmd` string per call, run through the shell with `-c` or `-lc`, so one call can hold a pipeline or `&&` chain. Sources: `codex-rs/core/src/tools/handlers/shell_spec.rs:20-93` ("Shell command to execute."); `codex-rs/core/src/shell.rs:22-32`.
- The default model's catalog entry sets `"tool_mode": "code_mode_only"`: the visible tool is `exec`, with `exec_command` and `apply_patch` reached through it. Sources: `codex-rs/models-manager/models.json:4-26`; `codex-rs/core/src/tools/spec_plan_tests.rs:1899-1926`.

## Web search and fetch (Claude: WebSearch, WebFetch)

- Default model path: one tool, `web.run`. `search_query` runs a search; `open` with a URL in `ref_id` reads a page. No separate fetch tool. Sources: `codex-rs/ext/web-search/src/tool.rs:48-67`; `codex-rs/ext/web-search/web_run_description.md:3-9` (`{"open": [{"ref_id": "turn0search0"}, {"ref_id": "https://www.openai.com", "lineno": 120}]}`).
- Hosted `web_search` tool on other configurations (`ToolSpec::WebSearch { .. } => "web_search",`). Sources: `codex-rs/tools/src/tool_spec.rs:63`; `codex-rs/core/src/tools/spec_plan.rs:1408-1415`.
- 0.177.3 default model: "GPT-6.3 Astra is now the default model in the bundled catalog." Source: https://github.com/openai/codex/releases/tag/rust-v0.177.3.

## Project root (Claude: `$CLAUDE_PROJECT_DIR`)

- No project-root variable is injected; commands inherit the process environment (`create_env_from_vars(std::env::vars(), policy, thread_id)`). Source: `codex-rs/protocol/src/shell_environment.rs:74-81`.
- Working root: `codex -C <dir>` ("Tell the agent to use the specified directory as its working root."); per command, `workdir` ("Defaults to the turn cwd."). Sources: `codex-rs/utils/cli/src/shared_options.rs:70-72`; `codex-rs/core/src/tools/handlers/shell_spec.rs:24-29`.
