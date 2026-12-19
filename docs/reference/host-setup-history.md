# Host setup history

Repos built from the seed first ran on Windows (`C:\`) with Docker Desktop.
From 2026-12-18 they move to the WSL filesystem, then to Docker Engine in WSL.

Why: the container sees a `C:\` repo through a 9p bind mount. A Cove test run
spent about 65 s transforming files on 9p against 11 s on ext4. Docker says
bind mounts from the Linux filesystem are much faster (source 1).

## Windows side (until 2026-12-18)

- Repo on `C:\`, opened in VS Code on Windows, containers run by Docker Desktop.
- Workspace mount is 9p (`df -T /workspaces/<repo>` shows `9p`).
- Compose workspace mounts carry `:cached`.
- Node frontends put `node_modules` on named volumes to keep it off 9p, with a
  `chown` or setup script because new volumes start root-owned.
- Codex login in the `codex-credentials` volume, signed in from WSL and copied
  in from a Windows command prompt (`codex-wsl-credential-extraction.md`).
- Windows git needs `core.autocrlf input` so `.sh` files keep LF
  (`new-machine-setup.md`).
- `Dev Containers.md` and `new-machine-setup.md` describe this side.

Snapshot: `examples/stack/docker-desktop/`, and commit `f4f4042` for the seed's
own `.devcontainer/`.

## WSL side (from 2026-12-18)

- Repo at `~/REPOS/<repo>` in the Ubuntu distro. Keep the folder name: the
  workspace is `/workspaces/${localWorkspaceFolderBasename}`.
- Run git, npm and tests only in WSL or the container. Keep line endings
  consistent across Windows, WSL and containers (source 7).
- From Windows, only browse: `\\wsl.localhost\Ubuntu\home\<user>\REPOS\` in
  File Explorer, pinned to Quick Access. That path is slow 9p (source 6).
- No `:cached`, no `node_modules` named volumes or the scripts behind them.
- Docker Desktop's interface is replaced by the VS Code Container Tools
  extension (`ms-azuretools.vscode-containers`), installed in a VS Code window
  connected to WSL (source 5).

Snapshot: `examples/stack/wsl/` (reference only, never tested).

## Order

1. Move every repo while still on Docker Desktop, one at a time.
2. Switch all repos to Docker Engine in WSL at once. Never run both Dockers
   together (source 2).
3. Remove Docker Desktop last.

## Move a repo while on Docker Desktop

Run one command at a time; on any mismatch, stop. The `C:\` copy stays intact.
Needs the VS Code **WSL** extension on Windows. `<win>` is the Windows path as
`/mnt/c/...`.

Before, in the repo's container:

- Remove from `.devcontainer/` whatever only kept files off `C:\`: named
  volumes over dependency folders and the scripts or `postCreateCommand`
  entries behind them. Note the install commands they ran, in order.
- Check every named volume (`mounts`, compose `volumes:`, features such as
  Docker-in-Docker). Export any data not rebuildable from git, a remote or a
  sign-in: removing Docker Desktop destroys all volumes (source 9).
- Drop `:cached` from the workspace mount.

Move:

1. Stop dev servers, exit Codex, note `git status` (branch and files),
   `exit` every terminal, **File > Close Remote Connection**, close the window.
   Don't open the `<win>` copy again.
2. In Ubuntu (`wsl` from PowerShell):
   - `ls -A <win>` lists the repo, including `.devcontainer` and `.git`.
   - `ls -A ~/REPOS/<repo>` gives `No such file or directory`.
   - `cp -a <win> ~/REPOS/<repo>`
   - `find <win> | wc -l` equals `find ~/REPOS/<repo> | wc -l`.
   - `cd ~/REPOS/<repo> && git status` matches step 1.
   - `code .` opens a window showing `WSL: Ubuntu`.
3. In that window: **Dev Containers: Rebuild Container**, then:
   - `df -T /workspaces/<repo>` is not `9p`.
   - `git status` matches step 1.
   - `codex` starts.
   - Run the noted install commands in order.
   - The repo's checks pass and its dev server starts.

## Move a repo after the Docker Engine switch

No old container to stop. Copy as in step 2 above, but take the baseline
`git status` in Ubuntu after the copy. Rebuild, check `df -T`, `git status` and
`codex`. Then make the `.devcontainer/` changes with that
container's Codex, rebuild again, run the install commands, checks and dev
server.

## Switch to Docker Engine in WSL

1. Turn off Docker Desktop's WSL integration for the distro (Settings >
   Resources > WSL Integration) and quit Desktop (source 2).
2. Check systemd is on in the distro, otherwise `dockerd` doesn't start on its
   own (sources 3, 4). If off: `[boot]` `systemd=true` in `/etc/wsl.conf`, then
   `wsl.exe --shutdown`.
3. Install Docker Engine from Docker's apt repository, then the Linux
   post-install steps (source 8).
4. Rebuild each devcontainer and sign in to Codex again
   (`codex-wsl-credential-extraction.md`): Desktop's volumes, including
   `codex-credentials`, don't carry over.
5. Install Container Tools in a WSL window; check it lists containers from
   more than one repo.
6. In each repo: `df -T` not `9p`, `git status` clean, checks pass.
7. Back up the distro with `wsl --export` (source 10), then uninstall Docker
   Desktop.

## Sources

Checked 2026-12-18.

1. https://docs.docker.com/desktop/features/wsl/best-practices/ - "Performance is much higher when files are bind-mounted from the Linux filesystem, rather than accessed from the Windows host filesystem."
2. https://docs.docker.com/desktop/features/wsl/ - Engine alongside Desktop in one distro: "Running both can cause conflicts." Integration is set per distro.
3. https://code.visualstudio.com/remote/advancedcontainers/docker-options - Docker installed in WSL works through the WSL extension; without systemd, `dockerd` won't start automatically.
4. https://learn.microsoft.com/en-us/windows/wsl/systemd - "Systemd is now the default for the current version of Ubuntu".
5. https://marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-containers and https://code.visualstudio.com/docs/remote/faq - "By default, the Container Tools extension will run remotely."
6. https://learn.microsoft.com/en-us/windows/dev-environment/wsl-interop - Windows reading Linux files: "Slow (cross-filesystem 9P protocol) | Use for occasional file access, not tight loops".
7. https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-git - "be sure to set up consistent line endings."
8. https://docs.docker.com/engine/install/ubuntu/ and https://docs.docker.com/engine/install/linux-postinstall/
9. https://docs.docker.com/desktop/uninstall/ - "Uninstalling Docker Desktop destroys Docker containers, images, volumes, and other Docker-related data local to the machine".
10. https://learn.microsoft.com/en-us/windows/wsl/basic-commands - `wsl --export` "Exports a snapshot of the specified distribution as a new distribution file."
