# Codex tools

Research for `docs/plans/codex-repo-setup/skills-port.md`, group 4: every built-in Claude Code tool, whether this repo uses it, and its Codex equivalent. Codex facts checked 2026-12-13 against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`) and the official Codex docs. Codex source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

## Tool table

Scope: built-in tools only; MCP server tools (`mcp__*`) are left out. Repo scan covers every file under `.claude/` and `.devcontainer/`, plus `CLAUDE.md`. The OWASP cheat-sheet cache (`.claude/skills/owasp-guard/cache/`) was searched for the distinctive tool names only, with no hits. `.devcontainer/.env.example` is under a read-deny rule and was not read.

Marks:

- `[R]` used in this repo. Source: repo file and line.
- `[D]` not used in this repo, confirmed in the code.claude.com docs. Source: docs URL.
- `[M]` not used in this repo, not checked against the docs. Basis: this session's tool list, or memory.

`tools-reference:N`: line N of https://code.claude.com/docs/en/tools-reference.md (raw text fetched from character 100 of the page, opened 2026-12-13), in the built-in tools table (lines 29-82). A second check against the whole page (2026-12-13) found the same rows two lines lower.

Codex column: `none` means no model-callable tool with the same contract. A workaround is labelled as one. A slash command is a user action, not a tool a skill can call; slash commands, composer syntax and CLI flags are in `cli-surface.md`.

A session's actual tool set is assembled from core tools, MCP tools, extension tools, client-provided dynamic tools and hosted tools, so it depends on the model catalog, config and connected servers. Source: `codex-rs/core/src/tools/spec_plan.rs:202-235`.

### Files

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| Read | `[R]` | `.claude/settings.json:37`, `.claude/agents/researcher.md:7`, `.claude/skills/read/SKILL.md:23` | none | Workaround: `exec_command` with `sed -n` or `head -n N` for a line range (`codex-rs/core/tests/suite/client.rs:1067`); output is "possibly truncated" (`codex-rs/core/src/tools/handlers/shell_spec.rs:218`). Images: `view_image` takes a `path` and returns a data URL (`codex-rs/core/src/tools/handlers/view_image_spec.rs:19`, `:56`). |
| Write | `[R]` | `.claude/settings.json:30`, `.claude/agents/implementer.md:29`, `CLAUDE.md:155` | none | Workaround: `apply_patch` with `*** Add File:` and `+`-prefixed lines, which overwrites an existing file (`codex-rs/apply-patch/src/lib.rs:473-486`), or a shell write. Hook matcher `Write` is an alias for `apply_patch` (`codex-rs/core/src/tools/hook_names.rs:30-37`). |
| Edit | `[R]` | `.claude/settings.json:31`, `.claude/agents/implementer.md:29`, `CLAUDE.md:155` | none | Workaround: `apply_patch` with an `*** Update File:` hunk. A context-line patch, not a unique exact string: it takes the first match, trying exact lines first, then whitespace- and punctuation-tolerant passes (`codex-rs/apply-patch/src/seek_sequence.rs:35-74`). Hook matcher `Edit` is an alias for `apply_patch` (`codex-rs/core/src/tools/hook_names.rs:30-37`). |
| MultiEdit | `[R]` | `.claude/settings.json:141`, `.claude/hooks/repo-root-jail.sh:25` | none | Workaround: one `apply_patch` call holds several hunks and can span several files (`codex-rs/core/assets/tools/apply_patch.lark:1`; `codex-rs/apply-patch/src/lib.rs:1126`). |
| NotebookEdit | `[R]` | `.claude/settings.json:141`, `.claude/hooks/repo-root-jail.sh:25` | none | No notebook cell operation; the core file tools are `exec_command` and `apply_patch` (`codex-rs/core/src/tools/spec_plan.rs:1471`, `:1700`). |
| Glob | `[R]` | `.claude/agents/researcher.md:7`, `.claude/skills/responsive-layout/SKILL.md:36` | none | Workaround: `exec_command` with `rg --files` and a glob filter; `workdir` sets the search root (`codex-rs/core/gpt_5_codex_prompt.md:5`; `codex-rs/core/src/tools/handlers/shell_spec.rs:27`). Output is shell text under the output budget. |
| Grep | `[R]` | `.claude/agents/researcher.md:7`, `.claude/hooks/coauthor-guard.sh:51` | none | Workaround: `exec_command` with `rg` (`codex-rs/core/gpt_5_codex_prompt.md:5`). Output is shell text under the output budget. |

### Shell

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| Bash | `[R]` | `.claude/settings.json:11`, `.claude/settings.json:112`, `.claude/agents/debugger.md:6`, `.claude/skills/owasp-update/SKILL.md:6` | `exec_command`, plus `write_stdin` for a running session | One `cmd` string; options `workdir`, `shell`, `login`, `tty`, `yield_time_ms`, `max_output_tokens` (`codex-rs/core/src/tools/handlers/shell_spec.rs:21-65`). A command still running at the yield point returns a session ID; default wait 10,000 ms, default output budget 10,000 tokens (`shell_spec.rs:17`, `:45`, `:84`). With unified exec disabled: one-shot, `timeout_ms` default 10,000, and the process "cannot be resumed" (`codex-rs/core/src/tools/handlers/unified_exec/exec_command.rs:364`). Unsandboxed runs need `require_escalated` with a `justification` (`shell_spec.rs:229-257`). Hook identity is `Bash` (`codex-rs/core/src/tools/hook_names.rs:55`). |
| Monitor | `[D]` | "Runs a command in the background and feeds each output line back to Claude" (`tools-reference:49`) | none | Workaround: poll the session with `write_stdin` and empty `chars`; each poll returns an output chunk, not one event per line (`codex-rs/core/src/tools/handlers/shell_spec.rs:109`, `:115`, `:129`). |
| TaskStop | `[D]` | "Stops a running background task by ID." (`tools-reference:74`) | none | Workaround: `write_stdin` with `chars: "\u0003"` sends an interrupt; check that the process exited (`codex-rs/core/src/unified_exec/process_manager.rs:108`, `:1148-1155`). User command `/stop` stops all background terminals and takes no ID (`codex-rs/tui/src/slash_command.rs:81`, `:136`). |

### Web

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| WebFetch | `[R]` | `.claude/agents/researcher.md:7`, `.claude/skills/browser-relay-verification/SKILL.md:4` | none (no separate fetch tool) | Workaround: `web.run` with `open: [{ref_id: "<URL>"}]` and optional `lineno`, a page view through the search service, available only where standalone search is exposed (`codex-rs/codex-api/src/search.rs:62`, `:104-109`). |
| WebSearch | `[R]` | `.claude/agents/researcher.md:7`, `.claude/skills/browser-relay-verification/SKILL.md:4` | hosted `web_search`, or `web.run` with `search_query` | Standalone `web.run` needs provider support plus Responses Lite or feature `standalone_web_search`, default off (`codex-rs/core/src/tools/spec_plan.rs:884-898`, `:1408-1415`; `codex-rs/features/src/lib.rs:1599-1601`). Queries take `q`, optional `recency` and `domains` (`codex-rs/codex-api/src/search.rs:91-100`). Modes `cached`, `indexed`, `live`, `disabled`; `--search` asks for live (`codex-rs/core/src/tools/hosted_spec.rs:15-19`). "Web search is a hosted tool, separate from sandboxed local command networking." (https://learn.chatgpt.com/docs/web-search) |

### Subagents and messaging

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| Agent | `[R]` | Subagents spawned by name, tool not named: `.claude/skills/build-orchestration/SKILL.md:47`, `.claude/skills/simplify-audit/SKILL.md:87`; definitions in `.claude/agents/` | none (no single spawn-and-return call) | Workaround, V1: `spawn_agent` returns an agent ID, then `wait_agent` returns final status and message (`codex-rs/core/src/tools/handlers/multi_agents_spec.rs:85`, `:454-467`, `:655-675`). V2/V3: `spawn_agent` needs `task_name` and `message`; `fork_turns` defaults to `all` (`multi_agents_spec.rs:178`, `:327`, `:472-499`). No per-call tool list, only role and model options (`multi_agents_spec.rs:136-153`). Hook matcher `Agent` is an alias for `spawn_agent` (`codex-rs/core/src/tools/hook_names.rs:43-49`). |
| SendMessage | `[R]` | `.claude/skills/build-orchestration/SKILL.md:139`, `.claude/scripts/agent-worktree.sh:135` | V1 `send_input`; V2 `followup_task`; V3 `send_message` | V1: input is queued unless `interrupt: true`; a closed agent must be resumed first (`codex-rs/core/src/tools/handlers/multi_agents_spec.rs:187-220`, `:508-513`). V2: `followup_task` starts a turn on an idle target; V2 `send_message` queues and "Does not trigger a new turn" (`multi_agents_spec.rs:244`, `:257-282`). V3: "An idle worker starts a new turn in its existing conversation." (`codex-rs/core/src/tools/handlers/multi_agents_v2/send_message.rs:38-45`) |
| ListAgents | `[D]` | "Lists the agents Claude can message with `SendMessage`" (`tools-reference:44`) | V2/V3 `list_agents`; V1 none | Lists live agents in the current root thread tree; optional `path_prefix`; returns `agent_name` and `agent_status` (`codex-rs/core/src/tools/handlers/multi_agents_spec.rs:338-353`). |

### User interaction and planning

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| AskUserQuestion | `[R]` | Named to limit its use: `CLAUDE.md:42`, `CLAUDE.md:133` | `message_user.request_user_input` | 1-3 questions, 2-3 options each; the client adds "Other" (`codex-rs/core/src/tools/handlers/request_user_input_spec.rs:53-123`). Root thread only, and Plan mode only unless `features.default_mode_request_user_input` is on, default off (`codex-rs/core/src/tools/handlers/request_user_input.rs:62-79`; `codex-rs/features/src/lib.rs:2380-2383`). |
| SendFeedback | `[R]` | `.claude/skills/ide-selection-guard/SKILL.md:17` | none | Not model-callable. The user runs `/feedback` and chooses "a feedback category and whether to include logs" (https://learn.chatgpt.com/docs/cli/slash-commands#send-feedback-with-feedback). |
| EnterPlanMode | `[D]` | "Switches to plan mode to design an approach before coding" (`tools-reference:38`) | none; user command `/plan [prompt]` | Plan mode allows "**non-mutating** actions that improve the plan" (`codex-rs/collaboration-mode-templates/templates/plan.md:19`). |
| ExitPlanMode | `[D]` | "Presents a plan for approval and exits plan mode" (`tools-reference:40`) | none | Workaround: the model wraps the plan "in a `<proposed_plan>` block" and the CLI asks the user to implement it (`codex-rs/collaboration-mode-templates/templates/plan.md:96`; `codex-rs/tui/src/chatwidget/plan_implementation.rs:9`). |
| TodoWrite | `[D]` | "Manages the session task checklist." "Disabled by default in favor of `TaskCreate`, `TaskGet`, `TaskList`, and `TaskUpdate`." (`tools-reference:76`) | `update_plan` | Items with `step` and `status` (`pending`, `in_progress`, `completed`); "At most one step can be in_progress at a time." Errors in Plan mode (`codex-rs/core/src/tools/handlers/plan_spec.rs:42-54`; `codex-rs/core/src/tools/handlers/plan.rs:85-96`). |
| PushNotification | `[D]` | "Sends a desktop notification from a local session" (`tools-reference:53`) | none | Workaround: config `notify` runs a command on events such as `agent-turn-complete` (`codex-rs/core/src/config/mod.rs:829-844`). Not model-callable. |

### Skills and tool discovery

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| Skill | `[R]` | Skills invoked by name, tool not named: `.claude/skills/session-start/SKILL.md:22`, `.claude/skills/plan-verify/SKILL.md:49` | user `$skill-name` or `/skills`; Codex also picks a skill by its description | A skill's main prompt is cut at 8,000 bytes with a warning (`codex-rs/ext/skills/src/render.rs:25`; `codex-rs/ext/skills/src/extension.rs:405-417`). `policy.allow_implicit_invocation: false` in `agents/openai.yaml` keeps a skill explicit-only (`codex-rs/skills/src/assets/samples/skill-creator/references/openai_yaml.md:47-49`). Model-side read where exposed: `skills.read`, defaulting to `SKILL.md` (`codex-rs/ext/skills/src/tools/read.rs:39-64`, `:106`). |
| ToolSearch | `[D]` | "Searches for and loads deferred tools when tool search is enabled" (`tools-reference:77`) | `tool_search` | `query`, `limit` default 8; BM25 over deferred tool metadata; needs a supporting model (`codex-rs/tools/src/tool_discovery.rs:5-6`; `codex-rs/core/src/tools/handlers/tool_search_spec.rs:94`; `codex-rs/core/src/tools/spec_plan.rs:1110-1114`). |

### Scheduling and background work

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| CronCreate | `[D]` | "Schedules a recurring or one-shot prompt within the current session." (`tools-reference:33`) | none | App-level scheduled tasks only: "Codex CLI doesn't provide the Scheduled management interface." (https://learn.chatgpt.com/docs/automations?surface=app) |
| CronDelete | `[D]` | "Cancels a session-scoped scheduled task by ID" (`tools-reference:34`) | none | As CronCreate. |
| CronList | `[D]` | "Lists all session-scoped scheduled tasks" (`tools-reference:35`) | none | As CronCreate. |
| ScheduleWakeup | `[D]` | "Reschedules the next iteration of a self-paced `/loop`" (`tools-reference:59`) | none | Workaround where exposed: `clock.sleep`, 1 ms to 12 hours, pauses the current turn; "The sleep ends early when new input arrives for the active turn." (`codex-rs/core/src/tools/handlers/sleep.rs:26-51`) |
| RemoteTrigger | `[D]` | "Creates, updates, runs, and lists cloud scheduled tasks" (`tools-reference:56`) | none | ChatGPT Team Tasks run "in the cloud under the team's service account" (https://help.openai.com/en/articles/20001540-creating-and-managing-team-tasks-in-chatgpt). Not a CLI tool. |

### Worktrees

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| EnterWorktree | `[D]` | "Creates an isolated git worktree and switches into it" (`tools-reference:39`) | none | User command `/worktree`. Where the TUI exposes it, `create_worktree` makes a worktree but "The task stays in its existing checkout" and "Uncommitted changes are not copied." (`codex-rs/tui/src/managed_worktree_tool_specs.rs:9-12`) |
| ExitWorktree | `[D]` | "Exits a worktree session and returns to the original directory." (`tools-reference:41`) | none | User command `/cd <path>`: "Codex continues the chat in the selected directory." (https://learn.chatgpt.com/docs/cli/slash-commands#change-directories-with-cd) |

### Other

| Tool | Mark | Source | Codex equivalent | Behaviour difference |
|---|---|---|---|---|
| EndConversation | `[D]` | "Ends the session, in rare cases of sustained abusive input" (`tools-reference:37`) | none | User command `/quit` or `/exit` (`codex-rs/tui/src/slash_command.rs:113`). |
| ReportFindings | `[D]` | "Reports code-review findings as a structured list" (`tools-reference:58`) | none | Workaround: `/review` or `codex review` runs a review session whose result has `findings` with priority and file line range (`codex-rs/protocol/src/protocol.rs:4016-4057`). |
| LSP | `[D]` | "Code intelligence via language servers: jump to definitions, find references, report type errors and warnings." (`tools-reference:48`) | none | Workaround: an MCP server that provides the language operations (https://learn.chatgpt.com/docs/extend/mcp?surface=cli). |

### Tool names in the repo that match no row above

`web_search`, `web_fetch` (`.claude/skills/dev-research/SKILL.md:17`, `:34`) and `ask_user_input` (`.claude/skills/dev-research/SKILL.md:24`).

## Codex tools with no row above

Model-callable Codex tools the table above does not cover. Claude equivalent checked against `tools-reference`; `none` means no row in lines 29-82 covers it.

Recurring conditions:

- Goals: `features.goals` defaults to `true` (`codex-rs/features/src/lib.rs:2531-2539`); not available to review subagents; needs persistent thread state (`codex-rs/ext/goal/src/extension.rs:112-117`, `:575-595`).
- MCP resources: registered when the session has MCP servers or runs Code Mode Only (`codex-rs/core/src/tools/spec_plan.rs:1483-1499`).
- Subagent lifecycle: the multi-agent version decides which tools exist (`codex-rs/core/src/tools/spec_plan.rs:1787`, `:1886-1899`, `:1945-1949`).

| Codex tool | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `wait({cell_id, yield_time_ms?, max_tokens?, terminate?})` | verified | Collects more output from a yielded Code Mode cell, or stops it | "True stops the running exec cell; false or omitted waits for output." (`codex-rs/core/src/tools/code_mode/wait_spec.rs:30`) | Code Mode or Code Mode Only (`codex-rs/core/src/tools/spec_plan.rs:1185-1188`, `:1279-1283`) | none. Workaround: TaskStop to stop, "Stops a running background task by ID." (`tools-reference:74`); `Read` on the task's output file to collect output (`tools-reference:73`) |
| `goals.get_goal({})` | verified | Reads the thread's goal, status and usage | "Get the current goal for this thread" (`codex-rs/tools/src/goal_spec.rs:28`) | Goals | TaskGet: "Retrieves full details for a specific task." (`tools-reference:71`). A task in a list, not one goal per thread |
| `goals.create_goal({objective, token_budget?})` | verified | Creates an active goal | "Create a goal only when explicitly requested by the user or system/developer instructions" (`codex-rs/tools/src/goal_spec.rs:58`) | Goals; fails while a goal is unfinished (`:59`) | TaskCreate: "Creates a new task in the task list." (`tools-reference:70`). Many tasks, no token budget |
| `goals.update_goal({status})` | verified | Marks the goal `complete`, `blocked` or `paused` | "Update the existing goal." (`codex-rs/tools/src/goal_spec.rs:76`, `:86`) | Goals; `paused` only on user request (`:87`) | TaskUpdate: "Updates task status, dependencies, details, or deletes tasks." (`tools-reference:75`). No `complete`, `blocked` or `paused` states named |
| `multi_agent_v1.close_agent({target})` | verified | Closes a V1 agent and its open descendants | "Completed agents remain open and count toward the concurrency limit until closed." (`codex-rs/core/src/tools/handlers/multi_agents_spec.rs:368`) | V1 | TaskStop, which also takes "a named background agent by agent ID or name" (`tools-reference:74`). Nothing said about freeing a slot |
| `multi_agent_v1.resume_agent({id})` | verified | Reopens a closed V1 agent | "Resume a previously closed agent by id so it can receive send_input and wait_agent calls." (`multi_agents_spec.rs:298`) | V1 | SendMessage: "Sends a message to another agent" (`tools-reference:63`). Sending the message resumes it; no separate reopen |
| `interrupt_agent({target})` | verified | Interrupts an agent's turn; the agent stays available | "The agent remains available for messages and follow-up tasks." (`multi_agents_spec.rs:410`) | V2 | none |
| `stop_agent({target})` | verified | Stops a worker's turn and frees its slot | "Stop a worker's current turn and release its slot. A message resumes the worker." (`multi_agents_spec.rs:392`) | V3 | TaskStop: "Stops a running background task by ID." (`tools-reference:74`). Stops the task, not one turn; nothing said about freeing a slot |
| `list_mcp_resources({server?, cursor?})` | verified | Lists resources exposed by MCP servers | "Lists resources provided by MCP servers." (`codex-rs/core/src/tools/handlers/mcp_resource_spec.rs:30`) | MCP resources | ListMcpResourcesTool: "Lists resources exposed by connected MCP servers" (`tools-reference:45`). Leaves out MCP Apps UI resources |
| `list_mcp_resource_templates({server?, cursor?})` | verified | Lists parameterised MCP resource templates | "Lists resource templates provided by MCP servers." (`mcp_resource_spec.rs:62`) | MCP resources | none |
| `read_mcp_resource({server, uri})` | verified | Reads one MCP resource by URI | "Read a specific resource from an MCP server given the server name and resource URI." (`mcp_resource_spec.rs:95`) | MCP resources | ReadMcpResourceTool: "Reads a specific MCP resource by URI" (`tools-reference:55`) |
| `skills.list({authority, cursor?})` | verified | Lists skills and the package handles `skills.read` takes | "Pass the package to skills.read, and pass next_cursor back as cursor to continue." (`codex-rs/ext/skills/src/tools/list.rs:78`) | Skill-tool catalog exposed (`codex-rs/ext/skills/src/preparation.rs:59-61`) | ListSkills: "Lists the skills enabled for your claude.ai account" (`tools-reference:47`). Account-synced skills only; same sessions as `ListPlugins` |
| `codex_tui.list_worktrees({cursor?})` | verified | Lists the task's active or archived worktrees | "List a page of active or archived worktree attachments for this task." (`codex-rs/tui/src/managed_worktree_tool_specs.rs:13`) | Local TUI with the managed-worktree service (`codex-rs/tui/src/dynamic_tools_mcp.rs:235-237`) | none |
| `image_gen.imagegen` | verified | Generates or edits images | "enables image generation from descriptions and editing of existing images" (`codex-rs/ext/image-generation/imagegen_description.md:1`) | `features.image_generation` defaults to `true`; needs an image-capable model and provider; not on a Free account (`codex-rs/features/src/lib.rs:2260-2263`; `codex-rs/core/src/tools/spec_plan.rs:1001-1035`) | none |

## File edits (Claude: Edit, Write)

- `apply_patch` creates, updates and deletes files ("The `apply_patch` tool can be used to edit files."; grammar `*** Add File:`, `*** Update File:`, `*** Delete File:`). Sources: `codex-rs/core/src/tools/handlers/apply_patch_spec.rs:18-20`; `codex-rs/core/assets/tools/apply_patch.lark:1-8`.
- Whether Codex shows an approval prompt before writing depends on the approval policy. No setting forces a prompt for every change. This prompt isn't the same as the repo's rule that every change shows in VS Code as a before/after diff (`AGENTS.md`, Non-negotiable rules). With `workspace-write` and `on-request`, patches to writable workspace paths apply without a prompt (`Ok(SafetyCheck::AutoApprove)`). Source: `codex-rs/core/src/safety.rs:79-124`.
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
