# Examples

Most subfolders are one working project's real `.devcontainer/` files,
unmodified. Pick the stack that matches, merge its pieces into the seed's
`.devcontainer/` placeholders per that folder's own `README.md`, then delete
the folders you didn't use. See the root `README.md` ("Instantiation
checklist") for the merge steps.

| Stack | Source project | Base image | Services | Notable |
|---|---|---|---|---|
| `cpp/` | DJ-App | `devcontainers/cpp` + JUCE 8.0.12 baked in | `app` only | GUI runs on host, no forwarded ports; shows the "bake a pinned framework into the image" pattern |
| `dotnet/` | company-verification service | `devcontainers/dotnet` | `app` only, no db | `.env.example` for app-specific secrets; firewall includes two external APIs (NZ/AU company registries) as a template for whitelisting your own |
| `dotnet-postgres/` | Job-Application-Tracker | `devcontainers/dotnet` + `postgresql-client` | `app` + `db` (postgres) | React frontend; has its own `reference/` subfolder (ASP.NET Core, ASP.NET Identity docs) |
| `node-vite/` | expense-splitter | `devcontainers/base:ubuntu-22.04` + node feature | `app` only, no db | Frontend-only; Vite dev server on port 5173 |
| `python-postgres/` | kajitor-py | `devcontainers/python:3-3.14-trixie` + `uv` (copied from Astral's image) | `app` + `db` (postgres) | React frontend; FastAPI/SQLAlchemy/Alembic backend; the Python rebuild of `dotnet-postgres`'s source project |
| `static-site/` | static demo site | seed `Dockerfile` + `python3` | `app` only, no db | `python3 -m http.server`; firewall without the Docker-in-Docker parts; project name, port and timezone are placeholders |
| `node-supabase/` | private monorepo | seed `Dockerfile` as is | `app` only (Supabase runs in Docker-in-Docker) | Docker-in-Docker firewall variant, per-package node_modules volumes, isolated mount; project names are placeholders |

Every folder above leaves project-specific values in place (names, timezones,
app-specific domains/keys) — its `README.md` lists exactly which ones to
replace.

## Claude Code lines

These files come from projects that ran Claude Code, so they still carry its
setup: the `claude-code` feature, the `claude-credentials` volume,
`CLAUDE_CONFIG_DIR`, `NODE_OPTIONS`, the `claude-onboarding` step and
`api.anthropic.com` in the firewall. Don't merge those. The seed's Codex setup
replaces them.

`static-site/` and `node-supabase/` ship whole files, not fragments. If you
copy one over the seed's file, take the Claude lines out and keep the seed's
Codex pieces: the `codex-credentials` mount and volume, `CODEX_HOME`, the
`codex-install` and `codex-config` steps, the vscode-owned Codex home in the
`Dockerfile`, and `chatgpt.com` and `auth.openai.com` in the firewall.

## `browser-extension/` is not a dev-container stack

That folder holds Kajitor's Manifest V3 extension build (esbuild + TypeScript
+ vitest) — a reference for adding a browser extension *alongside* an
existing web app, not a container setup. Nothing in it merges into
`.devcontainer/`. See its own `README.md`.
