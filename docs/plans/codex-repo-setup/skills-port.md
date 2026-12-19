# Porting skill text to Codex

Claude-only references in the Codex skill copies (`.agents/skills/`), and what each becomes. Inventory taken 2026-12-12 from `.agents/skills/**/*.md`, OWASP cheat-sheet cache excluded. Parent: `docs/plans/codex-repo-setup.md`, section 3, `.claude/skills/` row.

Not Claude references (no change): "hooks" in code-rules, frontend-design, responsive-layout, unit-tests (React hooks); `ClaudeParsingService` in simplify-audit (example file name); "plan mode" in unit-tests (the skill's own mode).

## Groups

| # | Reference | Codex replacement | Skills | Status |
|---|---|---|---|---|
| 1 | `.claude/skills/...` paths; comment-audit skips `.claude/` | `.agents/skills/...`; comment-audit skips `.agents/` and `.codex/` | comment-audit, github-issue-creator, pr-draft, main-sync, owasp-guard, owasp-scan, owasp-update, responsive-layout, simplify-audit, unit-tests | Done |
| 2 | `/name` invocation | `$name` (`research/skills.md`, Triggering). simplify-audit's pointer to Claude's built-in `/simplify` is dropped | comment-audit, label-setup, issue-publish, pr-publish, main-sync, owasp-guard, owasp-scan, owasp-update, responsive-layout, simplify-audit, unit-tests | Done |
| 3 | `CLAUDE.md` | `AGENTS.md` | dependency-upgrade, simplify-audit, build-orchestration, memory | Done |
| 4 | Claude tool names: WebFetch/WebSearch (browser-relay-verification); "per Bash call", "through Edit/Write" (main-sync); "Read limit" (read); Read with `limit: 30`, Glob (responsive-layout, simplify-audit, unit-tests); `allowed-tools` front matter (owasp-scan, owasp-update); "Claude" as the agent (browser-relay-verification, plan-product); `$CLAUDE_PROJECT_DIR` (memory) | `web.run`; "per shell call (`exec_command`)", "through `apply_patch`"; "too long to read in one go"; "first 30 lines (`head -n 30`)", "List"; `allowed-tools` dropped, owasp-scan body says "Read files only; run no commands"; "the agent"; `"$(git rev-parse --show-toplevel)"`. Source: `research/tools.md` | as listed | Done |
| 5 | Skills about Claude Code itself: ide-selection-guard (Claude Code IDE extension selection), learning-mode-coding ("Claude Code", `/learn` trigger) | ide-selection-guard: triggers on the `# Context from my IDE setup:` block, warns with the off switch (`/ide off` in the CLI, `/ide-context` in the extension); `SendFeedback` step and drafts dropped (`feedback.enabled = false`). learning-mode-coding: front-matter `name: learn` (folder unchanged), trigger `$learn`, `$learn <topic>`, `$learn off`; "Codex"; shell commands named as `exec_command`. Source: `research/ide-and-learn.md` | ide-selection-guard, learning-mode-coding | Done |
| 6 | Subagents, `SendMessage`, hooks, `settings.json`: build-orchestration (subagents, `route-guard.sh`, `.claude/scripts/agent-worktree.sh`), simplify-audit (spawns `simplicity-adviser`), git-commit (`coauthor-guard.sh`), memory (`memory-path-guard.sh`, `settings.json`) | Depends on section 3 rows: `.claude/agents/` (subagents) and `.claude/hooks/` (hooks) | build-orchestration, simplify-audit, git-commit, memory | Needs research |
