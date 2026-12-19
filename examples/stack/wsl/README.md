# Examples, WSL side

> **Reference only.** Every folder here was generated from the matching folder in
> `../docker-desktop/` for a repo on the WSL filesystem (`~/REPOS/<repo>`) with
> Docker Engine in WSL. None of it has been tested on the WSL side. Check each
> piece against a working container before relying on it.

Same stacks, same merge steps as `../docker-desktop/README.md`. Only the parts
that existed to work around the Windows `C:\` bind mount (9p) changed:

| Change | Stacks |
|---|---|
| No `:cached` on the workspace mount | all |
| No `node_modules` named volumes; `postCreateCommand` installs straight into the repo | `node-supabase/`, `python-postgres/` |
| `setup-node-modules.sh` removed (it only chowned and filled those volumes) | `node-supabase/` |
| Commented-out optional `frontend-node-modules` mount removed | `dotnet-postgres/` |

Everything else is copied unchanged apart from the reference-only note at the top
of each file.

Why the move and what changed on the host: `docs/reference/host-setup-history.md`.
