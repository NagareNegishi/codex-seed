# Examples

Dev-container setups, split by where the repo and Docker live:

- `docker-desktop/`: the setups as they ran, with the repo on `C:\` and Docker
  Desktop. Real files from working projects, kept as they were. See its
  `README.md` for what each stack holds.
- `wsl/`: the same stacks edited for a repo on the WSL filesystem with Docker
  Engine in WSL. **Reference only, never tested on the WSL side.** See its
  `README.md` for what changed.

Pick the folder that matches the host, then a stack inside it. See the root
`README.md` ("Instantiation checklist") for the merge steps. Background on the
two setups: `docs/reference/host-setup-history.md`.

## `browser-extension/` is not a dev-container stack

That folder holds Kajitor's Manifest V3 extension build (esbuild + TypeScript
+ vitest) — a reference for adding a browser extension *alongside* an
existing web app, not a container setup. Nothing in it merges into
`.devcontainer/`. See its own `README.md`.
