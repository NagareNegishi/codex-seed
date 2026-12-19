# Codex docs hosts

Research for `docs/plans/codex-repo-setup.md`, section 3: can an official Codex docs host go on the firewall allowlist as docs-only? Checked 2026-12-12.

## Result

No. Every official docs host shares IPs with unrelated sites or serves more than docs. The firewall allows IPs, not hostnames: it resolves each domain once at startup (`.devcontainer/project-firewall.sh` lines 74-94, 136).

## Facts

- learn.chatgpt.com is the Codex docs host. `developers.openai.com/codex` returns `302 Found`, `Location: https://learn.chatgpt.com/docs`; per-page paths redirect the same way. https://learn.chatgpt.com/llms.txt: "Use this as a compact map of ChatGPT docs for Codex."
- learn.chatgpt.com also serves site tools: `generate_custom_guide` "Starts a custom build or learning guide and returns its status and link." Source: https://learn.chatgpt.com/docs/webmcp
- developers.openai.com serves an MCP endpoint, `https://developers.openai.com/mcp`, "Server URL (streamable HTTP)". Source: https://developers.openai.com/learn/docs-mcp
- The CLI installer is on chatgpt.com: `curl -fsSL https://chatgpt.com/codex/install.sh | sh`. Source: https://learn.chatgpt.com/docs/codex/cli
- DNS (Google Public DNS, https://dns.google/resolve):
  - `learn.chatgpt.com` and `developers.openai.com` both CNAME `08d9e9b18d2ea32e.vercel-dns-013.com.`, TTL 300. A records changed between lookups (seen: `64.239.109.1/.65/.129`, `64.239.123.1/.65/.129`).
  - `www.uidaho.edu` CNAME `c55b4c2580a93fe4.vercel-dns-013.com.` returned `64.239.123.65`, `64.239.109.65`, the same pair as `developers.openai.com`.
  - `platform.openai.com` and `help.openai.com` both returned `172.64.154.211`, `104.18.33.45` via `*.cdn.cloudflare.net`. Cloudflare: its IP ranges "are shared by all proxied hostnames." Source: https://developers.cloudflare.com/fundamentals/concepts/cloudflare-ip-addresses/
- github.com and raw.githubusercontent.com serve any repository, and Codex releases carry executables: "Each GitHub Release contains many executables." Source: https://github.com/openai/codex
- chatgpt.com serves the app and the installer: the Codex page shows "Download" and "Log in". Source: https://chatgpt.com/codex/
