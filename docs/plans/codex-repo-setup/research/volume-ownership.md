# Named volume ownership

Research for `docs/plans/codex-repo-setup.md`, section 3: who owns the root of a new named volume mounted at `/home/vscode/.codex`, and how to make it writable by `vscode`. Checked 2026-12-12 against Docker Engine (Moby) `docker-v29.1.3`, default `local` driver, rootful Linux.

## New, empty volume over an image directory

- Contents are copied: "By default, content at the target destination gets copied into a mounted volume if empty." Source: https://docs.docker.com/engine/storage/volumes/#options-for---mount
- The volume root takes the image directory's UID, GID and mode, even when the directory is empty: the copy runs `os.Chmod(dst, stat.Mode())` and `copyFileInfo` (`os.Lchown(name, int(st.Uid), int(st.Gid))` on Linux) before reading entries. Sources: https://raw.githubusercontent.com/moby/moby/docker-v29.1.3/daemon/container/container_unix.go; https://raw.githubusercontent.com/moby/moby/docker-v29.1.3/vendor/github.com/containerd/continuity/fs/copy.go; https://raw.githubusercontent.com/moby/moby/docker-v29.1.3/vendor/github.com/containerd/continuity/fs/copy_linux.go

## Compose and devcontainer.json mounts

- Compose copies by default: `volume.nocopy` is the "Flag to disable copying of data from a container when a volume is created." Source: https://docs.docker.com/reference/compose-file/container-spec/#long-syntax-5
- devcontainer.json `mounts` "accepts the same values as the Docker CLI `--mount` flag". Source: https://raw.githubusercontent.com/devcontainers/spec/main/docs/specs/devcontainerjson-reference.md
- In a Compose-backed dev container, the Dev Containers CLI writes `mounts` into the generated service's `volumes` (`convertMountToVolume(m)`). Source: https://raw.githubusercontent.com/devcontainers/cli/main/src/spec-node/dockerCompose.ts

## Image directory absent

- The volume root stays `root:root`: `populateVolume` returns on `os.IsNotExist(err)`, leaving the local driver's `user.MkdirAllAndChown(v.path, 0o755, r.rootUID, r.rootGID)`. Docker: "a Docker volume is created with root ownership". Sources: https://raw.githubusercontent.com/moby/moby/docker-v29.1.3/daemon/create_unix.go; https://raw.githubusercontent.com/moby/moby/docker-v29.1.3/daemon/volume/local/local.go; https://docs.docker.com/compose/how-tos/lifecycle/

## Volume that already holds data

- A later Dockerfile ownership change has no effect: copy-up returns early when the volume has entries (`if len(dstList) != 0`). An existing volume that is still empty gets copy-up again. Sources: https://raw.githubusercontent.com/moby/moby/docker-v29.1.3/daemon/container/container_unix.go; https://docs.docker.com/engine/storage/volumes/#mounting-a-volume-over-existing-data
