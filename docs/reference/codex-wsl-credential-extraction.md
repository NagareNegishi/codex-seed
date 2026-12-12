# Codex CLI - WSL credential extraction

## Why this exists

The container has no browser, and device-code sign-in is off in the user's
ChatGPT workspace. So Codex signs in once in WSL on the host. A Windows browser
completes that sign-in, and the resulting `auth.json` is copied into the
`codex-credentials` volume that the container mounts at `/home/vscode/.codex`.
Then the CLI is removed from WSL. Decision: `docs/plans/codex-repo-setup.md`,
section 3. Sources: `docs/plans/codex-repo-setup/research/login.md`,
`docs/plans/codex-repo-setup/research/install.md`.

Never run `codex logout` in WSL. It revokes the credential you just copied.

---

## In WSL

### Install

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
```

This puts a symlink at `~/.local/bin/codex` and the binary under
`~/.codex/packages/standalone/`.

### Sign in

```bash
~/.local/bin/codex login
```

- Open the URL it prints in a Windows browser and sign in with ChatGPT.
- The browser returns to the CLI on `127.0.0.1`. WSL2 forwards that to WSL by
  default.
- Wait for the CLI to report that sign-in finished.

### Save the credential

```bash
cat ~/.codex/auth.json
```

Copy the JSON. It holds a refresh token, so treat it like a password.

### Remove the CLI

```bash
rm -rf ~/.codex ~/.local/bin/codex
```

### Check it is gone

```bash
find ~ -name "*codex*" 2>/dev/null
```

This should print nothing.

---

## Write the credential into the volume

1. In the project folder, create `auth.json` and paste the JSON into it.
2. From the project root in a Windows command prompt:

   ```bash
   docker run --rm -v codex-credentials:/home/vscode/.codex -v %CD%:/tmp/source alpine sh -c "cp /tmp/source/auth.json /home/vscode/.codex/auth.json"
   ```

3. Give the files to the container user. Without this the file is owned by
   root, and the CLI can't rewrite it when it refreshes the token:

   ```bash
   docker run --rm -v codex-credentials:/home/vscode/.codex alpine chown -R 1000:1000 /home/vscode/.codex
   ```

4. Delete `auth.json` from the project folder so it never gets committed.
5. In the container, run `codex`. If it opens without asking you to sign in,
   the credential works.

---

**When to redo this:** when the container's sign-in stops working, for example
because the refresh token expired or was revoked.
