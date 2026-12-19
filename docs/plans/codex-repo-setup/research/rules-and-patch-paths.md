# Codex command rules and patch paths

Research for `docs/plans/codex-repo-setup.md`, section 3, permissions row: how a `.codex/rules` `prefix_rule` matches shell commands, how to check a rules file offline, and which `apply_patch` paths a `PreToolUse` hook must check. Checked 2026-12-19 through the browser relay (two independent replies, both from source, neither run) against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`). Source paths are relative to `codex-rs/` at https://github.com/openai/codex/tree/rust-v0.177.3.

## Rule matching on shell commands

- The model's command string runs as `[shell, "-lc"|"-c", cmd]`. Source: `core/src/shell.rs:24-32` (`let arg = if use_login_shell { "-lc" } else { "-c" };`).
- Codex splits the script into commands only when it parses as plain commands joined by `&&`, `||`, `;` or `|`. Otherwise the whole argv is checked as one command. Sources: `core/src/exec_policy.rs:974-1004` (`if let Some(commands) = parse_shell_lc_plain_commands(command)`, `commands: vec![command.to_vec()],`); `shell-command/src/bash.rs:22-29` ("the safe logical/pipe/sequencing operators: `&&`, `||`, `;`, `|`."), `:52` (`const ALLOWED_PUNCT_TOKENS: &[&str] = &["&&", "||", ";", "|", "\"", "'"];`).
- Only `bash`, `zsh` and `sh` with exactly `-lc` or `-c` and one script argument are split. Source: `shell-command/src/bash.rs:103-124`.
- Shapes left unsplit, from the parser tests: `$` expansions, `(ls)`, `ls > out.txt`, `echo hi & echo bye`, `$(pwd)`, backticks, `FOO=bar ls`, heredocs, and unquoted words holding `{ } * ? [ ] \ ~ ^ # $` or a backtick. Sources: `shell-command/src/bash.rs:269-270`, `:384-418`, `:491`; `core/src/exec_policy_tests.rs:775-792`.
- Splitting is one level deep: `bash -lc "git commit -m x"` inside a script becomes the single command `["bash","-lc","git commit -m x"]`. Source: `core/src/exec_policy.rs:974-1004`.
- A `prefix_rule` matches from the first token of each command, token by token in order. Sources: `execpolicy-rules/src/policy.rs:427-431` (`let first = cmd.first()?;`); `execpolicy-rules/src/rule.rs:55-72` (`for (pattern_token, cmd_token) in self.rest.iter().zip(&cmd[1..pattern_length]) {`).
- Every split command is checked; the strictest decision wins (`forbidden` > `prompt` > `allow`). Sources: `execpolicy-rules/src/policy.rs:357-380`; `execpolicy/README.md:95`.
- Absolute executable paths: at runtime Codex retries an unmatched `/usr/bin/git ...` with its basename `git`. A `host_executable(name="git", ...)` declaration limits that retry to the listed paths. Sources: `core/src/exec_policy.rs:401-408` (`resolve_host_executables: true,`); `execpolicy-rules/src/policy.rs:455-493`.
- `prompt` goes to the configured reviewer; with `approval_policy = "never"` the command is refused. Sources: `execpolicy-rules/src/decision.rs:12-14` ("Request approval from the configured reviewer; rejected with `approval_policy="never"`."); `core/src/exec_policy.rs:230`.

For `prefix_rule(pattern = ["git", "commit"], decision = "prompt")`:

| Command string | Matches |
|---|---|
| `git commit -m x` | Yes |
| `git add f && git commit -m x` | Yes |
| `cd sub; git commit -m x` | Yes |
| `/usr/bin/git commit -m x` | Yes |
| `git -C . commit -m x` | No |
| `bash -lc "git commit -m x"` | No |
| Any unsplit script, e.g. `FOO=1 git commit -m x`, `git commit -m "$MSG"` | No |

## Offline check

- `codex execpolicy check --rules <PATH> [--rules <PATH>...] [--pretty] [--resolve-host-executables] -- <COMMAND>...`. Hidden from `--help`. Sources: `cli/src/main.rs:199-201`, `:502-513`; `execpolicy/src/execpolicycheck.rs:15-39`.
- It matches the given tokens directly: no shell splitting, and no basename retry unless `--resolve-host-executables` is passed. Sources: `execpolicy/src/execpolicycheck.rs:43-51`; `execpolicy/README.md:41`.

## `apply_patch` paths

- Path headers: `*** Add File:`, `*** Delete File:`, `*** Update File:`, `*** Move to:`. `*** Environment ID:` names an environment, not a file. Sources: `core/assets/tools/apply_patch.lark:5-17`; `apply-patch/src/parser.rs:8-18`.
- Paths can be absolute; an absolute path replaces the base. Relative paths, move destinations included, are joined to the patch cwd. Sources: `core/assets/tools/apply_patch.lark:10` (`filename: /(.+)/`); `apply-patch/src/parser.rs:95-98`, `:495-530`; `apply-patch/src/lib.rs:583-584`; `utils/path-uri/src/lib.rs:460-464`.
- `tool_input` holds only `command`, the raw patch text; no `workdir`. Source: `core/src/tools/handlers/apply_patch.rs:373-378`, `:544`.
- The hook's stdin `cwd` is the patch cwd when the patch came through `exec_command` (its `workdir` plus any leading `cd`), otherwise the local environment cwd or the turn cwd. The hook process itself runs in the latter. Sources: `hooks/src/events/common.rs:24-29`; `hooks/src/events/pre_tool_use.rs:29-32`, `:190-204`; `core/src/hook_runtime.rs:307-312`; `core/src/tools/handlers/apply_patch.rs:529-549`.
- A direct `apply_patch` call resolves against `turn_environment.cwd()`. Source: `core/src/tools/handlers/apply_patch.rs:594-601`.

## Unverified

- Whether `turn_environment.cwd()` always equals the hook's stdin `cwd` for a direct `apply_patch` call; the replies note they can differ with remote or multiple environments. This container runs one local environment.
