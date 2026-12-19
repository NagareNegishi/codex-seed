# Codex sandbox in the dev container

Research for `docs/plans/codex-repo-setup.md`, section 3, permissions row: what the Codex Linux sandbox needs, whether it starts in this container, and what happens when it doesn't. Checked 2026-12-13, through the browser relay, against tag `rust-v0.177.3` (commit `58a34cdec07973026e933ce8ee6d436df11d22b9`), Moby `docker-v29.0.0` and `docker-v29.10.0`, and the official Codex and Docker docs. Codex source paths are relative to https://github.com/openai/codex/tree/rust-v0.177.3. Moby profile path: `vendor/github.com/moby/profiles/seccomp/default_linux.go` at https://github.com/moby/moby.

Container as configured: Compose service, `cap_add` `NET_ADMIN` and `NET_RAW` only, no `security_opt`, no `bubblewrap` package (`.devcontainer/docker-compose.yml`, `.devcontainer/Dockerfile`).

## Result

With Docker's default seccomp profile and only `NET_ADMIN` and `NET_RAW` added, the sandbox cannot start: Docker blocks the namespace-creating `clone` that `bwrap` uses, before the command runs. Installing Debian's `bubblewrap` does not change that. Sources: `codex-rs/vendor/bubblewrap/bubblewrap.c:3090-3098`, `:3148-3162`; Moby `docker-v29.0.0` profile lines 593-647.

## Which `bwrap` Codex uses

- First eligible system `bwrap` on `PATH` ("Finds the first canonical PATH executable for use before sandbox construction."). Candidates under a non-root cwd, or ones the user can modify, are skipped. Source: `codex-rs/sandboxing/src/bwrap.rs:202-229`.
- Otherwise the bundled `codex-resources/bwrap`, shipped in the Linux x64 npm package with mode `0755`. Sources: `codex-rs/linux-sandbox/src/launcher.rs:143-162`; `scripts/codex_package/layout.py:63-66`; the 0.177.3 npm archive.
- Transparent TCP proxy mode needs a distro `bwrap`: "transparent TCP requires a supported distro bubblewrap on PATH". Source: `codex-rs/linux-sandbox/src/launcher.rs:148-160`.
- Not setuid: the bundled build omits setuid support ("setuid use of bubblewrap is not supported in this build") and relies on "unprivileged user namespaces". Sources: `codex-rs/bwrap/build.rs:42-61`; `codex-rs/vendor/bubblewrap/bubblewrap.c:830-886`.

## Kernel features

| Feature | Needed | Source |
|---|---|---|
| User and mount namespaces | Required; `vscode` must be able to create an unprivileged user namespace (`--unshare-user`, `CLONE_NEWNS`) | `codex-rs/linux-sandbox/src/bwrap.rs:375-389`; `codex-rs/vendor/bubblewrap/bubblewrap.c:3090-3098` |
| IPC, PID namespaces | IPC requested on the normal path; PID isolation on by default ("The default `isolate` mode retains PID isolation.") | `codex-rs/linux-sandbox/src/bwrap.rs:382-388`; `codex-rs/linux-sandbox/README.md:141-162` |
| Network namespace | Required when network is restricted or proxied (`Self::Isolated \| Self::ProxyOnly`); with network access on, the existing namespace is used | `codex-rs/linux-sandbox/src/bwrap.rs:119-122`; `codex-rs/linux-sandbox/src/linux_run_main.rs:610-620` |
| Seccomp | Required for `read-only` and `workspace-write`; Codex sets `PR_SET_NO_NEW_PRIVS` and installs its own filter | `codex-rs/linux-sandbox/src/seccomp.rs:53-79` |
| Landlock | Not used on the default path; the legacy option with a filesystem-restricted policy errors | `codex-rs/linux-sandbox/src/linux_run_main.rs:518-524` |

## What Docker blocks

