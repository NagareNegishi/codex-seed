# Codex CLI surface

Research for `docs/plans/codex-repo-setup/research/tools.md`: what the user types in Codex (slash commands, composer syntax, `codex` subcommands and flags) beyond what `tools.md`, `install.md` and `login.md` already cover. Checked 2026-12-13 against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`) and the official Codex docs. Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3.

Already covered elsewhere: `/stop`, `/plan`, `/feedback`, `/worktree`, `/cd`, `/quit`, `/review`, `/skills`, `$skill-name`, `codex review`, `codex -C`, `--search` (`tools.md`); `codex login`, `--device-auth`, `--with-api-key`, `codex logout` (`login.md`, `install.md`).

Claude equivalent: `none` until checked.

## Slash commands

Interactive CLI only. Descriptions are the command-picker strings in `codex-rs/tui/src/slash_command.rs`.

| Command | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `/import` | verified | Imports setup, project files and recent chats from Claude Code or Cursor | "import setup, this project, and recent chats from Claude Code" (`slash_command.rs:121`) | Task idle. `AGENTS.md` forbids it in this setup (`docs/plans/codex-repo-setup.md`, section 2) | none |
| `/init` | verified | Writes an `AGENTS.md` scaffold | "create an AGENTS.md file with instructions for Codex" (`slash_command.rs:101`) | | none |
| `/hooks` | verified | Inspects hooks; reviews, trusts or disables each one | "inspect hook sources, review new or changed hooks" (https://learn.chatgpt.com/docs/hooks) | Non-managed hooks need trust | none |
| `/permissions [<profile-id>] [--approval-policy=<policy>] [--reviewer=user\|auto_review]` | verified | Opens the permissions picker or sets a profile for the session | "choose what Codex is allowed to do" (`slash_command.rs:152`) | Choices limited by config and managed policy (https://learn.chatgpt.com/docs/cli/slash-commands#update-permissions-with-permissions) | none |
| `/approve` | verified | Approves one retry after an automatic-review denial | "approve one retry of a recent auto-review denial" (`slash_command.rs:157`) | A recent eligible denial | none |
| `/model [<model>] [--reasoning=<effort>] [--service-tier=<tier>]` | verified | Picks model, reasoning effort and service tier | "choose what model and reasoning effort to use" (`slash_command.rs:139`) | Options come from the model catalog | none |
| `/status` | verified | Shows session settings and token usage | "show current session configuration and token usage" (`slash_command.rs:126`) | | none |
| `/mcp [verbose]` | verified | Lists the session's MCP tools | "list MCP tools; /mcp verbose or /mcp login <name> [--environment <id>]" (`slash_command.rs:160`) | Configured servers | none |
| `/compact` | verified | Summarises history to free context | "summarize conversation to prevent hitting the context limit" (`slash_command.rs:102`) | | none |
| `/diff` | verified | Shows the git diff, untracked files included | "show git diff (including untracked files)" (`slash_command.rs:118`) | Git checkout | none |
| `/ps` | verified | Lists background terminals and recent output | "list background terminals" (`slash_command.rs:135`) | Unified exec sessions | none |
| `/resume [id-or-name]` | verified | Reopens a saved chat | "resume a saved chat" (`slash_command.rs:106`) | Saved history | none |
| `/fork` | verified | Copies the chat into a new one with a new ID | "fork the current chat" (`slash_command.rs:110`) | | none |
| `/new` | verified | Starts a fresh chat in the same process | "start a new chat during a conversation" (`slash_command.rs:100`) | | none |
| `/rename [name]` | verified | Names the current chat | "rename the current thread" (`slash_command.rs:105`) | | none |
| `/side [prompt]`, `/btw [prompt]` | verified | Opens a side conversation | "start a side conversation" (`slash_command.rs:151`) | Started session; not in review mode or another side chat | none |
| `/goal [<objective>\|edit\|pause\|resume\|clear]` | verified | Sets or controls a persisted goal | "set or view the goal for a long-running task" (`slash_command.rs:147`) | `features.goals` defaults to `true` | none |
| `/agents` | verified | Opens the agent command center | "open the agent command center" (`slash_command.rs:149`) | Local daemon or remote app server (`codex-rs/tui/src/bottom_pane/chat_composer.rs:61`) | none |
| `/subagents` | verified | Switches between the session's subagents | "switch between this session's subagents" (`slash_command.rs:150`) | Session has subagents | none |

## Composer syntax

| Syntax | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `/` | verified | Opens command completion | "Type `/` in the composer to open the slash popup" (https://learn.chatgpt.com/docs/cli/slash-commands) | | none |
| `@<query>` | verified | Completes paths, plugins and skills | "By default, `@` lists plugins, filesystem entries, and skills." (`codex-rs/tui/src/bottom_pane/chat_composer.rs:42`) | `features.mentions_v2` defaults to `true`; off gives file-only search (`codex-rs/features/src/lib.rs:2368-2371`) | none |
| `!<command>` | verified | Runs a shell command typed by the user | "Shell mode starts when input inserts a leading `!`" (`chat_composer.rs:32`) | Local CLI; runs with `SandboxType::None` (`codex-rs/core/src/tasks/user_shell.rs:211-222`); rejected in cloud | none |
| Enter / Tab during a turn | verified | Enter submits now; Tab queues the draft | "`Enter` submits immediately. `Tab` requests queuing while a task is running" (`chat_composer.rs:165`) | Idle Tab acts as Enter; no Tab submit in `!` mode (`:166`, `:172`) | none |
| Paste an image | verified | Attaches a clipboard image to the draft | "Attach a clipboard paste, deferring model validation while the draft awaits its destination." (`codex-rs/tui/src/chatwidget/interaction.rs:475`) | Image-capable model | none |

## Subcommands and flags

| Syntax | Status | What it does | Source | Conditions | Claude equivalent |
|---|---|---|---|---|---|
| `codex exec [PROMPT]`, `codex e` | verified | Runs Codex non-interactively | "Run Codex non-interactively." (`codex-rs/cli/src/main.rs:151-152`) | Signed in | none |
| `codex exec -`, piped stdin | verified | Reads the prompt from stdin, or appends stdin to a given prompt | "If stdin is piped and a prompt is also provided, stdin is appended as a `<stdin>` block." (`codex-rs/exec/src/cli.rs:114-115`) | | none |
| `codex exec resume [--last\|SESSION_ID] [PROMPT]` | verified | Continues an earlier non-interactive run | `codex exec resume --last "fix the race conditions you found"` (https://learn.chatgpt.com/docs/non-interactive-mode#resume-a-non-interactive-session) | Saved session | none |
| `codex exec --json` | verified | Prints events as JSONL | "Print events to stdout as JSONL." (`codex-rs/exec/src/cli.rs:95`) | | none |
| `codex exec --output-schema FILE` | verified | Constrains the final response to a JSON Schema | "Path to a JSON Schema file describing the model's final response shape." (`codex-rs/exec/src/cli.rs:83`) | Not with review (`:84`) | none |
| `codex exec -o FILE`, `--output-last-message FILE` | verified | Writes the last agent message to a file | "Specifies file where the last message from the agent should be written." (`codex-rs/exec/src/cli.rs:104`) | | none |
| `codex exec --ephemeral` | verified | Saves no session files | "Run without persisting session files to disk." (`codex-rs/exec/src/cli.rs:71`) | Default `false` | none |
| `codex resume [--last\|SESSION_ID]` | verified | Resumes an interactive session | "picker by default; use --last to continue the most recent" (`codex-rs/cli/src/main.rs:203`) | Saved history | none |
| `codex fork [--last\|SESSION_ID]` | verified | Forks a saved session | "picker by default; use --last to fork the most recent" (`codex-rs/cli/src/main.rs:224`) | Saved history | none |
| `codex queue --thread <ID-or-name> --message <text>` | verified | Queues a message for an existing session | "Queue a text message for an existing session by UUID or exact name." (https://learn.chatgpt.com/docs/cli/reference#codex-queue) | Existing session | none |
| `codex mcp add <NAME> (--url <URL> \| -- <COMMAND>...)` | verified | Adds an HTTP or stdio MCP server to config | "add a server launcher entry to `~/.codex/config.toml`" (`codex-rs/cli/src/mcp_cmd.rs:61`, usage `:102`) | | none |
| `codex mcp list [--json]` | verified | Lists configured MCP servers | "list configured servers (with `--json`)" (`codex-rs/cli/src/mcp_cmd.rs:59`) | | none |
| `codex mcp login <NAME>` | verified | OAuth sign-in to an MCP server | "authenticate with MCP server using OAuth" (`codex-rs/cli/src/mcp_cmd.rs:63`) | HTTP server with OAuth | none |
| `codex plugin add <PLUGIN@MARKETPLACE>` | verified | Installs a marketplace plugin | "Install a plugin from a configured or remote marketplace." (`codex-rs/cli/src/plugin_cmd.rs:72`) | `features.plugins`, off in this setup (`.devcontainer/codex-config.sh:21`) | none |
| `codex features list` | verified | Lists features with stage and effective state | "List known features with their stage and effective state." (`codex-rs/cli/src/main.rs:1009`) | | none |
| `codex features enable\|disable <FEATURE>` | verified | Saves a feature toggle in config | "Enable a feature in config.toml." (`codex-rs/cli/src/main.rs:1011`) | Managed settings can override | none |
| `--enable <FEATURE>`, `--disable <FEATURE>` | verified | Toggles a feature for one run | "Enable a feature (repeatable)." "Disable a feature (repeatable)." (`codex-rs/cli/src/main.rs:955`, `:959`) | | none |
| `codex doctor` | verified | Checks install, config, auth and runtime | "Diagnose local Codex installation, config, auth, and runtime health." (`codex-rs/cli/src/main.rs:190`) | | none |
| `-m`, `--model <MODEL>` | verified | Picks the model at launch | "Model the agent should use." (`codex-rs/utils/cli/src/shared_options.rs:25`) | | none |
| `-p`, `--profile <NAME>` | verified | Layers `$CODEX_HOME/<NAME>.config.toml` over the user config | "Layer $CODEX_HOME/<name>.config.toml on top of the base user config." (`shared_options.rs:38`) | | none |
| `-c`, `--config key=value` | verified | Overrides a config key for one run; deprecated in favour of a flag or `config.toml` | "Use dotted paths for nested keys. Values are parsed as TOML" (`codex-rs/utils/cli/src/config_override.rs:21-30`) | Unparsable values become strings (`:25`) | none |
| `-s`, `--sandbox <MODE>` | verified | `read-only`, `workspace-write` or `danger-full-access` | "Select the sandbox policy to use" (`shared_options.rs:42`; `codex-rs/utils/cli/src/sandbox_mode_cli_arg.rs:12-17`) | Managed requirements | none |
| `-a`, `--ask-for-approval <POLICY>` | verified | `on-request` or `never` | "Configure when the model requires human approval before executing a command." (`codex-rs/tui/src/cli.rs:86`; `codex-rs/utils/cli/src/approval_mode_cli_arg.rs:9-15`) | Interactive CLI | none |
| `--approve-for-me`, `--not-so-yolo` | verified | Automatic review with `on-request` and `workspace-write` | "Route approval requests through automatic review using the workspace-write sandbox." (`shared_options.rs:47`, `:84-94`) | Not with an explicit sandbox flag | none |
| `--add-dir <DIR>` | verified | Adds a writable directory | "Additional directories that should be writable alongside the primary workspace." (`shared_options.rs:78`) | Local only | none |
| `-i`, `--image <FILE>` | verified | Attaches images to the first prompt | "Optional image(s) to attach to the initial prompt." (`shared_options.rs:15`) | Image-capable model | none |
| `--worktree` | verified | Starts in a new managed git worktree | "Run the session in a new managed Git worktree." (`shared_options.rs:74`) | Local only | none |
| `--cloud [--env <ENV_ID>]` | verified | Starts the session on Codex Cloud | "Open the session on Codex Cloud." (`codex-rs/utils/cli/src/cloud_options.rs:9`) | Cloud account and environment | none |
| `--no-alt-screen` | verified | Runs inline and keeps terminal scrollback | "Runs the TUI in inline mode, preserving terminal scrollback history." (`codex-rs/tui/src/cli.rs:96`) | | none |

## Unverified

| Syntax | Status | What it appears to do | What was checked | Claude equivalent |
|---|---|---|---|---|
| `codex status` | unverified | Reports session or workspace status | Named on https://learn.chatgpt.com/docs/agent-configuration/agents-md, but the subcommand list at `codex-rs/cli/src/main.rs:143-235` has no `Status` | none |
