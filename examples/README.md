# Examples

Two groups of real files from working projects:

- `stack/` — `.devcontainer/` setups, in `docker-desktop/` (as they ran on
  Docker Desktop) and `wsl/` (edited for the WSL side, reference only and
  untested). Pick one, merge its pieces into the seed's `.devcontainer/`
  placeholders. See the root `README.md` ("Instantiation checklist") for the
  merge steps, and `stack/README.md` for what each folder contains.
- `cicd/` — GitHub Actions pipelines (test gates, deploy, dependency
  updates). See `cicd/README.md`.

Neither group is wired into anything — copy what a new project needs, delete
the rest.