- `clone` without `CAP_SYS_ADMIN` is allowed only with no namespace flags, `CLONE_NEWUSER` included. `clone`, `clone3`, `unshare` sit in the `CAP_SYS_ADMIN` group; without it `clone3` returns `ENOSYS`. The bundled helper uses raw `clone`. Sources: Moby `docker-v29.0.0` profile lines 593-682, `docker-v29.10.0` lines 782-871; `codex-rs/vendor/bubblewrap/utils.c:880-890`.
- `mount` and `umount2` are in the same group; `pivot_root` is blocked and in no group. `bwrap` calls all three. `prctl` and `seccomp` are allowed. Sources: Moby `docker-v29.0.0` profile lines 253-261, 306-313, 593-628; https://docs.docker.com/engine/security/seccomp/#significant-syscalls-blocked-by-the-default-profile; `codex-rs/vendor/bubblewrap/bubblewrap.c:3325-3371`, `:3431-3436`.
- Docker's seccomp filter still applies inside a new user namespace. `SYS_ADMIN` is not granted by default; the `NET_*` capabilities do not unlock those rules. Sources: https://man7.org/linux/man-pages/man7/user_namespaces.7.html; https://docs.docker.com/engine/containers/run/#runtime-privilege-and-linux-capabilities.

## OpenAI guidance for dev containers

- Keep the inner sandbox when the container lets `bwrap` create it. If Docker is the boundary: "run Codex with `--sandbox danger-full-access` inside the container"; `--dangerously-bypass-approvals-and-sandbox` is also listed. No `security_opt` or `cap_add` recipe. Source: https://learn.chatgpt.com/docs/agent-approvals-security#run-codex-in-dev-containers.

## When the sandbox fails

- The sandboxed command fails before the program runs; namespace `EPERM` gives "No permissions to create a new namespace". No fallback to Landlock ("never falls back to legacy Landlock on failure"). A failed fresh `/proc` mount has a limited fallback that stays sandboxed. Sources: `codex-rs/vendor/bubblewrap/bubblewrap.c:3148-3162`; `codex-rs/linux-sandbox/src/linux_run_main.rs:379-382`, `:560-580`.
- Agent shell calls: with `never` or `on-request` the failure is returned, no unsandboxed retry ("Under `Never` or `OnRequest`, do not retry without sandbox"). With `unless-trusted`, or `granular` with sandbox approval on, a recognised denial can lead to an approval-controlled retry outside the sandbox. The classifier matches text like "operation not permitted" and "permission denied"; the namespace message above matches neither. Sources: `codex-rs/sandboxing/src/denial.rs:13-70`; `codex-rs/core/src/tools/sandboxing.rs:352-373`; `codex-rs/core/src/tools/orchestrator.rs:365-432`, `:455-521`.

## Container changes and what each loosens

