# Codex repo setup

Plan for creating a separate Codex setup repo from this one and handing work over to Codex.

## Rules for this doc

- Record facts only. Each fact cites its source: an official doc URL or a file in this repo. Check dates go in the Sources table.
- No assumptions or suggestions without a source.
- Decisions are made by the user and recorded as such, with the date.
- Fill one section at a time, in order. Within a section, raise to the user only items that need the user's call, one at a time, settled before the next. Settle everything else from sources.
- Every entry needs verification and a source.
- Add an open question only after trying to verify and resolve it yourself, reading every related existing doc, and failing.

## 1. Creating the repo

How the new repo is created and what carries over from this one.

- Facts:
  - The starting material in `docs/reference/codex-archive/` was copied unchanged from the `codex-setup` branch, commit `b928b70`, on 2026-11-06. Source: `docs/reference/codex-archive/README.md`.
- Decisions:
  - Codex lives in a separate repo, starting from `docs/reference/codex-archive/`. Source: `docs/reference/codex.md`, Decision.
  - The user creates the new repo from the GitHub web UI. (User, 2026-12-08)
  - Creation method: template repo. No doc research for the UI steps. (User, 2026-12-08)
- Open questions:

## 2. What the new repo gets

Files, info, and instructions handed to the new repo (config, `AGENTS.md`, devcontainer, docs).

- Facts:
  - `.codex/config.toml` and `.codex/rules/default.rules` are fully commented out, headed "DISABLED: Codex is not part of this project." Source: both files, lines 1-6.
  - `AGENTS.md` (repo root) is a template skeleton with `<placeholder>`s and TBDs: skill authoring guide, attribution hook, session notes and memory, code-commenting, code-discipline, frontend-design, git-commit and read-skill equivalents, and the mechanism that shows each file change as a before/after diff in VS Code. Source: `AGENTS.md` lines 1-2, 8-22, 117-125, 142-143, 153-157.
  - `AGENTS.md` forbids `/import`, so Claude and Codex setups stay separate. Source: `AGENTS.md` lines 160-163.
  - `.devcontainer/devcontainer.json` still carries the Claude setup: the Claude Code feature, the `claude-credentials` volume, `CLAUDE_CONFIG_DIR`, and `claude-onboarding`. It adds `codex-install`. Source: lines 14, 35, 44, 55, 58.
  - `.devcontainer/devcontainer.json` references `docker-compose.yml`, which is not in the archive. Source: line 6; archive README table.
  - `.devcontainer/project-firewall.sh` allows `api.anthropic.com` alongside the three OpenAI domains. Source: lines 76-82.
- Decisions:
  - `AGENTS.md` moves from `docs/reference/codex-archive/` to the repo root. It gains a first-task line pointing Codex to section 3, plus the `CLAUDE.md` rules it was missing, adapted for Codex or marked TBD. The two `.codex/` drafts stay in the archive. Source: `AGENTS.md` lines 4-6; `docs/reference/codex-archive/README.md`. (User, 2026-12-12)
- Open questions:

## 3. Fact verification before handover

What has to be verified, against which sources, before anything is handed to the new repo.

