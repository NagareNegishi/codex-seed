# IDE context and `/learn` in Codex

Research for `docs/plans/codex-repo-setup/skills-port.md`, group 5: the Codex facts needed to port `ide-selection-guard` (editor context attached to prompts) and `learning-mode-coding` (`/learn` trigger, teaching mode). Checked 2026-12-19, through the browser relay, against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`), VS Code extension `openai.chatgpt` release `26.51209.41427` and the official Codex docs. Source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3 unless marked VSIX.

VSIX: the Linux x64 package, https://openai.gallery.vsassets.io/_apis/public/gallery/publisher/openai/extension/chatgpt/26.51209.41427/assetbyname/Microsoft.VisualStudio.Services.VSIXPackage?targetPlatform=linux-x64. Paths are inside the package.

## CLI: `/ide`

- Session flag, off at start. Sources: `codex-rs/tui/src/chatwidget/ide_context.rs:7-11`; `codex-rs/tui/src/chatwidget/constructor.rs:286` (`ide_context: IdeContextState::default(),`).
- While on, every message sent gets fresh IDE context: "Fetches fresh IDE context for the outgoing user turn and folds it into the prompt." On-message: "Future messages will include your current IDE selection and open tabs." Sources: `codex-rs/tui/src/chatwidget/ide_context.rs:66-76`, `:106`; `codex-rs/tui/src/chatwidget/input_submission.rs:502`.
- `/ide` toggles; `/ide on`, `/ide off`, `/ide status` set or show it ("Usage: /ide [on|off|status]"). Sources: `codex-rs/tui/src/chatwidget/ide_context.rs:34-62`; `codex-rs/tui/src/chatwidget/slash_dispatch.rs:630-632`, `:936-938`.
- If the IDE can't be reached, it switches back off ("IDE context could not be enabled."). A failed fetch skips one message ("IDE context was skipped for this message."). Source: `codex-rs/tui/src/chatwidget/ide_context.rs:83`, `:117-122`.

## Text the model sees

Markdown headings, no XML wrapper. Source: `codex-rs/tui/src/ide_context/prompt.rs` unless noted.

| Part | Format string | Lines |
|---|---|---|
| Outer heading | `"# Context from my IDE setup:\n{ide_context_section}"` | 111-113 |
| Active file | `"\n## Active file: {}\n"` | 30-31 |
| Selection range(s) | `"\n## Active selection range:\n"`, `"\n## Active selection ranges:\n"` | 50, 52 |
| Range line | `"- {}: line {start_line}, column {start_column} to line {end_line}, column {end_column}\n"` | 61 |
| Selected text | `"\n## Active selection of the file:\n"` | 71 |
| Selection cut | `"\n[Selection truncated to {MAX_ACTIVE_SELECTION_CHARS} characters.]\n"` (40,000) | 7, 76 |
| Open tabs | `"\n## Open tabs:\n"`, `"- {}: {}\n"`, `"[{omitted_tabs} open tabs omitted.]\n"` (100 tabs, 20,000 characters) | 8-9, 84, 92, 104 |
| Before the user's text | `"## My request for Codex:"`, joined as `format!("{context_text}\n{PROMPT_REQUEST_BEGIN}\n")` | `codex-rs/tui/src/user_prompt.rs:8-11` |

- Test example: `"# Context from my IDE setup:\n\n## Active file: src/lib.rs\n\n## Active selection of the file:\nfn selected() {}\n## Open tabs:\n- lib.rs: src/lib.rs\n- main.rs: src/main.rs\n"`. Source: `prompt.rs:209-216`.
- No diagnostics section: the renderer handles only the active file, selection and open tabs. Sources: `prompt.rs:26-115`; `codex-rs/tui/src/ide_context.rs:16-32`.
- Selected text goes in as is, so it can contain the same headings. Source: `prompt.rs:71`.

## VS Code extension

- Open files are included automatically: "The IDE extension automatically includes your open files as context." Selected lines are added by "Add to Codex Thread". Source: https://learn.chatgpt.com/docs/prompting.
- Automatic IDE context is on by default: `ep=(0,D.m3)("composer-auto-context-enabled",!0)`. Source: VSIX `extension/webview/assets/async/52605.f7d12f4282.js:38`.
- What it includes: "Include current selection, open files, and other context from your IDE". Source: VSIX `extension/webview/assets/async/405566.0c7afa2c71.js:1`.
- Off switch: `/ide-context`, "Turn automatic IDE context on or off.", or the composer's IDE context control ("Turn off IDE context"). Sources: https://learn.chatgpt.com/docs/developer-commands?surface=ide; VSIX `extension/webview/assets/async/405566.0c7afa2c71.js:1-3` (`id:"ide-context"`).
- No `settings.json` property for it. The full list under `contributes.configuration.properties`: `chatgpt.commentCodeLensEnabled`, `chatgpt.cliExecutable`, `chatgpt.openOnStartup`, `chatgpt.followUpQueueMode`, `chatgpt.composerEnterBehavior`, `chatgpt.reviewDelivery`, `chatgpt.localeOverride`, `chatgpt.runCodexInWindowsSubsystemForLinux`. Source: VSIX `extension/package.json:103-171`, identical to https://openai.gallery.vsassets.io/_apis/public/gallery/publisher/openai/extension/chatgpt/26.51209.41427/assetbyname/Microsoft.VisualStudio.Code.Manifest.
- Same headings as the CLI: `# Context from my IDE setup:`, `## Active file:`, `## Active selection of the file:`, `## Open tabs:`. Source: VSIX `extension/out/extension.js:1351-1358`.

