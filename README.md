# Strongly for AI assistants

This repository is the Strongly plugin for Claude Code and for OpenAI Codex. It
also carries the steps for every other AI client.

The plugin connects your assistant to your Strongly install's MCP server, which
covers projects, workspaces, apps, workflows, agents, the AI Gateway and STAN.
You sign in with your Strongly account in the browser; there is no API key to
create. The plugin also ships the Strongly skill and the commands
`/strongly:setup` (start here), `/strongly:deploy`, `/strongly:logs` and
`/strongly:workspace`, and the `strongly-debugger` agent, which finds why an
app, agent or workflow run fails.

Work on files on your computer (deploying a folder, copying code to and from a
workspace, uploading data, following logs live) needs the Strongly CLI's local
tools, which `strongly setup` adds.

## Claude Code

```bash
claude plugin marketplace add strongly-ai/strongly-ai-plugin
claude plugin install strongly@strongly
```

When Claude Code asks for the **Strongly address**, keep
`https://cloud.strongly.ai` for Strongly Cloud, or enter the address you open
your company's Strongly at (for example `https://strongly.example.com`, without
a trailing slash). Change it later in `/config` or with
`claude plugin configure strongly`.

Then ask anything about Strongly ("what is running in my projects?"). The first
time, your browser opens Strongly to approve the connection; or run `/mcp`,
choose `strongly` and sign in.

For the local tools, install the Strongly CLI and let it add them:

```bash
brew install strongly-ai/tap/strongly     # or: curl -fsSL https://strongly.ai/install.sh | sh
strongly setup claude                     # add --server https://strongly.example.com for a company install
```

You sign in at the install itself. The CLI uses Strongly Cloud,
`https://cloud.strongly.ai`, unless you name another with
`strongly login --server <url>` (or `STRONGLY_SERVER`); the plugin uses its
**Strongly address** setting. Set both to the same install.

The plugin tells you once, when a session starts, if the CLI is missing.

## Codex

```bash
codex plugin marketplace add strongly-ai/strongly-ai-plugin
```

Install **Strongly** from the plugin list, then sign in when Codex asks (or run
`codex mcp login strongly`). The Codex plugin connects to Strongly Cloud. For a
company install, and to add the local tools and the skill, run
`strongly setup codex --server https://strongly.example.com`.

## Any other client, in one command

The Strongly CLI sets up each client in one command. It signs you in, adds the
MCP servers and installs the skill. Running it again is safe.

```bash
strongly setup claude        # Claude Code (without the plugin)
strongly setup codex         # Codex
strongly setup cursor        # Cursor
strongly setup vscode        # VS Code (GitHub Copilot agent mode)
strongly setup windsurf      # Windsurf (Devin Desktop)
strongly setup antigravity   # Google Antigravity
strongly setup gemini        # Gemini CLI
```

Two flags change what `setup` writes:

- `--project` writes the repository's shared files instead of your own
  configuration, so everyone who clones the repository gets Strongly.
- `--server https://strongly.your-company.com` uses your company's own Strongly
  install.

Your Strongly dashboard's **Connect your AI tools** page has the same steps for
your install, with one-click install buttons for Cursor and VS Code and steps
for Gemini CLI, claude.ai and ChatGPT.

### Google Antigravity

`strongly setup antigravity` writes the servers to Antigravity's MCP
configuration file:

- `~/.gemini/config/mcp_config.json` for your own configuration.
- `.agents/mcp_config.json` with `--project`.

It installs the skill in `~/.gemini/config/skills`, or `.agents/skills` with
`--project`. To add the remote server by hand, open **Manage MCP Servers**, then
**View raw config**, and add:

```json
{
  "mcpServers": {
    "strongly": { "serverUrl": "https://cloud.strongly.ai/mcp" }
  }
}
```

Antigravity signs you in with OAuth the first time.

## claude.ai and ChatGPT

- **claude.ai:** add a custom connector with the URL
  `https://cloud.strongly.ai/mcp` (or your company's address followed by
  `/mcp`).
- **ChatGPT:** in developer mode, create a connector with the same URL and
  OAuth sign-in.

The user guide has every tool's steps:
[docs.strongly.ai/docs/ai-tools](https://docs.strongly.ai/docs/ai-tools).

## The skill

The Strongly skill has one source, the
[strongly-ai-skill](https://github.com/strongly-ai/strongly-ai-skill)
repository. `plugins/strongly/skills/strongly` is generated from the commit in
`skill.lock` and never edited here; CI fails when the two differ. To ship a
newer skill:

```bash
scripts/sync-skill.sh --update    # moves skill.lock to the skill's main branch and writes the copy
```

## Tests

CI runs on every push: `claude plugin validate --strict` on the marketplace and
the plugin, the skill check (`scripts/sync-skill.sh --check`), the SessionStart
hook's tests (`tests/session-start.test.sh`) and a JSON check.

The eval suite in `plugins/strongly/evals` checks that Claude picks the right
Strongly tools, skill and command for real requests, against recorded answers
from the MCP server, and that requests near Strongly but not for it (another
cloud's deploy, a local container's logs, a Kubernetes question, an unrelated
question) load no Strongly skill and call no Strongly tool. Each case runs with
and without the plugin and pins its model (`model:` in `prompt.md`).

`.github/workflows/evals.yml` runs it on every change to the skills, the MCP
server, the manifests, the hook or the evals, once the repository variable
`PLUGIN_EVALS` is `on`, with the `ANTHROPIC_API_KEY` secret and a per-run
ceiling in `PLUGIN_EVALS_MAX_USD`. By hand:

```bash
claude plugin eval plugins/strongly --trust-plugin --no-publish --judge-model claude-haiku-5-5
```

## Layout

```
.claude-plugin/marketplace.json          Claude marketplace "strongly"
.agents/plugins/marketplace.json         Codex marketplace
skill.lock                               the skill commit the plugin ships
scripts/sync-skill.sh                    writes or checks the bundled skill
tests/                                   hook tests
plugins/strongly/
  .claude-plugin/plugin.json             Claude plugin manifest (Strongly address option)
  .mcp.json                              Claude: strongly (remote, at the Strongly address)
  hooks/                                 SessionStart: checks the address and the CLI
  plugin.json                            Agent Plugins / OpenAI manifest (listing, review cases)
  mcp.json                               Agent Plugins / OpenAI: strongly (remote, OAuth via CIMD)
  skills/strongly/                       the Strongly skill (generated)
  skills/{setup,deploy,logs,workspace}/  commands
  agents/strongly-debugger.md            agent: finds why something fails (reads only)
  evals/                                 eval suite and MCP server mocks
  assets/icon.png                        icon
```

MIT licensed (see `LICENSE`).