Docker per-container override: `--security-opt seccomp=/path/to/seccomp/profile.json` (https://docs.docker.com/engine/security/seccomp/#pass-a-profile-for-a-container).

| Change | Effect on everything in the service | Source |
|---|---|---|
| Custom seccomp profile allowing the sandbox's `clone` flags, `mount`, `umount2`, `pivot_root` | Every process can attempt the added calls; argument filters can limit `clone` flag combinations | Moby `docker-v29.0.0` profile lines 593-647 |
| `seccomp=unconfined` | Removes Docker's whole syscall filter | https://docs.docker.com/engine/security/seccomp/#run-without-the-default-seccomp-profile |
| Custom AppArmor profile, if AppArmor is active | Moby's default template has `deny mount,`; `apparmor=unconfined` also drops its `/proc` and `/sys` rules | https://docs.docker.com/engine/security/apparmor/; Moby `docker-v29.0.0` `vendor/github.com/moby/profiles/apparmor/template.go:36-50` |
| `cap_add: SYS_ADMIN` | Broad admin capability, and unlocks `bpf`, `setns` and more in the seccomp profile; `pivot_root` still blocked | https://docs.docker.com/engine/containers/run/#runtime-privilege-and-linux-capabilities; Moby profile lines 593-628 |

- The outbound firewall is a separate boundary and grants none of these operations. Under `danger-full-access`, commands reach whatever `vscode` can reach through the container's permissions and mounts. Source: https://learn.chatgpt.com/docs/agent-approvals-security#run-codex-in-dev-containers.

## Direct test

- `codex sandbox --permission-profile :workspace -- /bin/true`, as `vscode` from the repo root. 0.177.3 picks Linux on its own; the docs' `codex sandbox linux ...` form runs `linux` as the program, and `codex debug linux` is rejected. Sources: `codex-rs/cli/src/lib.rs:113-156`; `codex-rs/cli/src/main.rs:245-269`, `:463-482`; syntax run against the 0.177.3 npm binary by the researcher.

- Run in this container, 2026-12-13, Codex CLI 0.177.3: `codex sandbox --permission-profile :workspace -- /bin/true` printed `bwrap: No permissions to create new namespace, likely because the kernel does not allow non-privileged user namespaces.` Source: user's trial run.

## Custom profile

Checked 2026-12-13 against Codex `rust-v0.177.3`, Moby `docker-v29.10.1` and Microsoft WSL kernel tag `linux-msft-wsl-6.6.87.2`, through the browser relay. Scope: x86-64, bundled `bwrap`, user `vscode`, default PID and network isolation.

- Base: Moby's default JSON, copied whole; a supplied profile replaces the default entirely (`seccomp.LoadProfile(c.SeccompProfile, s)`). Raw file: https://raw.githubusercontent.com/moby/moby/docker-v29.10.1/vendor/github.com/moby/profiles/seccomp/default.json. Source: `daemon/seccomp_linux.go:46-56` at that tag.
- Calls to allow: `clone`, `unshare`, `mount`, `umount2`, `pivot_root`. `unshare(CLONE_NEWUSER)` creates a second user namespace to map back from UID 0 after mounting `devpts` for `--dev /dev` ("Later we will create another child user namespace and map back to the real uid"). Sources: `codex-rs/linux-sandbox/src/bwrap.rs:513-533`; `codex-rs/vendor/bubblewrap/bubblewrap.c:3298-3317`, `:3472-3509`.
- Not used on this path: `setns` (only when joining a supplied namespace), `mount_setattr`, `open_tree`, `move_mount`, `keyctl`. Source: `codex-rs/vendor/bubblewrap/bubblewrap.c:3132-3134`, `:3241-3256`, `:3469-3470`.
- `clone` flags: always `SIGCHLD | CLONE_NEWNS | CLONE_NEWUSER | CLONE_NEWIPC`, plus `CLONE_NEWPID` unless PID is inherited, plus `CLONE_NEWNET` when network is isolated. Raw `clone`, flags in argument 0. Sources: `codex-rs/vendor/bubblewrap/bubblewrap.c:3090-3116`; `codex-rs/linux-sandbox/src/bwrap.rs:375-389`; `codex-rs/vendor/bubblewrap/utils.c:880-890`.

  | Configuration | `clone` argument 0 |
  |---|---|
  | PID and network isolated (default) | `0x78020011` = `2013397009` |
  | PID isolated, network on | `0x38020011` = `939655185` |
  | PID inherited, network isolated | `0x58020011` = `1476526097` |
  | PID inherited, network on | `0x18020011` = `402784273` |

- Entries appended to the default `syscalls` array (13 objects; `mount` argument 3 is the flags word; seccomp compares numbers only, not path or filesystem strings). Sources: WSL `include/uapi/linux/mount.h:13-59`; `codex-rs/vendor/bubblewrap/bind-mount.c:82-99`, `:396-473`.

  ```json
  {"names":["clone"],"action":"SCMP_ACT_ALLOW","args":[{"index":0,"op":"SCMP_CMP_EQ","value":2013397009}]},
  {"names":["unshare"],"action":"SCMP_ACT_ALLOW","args":[{"index":0,"op":"SCMP_CMP_EQ","value":268435456}]},
  {"names":["pivot_root"],"action":"SCMP_ACT_ALLOW"},
  {"names":["umount2"],"action":"SCMP_ACT_ALLOW","args":[{"index":1,"op":"SCMP_CMP_EQ","value":2}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":6}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":10}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":14}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":36864}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":53248}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":311296}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":573440}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_EQ","value":3236810752}]},
  {"names":["mount"],"action":"SCMP_ACT_ALLOW","args":[{"index":3,"op":"SCMP_CMP_MASKED_EQ","value":4292867058,"valueTwo":36898}]}
  ```

  The last `mount` entry admits the remount flags `bwrap` reads from mountinfo. Each other `clone` configuration in the table needs its own equality entry.
- Compose: `security_opt: ["seccomp=./<file>.json"]` on the service. Compose reads the file on the client, relative to the project directory (the first Compose file's directory by default), and sends the JSON to the daemon. Dev Containers starts the service through `docker compose -f ... up -d`, so the same rule holds. Rebuild to apply. Sources: https://github.com/docker/compose/blob/main/pkg/compose/create.go#L652-L687; https://github.com/compose-spec/compose-go/blob/main/types/project.go#L370-L379; https://github.com/devcontainers/cli/blob/main/src/spec-node/dockerCompose.ts#L350-L355, `#L421-L442`.
- AppArmor: no `apparmor` entry in `docker info` means the info probe found none; the launch path checks separately. Inside the container, `cat /proc/self/attr/apparmor/current` showing `docker-default (enforce)` means a profile is applied. Sources: Moby `daemon/info.go:198-206`, `pkg/sysinfo/sysinfo_linux.go:297-305`, `daemon/oci_linux.go:124-152` at `docker-v29.10.1`.
- WSL2 kernel 6.6.87.2: `CONFIG_USER_NS=y`, `user.max_user_namespaces` starts at `max_threads/2`, no `kernel.unprivileged_userns_clone` gate. Sources: WSL `arch/x86/configs/config-wsl:213-219`, `kernel/fork.c:1067-1075`, `kernel/ucount.c:73-107`, `kernel/user_namespace.c:82-116`.

## Startup defaults and approval

Checked 2026-12-19 through the browser relay, against Codex `rust-v0.177.3`. Scope: trusted project, interactive session, no launch overrides, no managed requirements. Paths are relative to `codex-rs/`.

- Defaults with no sandbox, approval or reviewer key: `:workspace`, `on-request`, reviewer `user`. `/status` shows `Permissions: Workspace (Ask for approval)`. Sources: `core/src/config/mod.rs:4235-4245`; `tui/src/session_state.rs:44-52`; `tui/src/status/card.rs:655-659`; user's `/status` run in this container, 2026-12-19, Codex CLI 0.177.3.
- Shell command blocked by the sandbox: not retried outside it. The denial goes back to the model; a request to run outside the sandbox prompts. Sources: `core/src/tools/sandboxing.rs:366-374`; `core/src/tools/orchestrator.rs:410-433`; `core/src/exec_policy.rs:917-934`.
- File edit (`apply_patch`) blocked by the sandbox: retried outside it. The retry prompts unless the user already approved the edit (its prompt, or "Yes, and don't ask again for these files"). Sources: `core/src/tools/runtimes/apply_patch.rs:139-146`; `core/src/tools/orchestrator.rs:457-465`, `:513`; `core/src/tools/sandboxing.rs:103-104`, `:352-357`; `tui/src/bottom_pane/approval_overlay.rs:1076-1077`.
- Outside the sandbox with no prompt: a command whose every segment matches an `allow` exec-policy rule; an escalation a `PermissionRequest` hook allows. Sources: `core/src/exec_policy.rs:495-498`; `core/src/tools/approvals.rs:615-619`.

## Unverified

- The custom profile was compiled with libseccomp by the researcher but not run under Engine 29.10.1 or in this container.
- The installed Compose and Dev Containers versions; the wiring above is from their current public source.
- The exact seccomp rule set that makes the sandbox start in this container. The researcher read the stock profiles and ran the CLI elsewhere (it reached `bwrap` and failed at loopback setup, exit `1`), not in this WSL2 container; its effective seccomp profile, AppArmor status and namespace limits were not checked.
- No OpenAI-prescribed capability list, seccomp or AppArmor profile for Docker.
