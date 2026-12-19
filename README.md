# Strongly for AI assistants

This repository is the Strongly plugin for Claude (Claude Code, Cowork,
claude.ai) and for OpenAI Codex. It also carries the steps for every other AI
client. The plugin connects your assistant to Strongly through two MCP servers:

- **strongly**: your Strongly install's MCP server. It covers projects,
  workspaces, apps, workflows, agents, the AI Gateway and STAN.
- **strongly-local**: the Strongly CLI's local tools, which work with files on
  your computer.

The plugin also ships the Strongly skill and the commands `/strongly:deploy`,
`/strongly:logs`, `/strongly:workspace` and `/strongly:connect`.

## Claude Code

```bash
claude plugin marketplace add strongly-ai/strongly-ai-plugin
claude plugin install strongly@strongly
```

Then run `/mcp`, choose `strongly` and sign in with your Strongly account.

The local tools need the Strongly CLI:

```bash
curl -fsSL https://strongly.ai/install.sh | sh    # or: brew install strongly-ai/tap/strongly
strongly login
```

## Codex

```bash
codex plugin marketplace add strongly-ai/strongly-ai-plugin
```

Install **Strongly** from the plugin list, then sign in when Codex asks (or run
`codex mcp login strongly`). The Codex plugin carries the Strongly Cloud server.
To add the local tools and the skill too, run `strongly setup codex`.

## Any other client, in one command

The Strongly CLI sets up each client in one command. It signs you in, adds both
MCP servers and installs the skill. Running it again is safe.

```bash
strongly setup claude        # Claude Code (without the plugin)
strongly setup codex         # Codex
strongly setup cursor        # Cursor
strongly setup vscode        # VS Code (GitHub Copilot agent mode)
strongly setup windsurf      # Windsurf
strongly setup antigravity   # Google Antigravity
```

Two flags change what `setup` writes:

- `--project` writes the repository's shared files instead of your own
  configuration, so everyone who clones the repository gets Strongly.
- `--server https://strongly.your-company.com` uses your company's own Strongly
  install.

### Google Antigravity

`strongly setup antigravity` writes the two servers to Antigravity's MCP
configuration file:

- `~/.gemini/config/mcp_config.json` for your own configuration.
- `.agents/mcp_config.json` with `--project`.

It installs the skill in `~/.gemini/config/skills`, or `.agents/skills` with
`--project`. To add the remote server by hand, open **Manage MCP Servers**, then
**View raw config**, and add:

```json
{
  "mcpServers": {
    "strongly": { "serverUrl": "https://cloud.strongly.ai/mcp" },
    "strongly-local": { "command": "strongly", "args": ["mcp"] }
  }
}
```

Antigravity signs you in with OAuth the first time.

## claude.ai and ChatGPT

- **claude.ai:** add Strongly from the Connectors directory, or add a custom
  connector with the URL `https://cloud.strongly.ai/mcp`.
- **ChatGPT:** install the Strongly plugin from the plugin directory.

## Your company's own Strongly

The plugin connects to Strongly Cloud. For a company install:

- **In Claude Code:** run `/strongly:connect https://strongly.your-company.com`.
- **In any client:** run `strongly setup <client> --server
  https://strongly.your-company.com`.
- **In a client that takes a URL:** add `https://strongly.your-company.com/mcp`
  as a custom MCP server or connector.

## Layout

```
.claude-plugin/marketplace.json          Claude marketplace "strongly"
.agents/plugins/marketplace.json         Codex marketplace
plugins/strongly/
  .claude-plugin/plugin.json             Claude plugin manifest
  .mcp.json                              Claude: strongly (remote) + strongly-local
  plugin.json                            Agent Plugins / OpenAI manifest (listing, review cases)
  mcp.json                               Agent Plugins / OpenAI: strongly (remote, OAuth via CIMD)
  skills/strongly/                       the Strongly skill
  skills/{deploy,logs,workspace,connect}/ commands
  assets/icon.png                        icon
```

MIT licensed (see `LICENSE`).