- Facts:
  - Codex doc sources already cited in this repo: learn.chatgpt.com/docs and github.com/openai/codex. Source: `docs/reference/codex.md` lines 21-28; archive `.codex/config.toml` lines 9-10, `.codex/rules/default.rules` line 9.
  - Claude verifies before handover:

    | Claude piece (this repo) | Codex equivalent to verify and research |
    |---|---|
    | `.devcontainer/`: Claude Code feature, `claude-onboarding` | Codex install (archive `.devcontainer/devcontainer.json` line 58: `npm install -g @openai/codex`), any first-run step to skip |
    | Firewall allowlist (`api.anthropic.com`) | Domains Codex needs (archive `.devcontainer/project-firewall.sh` lines 80-82: `api.openai.com`, `auth.openai.com`, `chatgpt.com`, unsourced) |
    | `claude-credentials` volume, `CLAUDE_CONFIG_DIR`, `docs/reference/Claude Code — WSL credential extraction.md` | Where Codex stores its login, persisting it in a volume, login in a container with no browser |
    | `settings.json` `attribution`, `coauthor-guard.sh`, CLAUDE.md Attribution rule | Whether Codex adds co-author attribution, and the setting or hook that stops it, wired in |
    | `settings.json` permissions, `docs/permissions/` presets, `.claude/hooks/` (PreToolUse guards) | `config.toml` sandbox mode, approval policy and permission profiles, `.codex/rules`, and hooks, wired in so Codex starts with them |

  - Codex verifies in the new repo:

    | Claude piece (this repo) | Codex equivalent to verify and research |
    |---|---|
    | `CLAUDE.md`, `docs/notes-system.md` (what auto-loads) | How `AGENTS.md` loads, and what else Codex loads at session start |
    | `settings.json` permissions, `docs/permissions/` presets | Check that the sandbox mode, approval policy, permission profiles and `.codex/rules` Claude wired in work as intended |
    | `settings.json` `attribution`, `coauthor-guard.sh`, CLAUDE.md Attribution rule | Check that the attribution setting or hook Claude wired in stops co-author attribution |
    | `.claude/hooks/` (PreToolUse guards, SubagentStop) | Check that the hooks Claude wired in fire as intended; whether Codex has a SubagentStop equivalent |
    | `.claude/skills/` | Codex skills (`AGENTS.md` line 8: `.agents/skills/`) and their format |
    | `.claude/agents/`, `build-orchestration` | Whether Codex has subagents |
    | `.claude/rules/` (path-scoped rules) | Path-scoped instructions in Codex |
    | `docs/notes.md` with its harness `MEMORY.md` index (`docs/notes-system.md`); in-repo `memory/` store (`.claude/skills/memory/SKILL.md`) | Codex memory, if any |
    | README instantiation checklist | Same checklist for the Codex repo |
    | `NODE_OPTIONS=--max-old-space-size=4096` in `devcontainer.json` (Node memory limit for Claude Code) | Whether the Codex CLI needs a Node memory limit or similar runtime setting |

  - Skills (`.claude/skills/` row): Codex loads repo skills from `.agents/skills/<name>/SKILL.md` (YAML front matter with `name` and `description`). `$name` triggers a skill explicitly. A plain request triggers it implicitly, matched on the skill name by default (`omit_skill_descriptions` is on). Source: `codex-repo-setup/research/skills.md`.
  - Skills trial in this container, 2026-12-12, Codex CLI 0.177.3, test skill `.agents/skills/skill-check/SKILL.md` (removed after the trial): `/skills` -> List skills showed it; `$skill-check` ran it; the plain request "run a skill check" in a new session made Codex pick it ("I'll use the skill-check skill"). Source: user's trial run.
  - All 36 skills in `.claude/skills/` were copied unchanged to `.agents/skills/`. Codex 0.177.3 lists all 36 in `/skills` -> List skills, including the 10 with Claude's `disable-model-invocation` field and the 2 with `allowed-tools`. Source: user's trial run, 2026-12-12.
  - The 10 skills with `disable-model-invocation` have it removed in `.agents/skills/` and carry `agents/openai.yaml` with `policy:` `allow_implicit_invocation: false` instead. Trial: all 36 still listed; the plain request "start the session" did not pick `session-start`; `$session-start` ran it. Sources: `codex-repo-setup/research/skills.md`, Explicit-only skills; user's trial run, 2026-12-12.
  - Claude-only references left in the Codex skill copies, grouped with their replacements and status: `codex-repo-setup/skills-port.md`.
  - Sandbox: Codex's bundled `bwrap` needs unprivileged user and mount namespaces plus `seccomp`; Docker's default seccomp profile blocks its `clone`, `mount` and `pivot_root` calls. Trial in this container, 2026-12-13, Codex CLI 0.177.3: `codex sandbox --permission-profile :workspace -- /bin/true` failed with "No permissions to create new namespace". With approval `never` or `on-request`, a failed sandboxed command is not retried unsandboxed. Sources: `codex-repo-setup/research/sandbox.md`; user's trial run.
  - Description matching trial: the request "what does the OpenAI API charge per million tokens today?" did not pick `browser-relay-verification` with default settings, and did pick it after `features.omit_skill_descriptions = false` was added to `~/.codex/config.toml`. Source: user's trial run, 2026-12-12.
