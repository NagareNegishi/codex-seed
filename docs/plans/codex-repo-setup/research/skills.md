# Codex skills

Research for `docs/plans/codex-repo-setup.md`, section 3, `.claude/skills/` row: where Codex finds skills, their format, and how they are triggered. Checked 2026-12-13 against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`). Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3. Docs page: https://learn.chatgpt.com/docs/build-skills.

## Where Codex looks

- Repo: `.agents/skills/` in the working directory and each parent up to the repo root. Source: `codex-rs/ext/skills/src/host_roots.rs:233-249` (`for directory in cwd.ancestors() {`, `if directory == project_root {`).
- Repo, older path: `.codex/skills/` under project config folders. Source: `codex-rs/ext/skills/src/host_roots_tests.rs:310-346`.
- User: `$HOME/.agents/skills/`. `$CODEX_HOME/skills/` still loads for backward compatibility ("Deprecated user skills location"). Source: `codex-rs/ext/skills/src/host_roots.rs:151-172`.
- Machine: `/etc/codex/skills` on Linux, plus skills bundled with Codex. Source: build-skills page, "Where Codex loads local skills".

## Format

- `SKILL.md` with YAML front matter between `---` lines, then Markdown instructions. "The `SKILL.md` file must include `name` and `description`." Source: build-skills page, "Create a skill".
- Parser: `description` must be non-empty. A missing or blank `name` falls back to the folder name. Sources: `codex-rs/skills/src/parser.rs:30-85`; `codex-rs/ext/skills/src/loader/host.rs:397-406`.
- Optional: `metadata.short-description` (`codex-rs/skills/src/parser.rs:6-20`). UI metadata, invocation policy and tool dependencies go in a separate `agents/openai.yaml` (`codex-rs/skills/src/assets/samples/skill-creator/references/openai_yaml.md`).
- Limits:
  - `name`: 64 characters (`const MAX_NAME_LEN: usize = 64;`, `codex-rs/skills/src/parser.rs:4`).
  - `description`: shown in the catalog cut to 1,024 characters (`codex-rs/ext/skills/src/render.rs:23-28`). The bundled validator rejects longer ones (`codex-rs/skills/src/assets/samples/skill-creator/scripts/quick_validate.py:78-91`).
  - Catalog: 2% of the model context window by default, 8,000 characters if the window is unknown. `skills.max_context_tokens` sets it, up to 10,000 tokens. Source: `codex-rs/ext/skills/src/render.rs:178-204`.
  - Skill body injected on an explicit mention: 8,000 bytes, with a warning when cut. Sources: `codex-rs/ext/skills/src/render.rs:23-27`; `codex-rs/ext/skills/src/extension.rs:392-429`.

## Triggering

- Explicit: type `$skill-name` in the prompt, or pick it from `/skills` -> List skills. Sources: https://learn.chatgpt.com/docs/cli/slash-commands#use-skills-with-skills; `codex-rs/ext/skills/src/catalog_prompt.rs:9-13` ("If the user names a skill (with `$SkillName` or plain text)").
- Implicit: the catalog prompt tells Codex to use a skill when the task matches it.
- Feature `omit_skill_descriptions` is on by default (`default_enabled: true`, `codex-rs/features/src/lib.rs:2337-2342`). With it on, the catalog lists names without descriptions and the prompt matches on the name (`.replace("description shown above", "name shown above")`, `codex-rs/ext/skills/src/catalog_prompt.rs:86-102`; `codex-rs/ext/skills/src/render.rs:85-97`). `[features] omit_skill_descriptions = false` in `~/.codex/config.toml` turns it off.
- No opt-in needed for discovery or explicit use: `skills.include_instructions` defaults to `true`. Source: `codex-rs/core/src/config/mod.rs:4525-4529`.

## Explicit-only skills

- `<skill>/agents/openai.yaml` (an `agents/` folder beside `SKILL.md`) with `policy:` `allow_implicit_invocation: false` hides the skill from the model's catalog. `$name` still runs it. Sources: `codex-rs/skills/src/assets/samples/skill-creator/SKILL.md:32-43,90-101`; `codex-rs/skills/src/model.rs:22-28` (`.unwrap_or(true)`); `codex-rs/ext/skills/src/provider/host.rs:167-174` (`entry = entry.hidden_from_prompt();`); `codex-rs/ext/skills/src/render_dedup.rs:39-48`; `codex-rs/ext/skills/src/selection.rs:49-70` (`.find(|entry| entry.enabled && entry.name == name)`).
- `openai.yaml` fields read at runtime: `interface`, `dependencies`, `policy` (`allow_implicit_invocation`, `products`). Source: `codex-rs/skills/src/metadata.rs:36-58`.

## Tool restrictions

- No per-skill tool allowlist. The front-matter parser reads only `name`, `description` and `metadata.short-description`, and `openai.yaml` has no tool field. Tools follow the session's tool policy. Sources: `codex-rs/skills/src/parser.rs:6-51`; `codex-rs/skills/src/metadata.rs:36-58`; `codex-rs/core/src/tools/spec_plan.rs:176-213`.

## Long skills

- Implicit use: the catalog prompt tells Codex to "open and read its `SKILL.md` completely before taking task actions. If a read is truncated or paginated, continue until EOF." The 8,000-byte cap does not apply to that read. Source: `codex-rs/ext/skills/src/catalog_prompt.rs:26-32`.
- Explicit use: the skills extension cuts the injected text at 8,000 bytes (`truncate_main_prompt_contents`). Sources: `codex-rs/ext/skills/src/extension.rs:352-407`; `codex-rs/ext/skills/src/render.rs:25,1248-1254`.
- Reference files: "Link each reference from `SKILL.md` or another relevant resource and explain when it should be read." Source: `codex-rs/skills/src/assets/samples/skill-creator/SKILL.md:70-80`.

## Reloading and listing

- Skills refresh at session setup and on changes under watched roots during a session. "Codex detects skill changes automatically. If an update doesn't appear, restart Codex." Sources: build-skills page; `codex-rs/tui/src/chatwidget/session_flow.rs:318-322`; `codex-rs/tui/src/chatwidget/protocol.rs:330-332`; `codex-rs/app-server/src/skills_watcher.rs:113-168`.
- List: `/skills` -> List skills, or type `$` in the composer. The same menu has Enable/Disable Skills. Source: `codex-rs/tui/src/chatwidget/skills.rs:26-49,198-204`.
