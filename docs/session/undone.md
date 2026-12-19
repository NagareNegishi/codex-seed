# Undone

Claude-side work that is not done yet. The baton always points here.

- One line per item, with a pointer to its source.
- When an item is done, delete its line and record the result in the doc it
  belongs to: a Decision in the plan, or a research doc.
- Work top to bottom. A container rebuild ends the Claude session: finish every
  "Before the rebuild" item first.

## Codex handover (`docs/plans/codex-repo-setup.md`)

### Before the rebuild

- Codex versions of Claude's git, `gh` and `.env` rules (`.claude/settings.json`) and the hooks `fetch-guard`, `gh-guard`, `env-file-guard`, `probe-guard` and `repo-root-jail`. Source: plan, section 3, permissions row.
- Skills-port groups 5 and 6. Source: `docs/plans/codex-repo-setup/skills-port.md`.

### After the rebuild (one rebuild covers both checks)

- Seccomp profile (`.devcontainer/seccomp-codex.json`, `docker-compose.yml` `security_opt`), committed, not yet tested. Run `codex sandbox --permission-profile :workspace -- /bin/true`: silent exit 0 means the sandbox starts; record the result in `research/sandbox.md` and plan section 3. If the container fails to start, remove the `security_opt` lines from `docker-compose.yml` on the host and rebuild. Source: plan, section 3, Decisions, Sandbox.
- Extension diff check. Source: plan, section 3, Decisions, Codex VS Code extension.
- Marketplace-domain problem, settled by the extension check. Source: plan, section 3, Open questions.

### Last

- Claude removes its setup. Source: plan, section 4.