- Decisions:
  - Skills are copied to `.agents/skills/` before handover; `.claude/skills/` stays until Claude's setup is removed. (User, 2026-12-12)
  - `.devcontainer/codex-config.sh` writes `features.omit_skill_descriptions = false`, so skills match on their descriptions as well as their names. Source: `codex-repo-setup/research/skills.md`, Triggering. (User, 2026-12-12)
  - Codex verifies what it can check itself, in the new repo. Claude verifies only what Codex needs to start: install, firewall domains, login. (User, 2026-12-12)
  - Attribution, permissions and sandbox, and hooks move to Claude's side: Claude researches and wires them in before handover, because they must hold from Codex's first command. Codex then checks in the new repo that they work as intended. (User, 2026-12-13)
  - Codex facts are verified through the browser relay. No official docs host can be allowlisted as docs-only. Source: `codex-repo-setup/research/docs-hosts.md`. (User, 2026-12-12)
  - Install method: npm (`npm install -g @openai/codex`). It contacts only `registry.npmjs.org`, which is already allowlisted. Source: `codex-repo-setup/research/install.md`. (User, 2026-12-12)
  - First run: `postCreateCommand` writes `~/.codex/config.toml` with `[projects."<repo root>"]` `trust_level = "trusted"` and `check_for_update_on_startup = false`. Updates come from rebuilding the container. Source: `codex-repo-setup/research/install.md`, First run. (User, 2026-12-12)
  - Sign-in mode: ChatGPT account. Core hosts: `chatgpt.com` (model requests), `auth.openai.com` (sign-in, token refresh). Source: `codex-repo-setup/research/firewall-domains.md`. (User, 2026-12-12)
  - Firewall: allow `chatgpt.com` and `auth.openai.com` only; drop `api.openai.com` from the archive list. `postCreateCommand` also writes `analytics.enabled = false`, `features.plugins = false`, `features.apps = false`, `feedback.enabled = false` to `~/.codex/config.toml`. No analytics go to external services. Source: `codex-repo-setup/research/firewall-domains.md`. (User, 2026-12-12)
  - First sign-in: `codex login` in WSL on the host. A Windows browser completes the callback on `127.0.0.1` through WSL2 localhost forwarding, on by default. Then copy `~/.codex/auth.json` into the `codex-credentials` volume with a throwaway container, chown it to 1000:1000, and remove the CLI and `~/.codex` from WSL. Never run `codex logout` in WSL: it revokes the copied credential. Device-code login is off in the user's workspace, so it is not used. Source: `codex-repo-setup/research/login.md`. (User, 2026-12-12)
  - Credential volume: one named volume, `codex-credentials`, shared by every project, mounted at `/home/vscode/.codex` with `CODEX_HOME` pointing there. This is the same pattern as `claude-credentials`. Source: `codex-repo-setup/research/login.md`. (User, 2026-12-12)
  - Codex VS Code extension (`openai.chatgpt`) installed TEMPORARILY, only to check whether it shows Codex edits as before/after diffs in VS Code. The CLI cannot: `/ide` only sends editor context to the CLI (`codex-repo-setup/research/ide-diff.md`). Accepted until the check is done: the extension runs its own bundled Codex (`0.177.4` in release `26.51209.41427`), which updates with the extension, outside the npm install, rebuild-to-update and `0.177.3` decisions above; overriding it "can prevent parts of the extension from working". The extension follows the container's `CODEX_HOME`, `config.toml`, sign-in, trust and repo instruction files (`codex-repo-setup/research/ide-extension.md`). Sources: https://marketplace.visualstudio.com/_apis/public/gallery/publishers/openai/vsextensions/chatgpt/26.51209.41427/vspackage?targetPlatform=linux-x64 (`extension/bin/linux-x86_64/codex-package.json`: `"version": "0.177.4"`); https://learn.chatgpt.com/docs/developer-settings?surface=ide. (User, 2026-12-13)
    - Changes made for it, each marked TEMPORARY in the file: `.devcontainer/devcontainer.json`, `"openai.chatgpt"` in `customizations.vscode.extensions`; `.devcontainer/project-firewall.sh`, domains `marketplace.visualstudio.com`, `vscode.blob.core.windows.net`, `update.code.visualstudio.com`. The firewall needs them because VS Code connects only after the firewall is up (`devcontainer.json`, `"waitFor": "postStartCommand"`); the domain set comes from `examples/stack/docker-desktop/node-vite/project-firewall.sh` lines 70-78 ("for VS Code extension marketplace access").
    - Check, after a container rebuild: have the extension's Codex edit a file and see whether VS Code opens the change as a before/after diff.
    - Check fails: remove both changes above, rebuild the container, and record the result here. Check passes: the user decides whether the extension stays, and the `AGENTS.md` rule "Every file change shows in VS Code as a before/after diff" gets its mechanism.
  - Attribution: Codex adds a `Co-authored-by: Codex <noreply@openai.com>` trailer and a PR-body "Generated with [Codex]" line through prompt instructions, switched by the server-side `commit_attribution_enabled`; no local config key exists. `.codex/hooks/coauthor-guard.sh`, run by `.codex/hooks.json` on `PreToolUse` for `Bash` and `apply_patch`, denies attribution text (Codex and Claude), identity overrides and file-fed commit messages; for patches it checks added lines only. Tests: `bash .codex/hooks/coauthor-guard.test.sh`, run through the `hooks.json` command. `AGENTS.md` Attribution points to the hook. Source: `codex-repo-setup/research/attribution.md`. (User, 2026-12-13)
    - The guard fails closed: `hooks.json` sets `"onFailure": "block"`, and the script exits `1` when `jq` is missing, so a crash, a timeout or a missing `jq` denies the call instead of letting it run unchecked. The Claude guard fails open because a commit still hits the `Bash(git commit *)` ask rule (`.claude/hooks/coauthor-guard.sh:11-13`, `.claude/settings.json:33-35`); Codex has no such rule. Recovery from a broken guard: fix the script, or disable the hook in `/hooks` (`codex-repo-setup/research/cli-surface.md`). Source: `codex-repo-setup/research/attribution.md`, Hooks (`onFailure`). (User, 2026-12-13)
  - Sandbox: keep Codex's sandbox and make it start with a custom seccomp profile on the Compose service: Docker's default profile plus the sandbox's `clone` flags, `mount`, `umount2` and `pivot_root`. Rejected: `danger-full-access`, which leaves file writes guarded only by hooks and `AGENTS.md`; the firewall limits network, not files. Source: `codex-repo-setup/research/sandbox.md`. (User, 2026-12-13)
  - Sandbox and approval: `.codex/config.toml` pins `default_permissions = ":workspace"`, `approval_policy = "on-request"` and `approvals_reviewer = "user"`, the 0.177.3 trusted-project defaults, so a Codex update cannot change them. Source: `codex-repo-setup/research/sandbox.md`, Startup defaults and approval. (User, 2026-12-19)
  - Shell writes: `.codex/hooks/shell-write-guard.sh`, run by `.codex/hooks.json` on `PreToolUse` for `Bash` with `"onFailure": "block"`, denies the shell writes `AGENTS.md` names (`sed -i`, `perl -i`, `awk -i inplace`, `tee`, `>`/`>>` to a file, `git restore`, `git checkout -- <path>`), so edits go through `apply_patch`. It sees only the command text: scripts that write and `write_stdin` pass. Tests: `bash .codex/hooks/shell-write-guard.test.sh`. Source: `codex-repo-setup/research/ide-diff.md`, Keeping Codex off shell writes. (User, 2026-12-19)
  - Claude's guards ported to Codex, each run by `.codex/hooks.json` on `PreToolUse` with `"onFailure": "block"` and tested through that wiring (`bash .codex/hooks/<name>.test.sh`). None of Claude's `allow` rules carry over: a Codex `allow` rule runs the command outside the sandbox with no prompt (`codex-repo-setup/research/sandbox.md`, Startup defaults and approval). (User, 2026-12-19)
    - `git-guard.sh` (`Bash`): denies what `.claude/settings.json` denies for git (bulk and forced `git add`, `push`, `pull`, `checkout`, `switch`, `merge`, `rebase`, `reset`, `clean`, `stash`, `branch`, `tag`, `clone`, `submodule`) plus every `fetch` and `remote update` except the exact `git fetch origin main` (`.claude/hooks/fetch-guard.sh`). Each command in a chain is judged on its own. It also denies every `git commit` the commit rule below cannot see: options before `commit`, a wrapper or nested shell, a variable set first, or a script Codex leaves unsplit (`$`, backticks, redirects, globs and the like outside single quotes).
    - `.codex/rules/default.rules`: `prefix_rule(pattern = ["git", "commit"], decision = "prompt")`, the Codex form of the `Bash(git commit *)` ask rule. It matches only a command that starts with `git commit` in a script Codex can split, hence the `git-guard.sh` check above. Check: `codex execpolicy check --rules .codex/rules/default.rules -- git commit -m x` returns `"decision": "prompt"` (run in this container, Codex CLI 0.177.3, 2026-12-19). Source: `codex-repo-setup/research/rules-and-patch-paths.md`.
    - `patch-root-jail.sh` (`apply_patch`): Codex form of `.claude/hooks/repo-root-jail.sh`, without its scratchpad exception. Resolves every `Add File`, `Update File`, `Delete File` and `Move to` path against the hook input's `cwd` and denies any outside the repo root; a patch with no readable path header is denied. Source: `codex-repo-setup/research/rules-and-patch-paths.md`, `apply_patch` paths.
    - `gh-guard.sh` (`Bash`): port of `.claude/hooks/gh-guard.sh`, the same allowlist, failing closed.
    - `env-file-guard.sh` (`Bash`, `apply_patch`): port of `.claude/hooks/env-file-guard.sh`. For patches it checks only the file-path header lines, so prose that mentions `.env` passes.
  - Volume ownership: the Dockerfile creates `/home/vscode/.codex` owned by `vscode`, so a new empty `codex-credentials` volume takes that owner. Without it the volume root is `root:root`. Source: `codex-repo-setup/research/volume-ownership.md`. (User, 2026-12-12)