## Slash commands Codex doesn't know

- `/learn`, `/learn rust` and `/learn off` are rejected in the TUI with "Unrecognized command '/{name}'. Type "/" for a list of supported commands." Nothing reaches the model and the text stays in the composer. The command name ends at the first space. Sources: `codex-rs/tui/src/bottom_pane/chat_composer.rs:3193-3215`; `codex-rs/tui/src/bottom_pane/prompt_args.rs:10-19`; `codex-rs/tui/src/bottom_pane/chat_composer/slash_input.rs:83-90`.
- No custom slash commands: the resolver checks built-in commands and service-tier commands only, and the source has no `~/.codex/prompts` handling. The docs still describe `/prompts:<name>` but call it deprecated: "Custom prompts are deprecated. Use skills for reusable instructions that Codex can invoke explicitly or implicitly." Sources: `codex-rs/tui/src/bottom_pane/slash_commands.rs:19-22`, `:134-153`; https://learn.chatgpt.com/docs/custom-prompts.
- `/presets`: "run or save reusable prompts and slash commands", in numbered slots 1-9 and 0 stored in `config.toml`. Sources: `codex-rs/tui/src/slash_command.rs:140`; `codex-rs/tui/src/chatwidget/quick_dials.rs:57-81`; `codex-rs/config/src/types.rs:891-899`.

## `$learn`

- A skill named `learn` is valid: the only name checks are non-empty and at most 64 characters. Source: `codex-rs/skills/src/parser.rs:4`, `:64-95`.
- `$learn` matches it. The name ends at the first character outside `[A-Za-z0-9_:-]`, so `$learn rust` and `$learn off` select `learn`. The rest of the message reaches the model unchanged, and the skill text is added as a separate `<skill>` item. Sources: `codex-rs/skills/src/mentions.rs:41`, `:129-139`; `codex-rs/ext/skills/src/fragments.rs:105`, `:124-126`; `codex-rs/skills/src/selection_tests.rs:79-87`.
- A `$learn` mention is skipped if two enabled skills, or a skill and a connector, share the name. Sources: `codex-rs/skills/src/selection.rs:181-193`; `codex-rs/skills/src/selection_tests.rs:226-240`.

## Teaching mode

- None built in. Collaboration modes are `Default` and `Plan` only ("Known mode names are Default and Plan."). Personality values `friendly` and `pragmatic` "no longer select a style". Sources: `codex-rs/protocol/src/config_types.rs:345-349`, `:687-706`; `codex-rs/collaboration-mode-templates/templates/default.md:5`; `codex-rs/config/src/config_toml.rs:425-426`.
