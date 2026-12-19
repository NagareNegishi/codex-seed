<!-- Template skeleton. Replace every <placeholder>.
     Delete sections that do not apply. -->

**First task**: verify the items in `docs/plans/codex-repo-setup.md`, section 3,
table "Codex verifies in the new repo". Record each result in that section as
the plan's rules say.

**Skill work**: before polishing or adding a skill in `.agents/skills/`, read
the authoring/polish guide for this tree (not yet written - TBD).

**Config work**: changes to `.codex/config.toml` (MCP servers, approval/sandbox
policy, hooks) must cite the relevant developers.openai.com / learn.chatgpt.com
docs and get user sign-off before writing.

**Attribution**: never add Codex or OpenAI as author, co-author
(`Co-Authored-By`), or contributor in anything that goes to git - commits,
merges, tags, PRs. Enforced by a PreToolUse hook (`.codex/hooks.json`,
`.codex/hooks/coauthor-guard.sh`); policy: `docs/permissions/v3-no-coauthor.md`.

**Session notes and memory**: Codex equivalent of `docs/notes.md` and the
`memory/` store not yet decided - TBD; see `docs/plans/codex-repo-setup.md`,
section 3.

**Codebase notes**: `<codebase-notes-index>` indexes how the project works.
Read the note for an area before changing it. Fix the note if the change makes it wrong.

**Doc voice**:
- Planning or exploring options: keep intention and reasoning.
- Settling, or writing for a future session or reader: cut to the minimum.
- Docs addressed to Codex: write directives, not prose.

**Response style**:
- Answer only what was asked. No preamble, postamble, or summary of what you just did.
- Default concise; match answer length to question length.
- No hedging words (may/might/could/possibly). Verify the claim, or drop it and
  say in one line what could not be verified.
- Ask clarifying questions as plain text; do not use an interactive picker.
- Verify version numbers, pricing, and API signatures against official docs, not memory.
- Scope discipline (YAGNI): understand the real goal, then make the smallest change that meets it.

## Project Overview

<One paragraph: what the app does.>

- **Backend**: <framework + version> (`<backend-dir>/`)
- **Frontend**: <framework + version> (`<frontend-dir>/`)
- **Database**: <database + access layer>
- **Test project**: <test framework> (`<test-dir>/`)

The dev environment runs in a Dev Container (`.devcontainer/`).

## Docs

- `CONTEXT.md` + `context/` - fast-orientation index (parts, seams, invariants,
  direction), citation-per-line, pulled on demand. Not a source of truth - see
  `CONTEXT.md` for the convention and which file to read per task.
- `docs/progress.md` - read at session start; update after each major feature completes.
- `docs/plans/` - per-feature product plan/decision files; read only the relevant file when working on a feature.
- `docs/skills/` - plan/decision docs for the skill tooling itself (authoring guide + per-skill decision logs). Kept out of `docs/plans/` so product plans don't mix with tooling meta-docs.

## Reusables

`reusables/` holds portable React/TypeScript pieces to copy into projects:
`component/` (app components), `shadcn/` (shadcn/ui primitives), `util/` (helpers
and hooks). Check here before writing a new component or util; not part of any build.

## Commands

### Backend (from `<backend-dir>/`)

```bash
<run command>
```

### Tests (from repo root or `<test-dir>/`)

```bash
<test command>
<single-test filter command>
```

### Frontend (from `<frontend-dir>/`)

```bash
<dev server command>    # <dev URL>
<build command>
```

## Configuration

### Backend

<Config file or env vars. One line per key: name - what it does, whether the app
fails fast without it.>

### Frontend

<Env vars, e.g. API base URL and which file sets it.>

## Architecture

### Backend

<One line per layer: where controllers/routes live, how data access works, which
concerns go through service abstractions. List models/DTOs only if their shape is
not obvious from the code.>

### Frontend

<Data flow in one line, e.g. pages → hooks → services → API. Routing table.
Path aliases.>

### Tests

<How tests are isolated (in-memory DB, mocks), anything a new test must set up.>

## Skills

- When writing or editing code: follow the code-commenting and code-discipline
  equivalents for this tree (not yet written - TBD).
- When working on UI or styling: follow the frontend-design equivalent for this
  tree (not yet written - TBD).
- When committing: follow the git-commit equivalent for this tree (not yet
  written - TBD) - Conventional Commits, atomic commits, `feat`/`fix` need an
  issue ref.
<other skill pointers>

## Non-negotiable rules

- Don't use interactive preference pickers for open-ended architecture, design, or stack decisions, only for genuinely simple, discrete preference picks. For anything with real tradeoffs, lay out the options and a recommendation in plain text and let the user redirect.

- Read docs before probing - absolute. Verify from docs/,.devcontainer/, CI, or prior output; never inspect package or binary internals or run a throwaway script to find out.

- No em dash, ever: use - instead.

- No AI-clichéd wording, anywhere - write like a person would.

- Answer a yes/no question with "Yes" or "No" first, then the reason. Never "Partly" or any in-between opener; if the answer splits, say which part is yes and which is no.

- Never write or edit outside `/workspaces/<root>` (scratchpad excepted).

- Before offering or using any tool, interpreter or library, quote its line from `<container-tools-doc>`. Not listed: say "not available in this container" and stop. Never offer to install it or work around it.

- "Read" from the user means the read-skill equivalent for this tree (not yet
  written - TBD): read the whole file, never a grep or partial scan.

- Do what is clearly left undone; never report it as a leftover. Verify what is unverified, or say nothing about it. Never raise noise (doubts, risks, "I didn't touch X").

- Before raising an issue, gap, conflict or unverified claim (in chat, a plan or any doc):
  1. Read every doc for the area in full (`docs/`, `<codebase-notes-dir>`, the plan) - docs only, no code. Judge again: if the docs settle it, drop it.
  2. Only if it still stands, read the related code and tests in full. Judge again: if they settle it, drop it.
  3. Raise it only if it survives both steps, citing the doc and code lines that support it.
  One doc or code file read alone is never grounds to raise anything.

- Every file change shows in VS Code as a before/after diff the user can
  review. This is about seeing the change in the IDE, not an approval prompt.
  Never change a file through shell commands (`sed -i`, `awk`, `perl -i`, `tee`,
  `>` / `>>` redirects, `git checkout`/`git restore` on a file, or any script
  that writes). Shell writes are blocked by `.codex/hooks/shell-write-guard.sh`;
  the VS Code diff mechanism is not yet verified - TBD.

- Never put real IDs or secrets in tracked or published text (tests, docs, commits, PRs, issues). Use made-up placeholders like `G-TEST123ABC`. A real non-secret ID may live only in local files: `<local-only paths, e.g. ignored drafts, memory/>`.

- Never trigger the `/import` command in this repo. It is the only documented
  path by which Codex reads another agent's config (e.g. Claude's `.claude/`
  or `CLAUDE.md`), and this repo keeps Claude and Codex setups fully separate.
  A hook-based enforcement will be added later if Codex supports blocking it.

## Response style

- Answer only what was asked. No preamble, postamble, or summary of what you just did.
- Default concise; match answer length to question length.
- No hedging words (may/might/could/possibly). Verify the claim, or drop it and say in one line what could not be verified.
- Verify version numbers, pricing, and API signatures against official docs, not memory.
- Scope discipline (YAGNI): understand the real goal, then make the smallest change that meets it.