- Open questions:
  - OPEN PROBLEM, needs its own fix: the three VS Code marketplace domains added to `.devcontainer/project-firewall.sh` for the temporary `openai.chatgpt` install let ANY extension be installed or updated in the container, not only `openai.chatgpt`. The firewall allows IPs per domain, not per extension (`.devcontainer/project-firewall.sh`, domain loop and `allowed-domains` rule). Gone if the check fails and the domains are removed. If the extension stays, this must be fixed before handover. (User, 2026-12-13)

## 4. Switching from Claude to Codex

When in the new repo's setup Claude stops working on it and Codex takes over, and what must be in place at that point.

- Facts:
  - Codex can start once Claude has verified its install, firewall domains and login, and wired in attribution, permissions and sandbox, and hooks. Source: section 3, Decisions (2026-12-12, 2026-12-13).
  - Without its sandbox, Codex can read and write everything in the container, including `.claude/` and credentials. The archive devcontainer mounts the `claude-credentials` volume at `/home/vscode/.claude`. Source: `docs/reference/codex.md` lines 13-15; archive `.devcontainer/devcontainer.json` line 35.
- Decisions:
  - Claude removes its setup from the new repo before handover: the Claude Code feature, `claude-credentials` mount, `CLAUDE_CONFIG_DIR`, `claude-onboarding`, and `api.anthropic.com` in the firewall (section 2, Facts). This is Claude's last task. Codex takes over after it. (User, 2026-12-12)
- Open questions:

## Sources

| Source | Checked | Used in |
|---|---|---|
| `docs/reference/codex.md` | 2026-12-12 | 1, 3, 4 |
| `AGENTS.md` | 2026-12-12 | 2, 3 |
| `docs/reference/codex-archive/README.md` | 2026-12-08 | 1, 2 |
| `docs/reference/codex-archive/` (all five files) | 2026-12-12 | 2, 3, 4 |
| `README.md`, `.claude/settings.json`, `docs/permissions/v3-no-coauthor.md`, `docs/notes-system.md`, `context/tree.md` | 2026-12-08 | 3 |
| `.claude/skills/memory/SKILL.md` | 2026-12-12 | 3 |
| `codex-repo-setup/research/docs-hosts.md` | 2026-12-12 | 3 |
| `codex-repo-setup/research/install.md` | 2026-12-12 | 3 |
| `codex-repo-setup/research/firewall-domains.md` | 2026-12-12 | 3 |
| `codex-repo-setup/research/login.md` | 2026-12-12 | 3 |
| `codex-repo-setup/research/volume-ownership.md` | 2026-12-12 | 3 |
| `codex-repo-setup/research/skills.md` | 2026-12-13 | 3 |
| `codex-repo-setup/research/config.md` | 2026-12-13 | 3 |
| `codex-repo-setup/research/cli-surface.md` | 2026-12-13 | 3 |
| `codex-repo-setup/research/ide-diff.md` | 2026-12-13 | 3 |
| `codex-repo-setup/research/ide-extension.md` | 2026-12-13 | 3 |
| `codex-repo-setup/research/attribution.md` | 2026-12-13 | 3 |
| `codex-repo-setup/research/sandbox.md` | 2026-12-19 | 3 |
| `codex-repo-setup/research/rules-and-patch-paths.md` | 2026-12-19 | 3 |
| `codex-repo-setup/research/ide-and-learn.md` | 2026-12-19 | 3 |
