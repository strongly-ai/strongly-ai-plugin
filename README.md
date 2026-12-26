# Strongly for AI assistants

This repository is the Strongly plugin for Claude Code, OpenAI Codex, GitHub
Copilot (VS Code), Cursor and Google Antigravity, written from one source. It
also carries the steps for every other AI client.

Strongly is the production runtime for AI apps, agents, and workflows. Build
with your assistant, then deploy and run it on Strongly. The plugin connects
your assistant to your Strongly install's MCP server.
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
brew install strongly-ai/tap/strongly     # or: curl -fsSL https://www.strongly.ai/install.sh | sh
strongly setup claude                     # add --server https://strongly.example.com for a company install
```

You sign in at the install itself. The CLI uses Strongly Cloud,
`https://cloud.strongly.ai`, unless you name another with
`strongly login --server <url>` (or `STRONGLY_SERVER`); the plugin uses its
**Strongly address** setting. Set both to the same install.

The plugin tells you once, when a session starts, if the CLI is missing.

## Channels

The Claude Code plugin comes in two release channels. Add the marketplace of
the one you want; each has its own name, so you can add both and install from
either.

| Channel | Add it with | Install with | What you get |
| --- | --- | --- | --- |
| Latest | `claude plugin marketplace add strongly-ai/strongly-ai-plugin` | `claude plugin install strongly@strongly` | The branch `main`: every change as soon as it lands. The plugin's Claude manifest has no version, so Claude Code takes the version from the commit and updates you on every commit. |
| Stable | `claude plugin marketplace add strongly-ai/strongly-ai-plugin#stable` | `claude plugin install strongly@strongly-stable` | The branch `stable`: released versions only. Its marketplace is **Strongly Stable** (`strongly-stable`) and its Claude manifest carries the release version, so you update only when a new release is cut. |

The commands at the top of this page add Latest. To move from one channel to
the other, uninstall the plugin, add the other channel's marketplace and
install from it.

No release has been cut yet, so the branch `stable` does not exist yet and only
Latest can be added today.

### Cutting a release

1. On `main`, set `version` in `plugin.source.json` to the new release
   (semver `MAJOR.MINOR.PATCH`, higher than the last release), run
   `scripts/build-manifests.sh`, commit and push. CI checks that the version
   is semver.
2. Tag that commit `plugin-v` followed by the version and push the tag:

   ```bash
   git tag plugin-v1.2.0
   git push origin plugin-v1.2.0
   ```

The tag starts `.github/workflows/stable-channel.yml`. It fails unless the tag
is `plugin-vMAJOR.MINOR.PATCH` and `plugin.source.json` at the tag carries that
version. It writes the stable channel's manifests at the tag
(`scripts/build-manifests.sh --channel stable`), runs every check CI runs for
the stable channel, commits the manifests on top of the tag and moves the
branch `stable` to that commit. `stable` is therefore always the newest release
plus its manifests; never commit to it by hand. To publish a tag again (for
example after a failed run), run the workflow by hand from the Actions tab
with the tag's name.

The stable branch also carries `directory/claude`, the folder Claude's plugin
directory lists: the same plugin for Strongly Cloud, with only what that directory
takes (`scripts/package-claude.py`).

The other agents' manifests (Codex, GitHub Copilot, Cursor, Antigravity) carry
the version from `plugin.source.json` on both channels, as their formats
define it.

## Codex

```bash
codex plugin marketplace add strongly-ai/strongly-ai-plugin
```

Install **Strongly** from the plugin list, then sign in when Codex asks (or run
`codex mcp login strongly`). The Codex plugin connects to Strongly Cloud. For a
company install, and to add the local tools and the skill, run
`strongly setup codex --server https://strongly.example.com`.

## Cursor, GitHub Copilot and Google Antigravity

The plugin also carries the manifests these agents read (see
[Every agent from one source](#every-agent-from-one-source)). They connect to
Strongly Cloud, `https://cloud.strongly.ai`, and sign you in with OAuth the
first time a tool is used. The plugin is not listed in Cursor's or
Antigravity's marketplace yet; until it is, and for a company install, use
`strongly setup cursor`, `strongly setup vscode` or
`strongly setup antigravity` below. Antigravity also installs it from this
repository:

```bash
agy plugin install https://github.com/strongly-ai/strongly-ai-plugin/tree/main/plugins/strongly
```

Then sign in: **Plugins > Installed > Strongly > Sign in** in Antigravity, or
`/plugin` in its CLI.

### Install in VS Code in one click

[Install in VS Code](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dstrongly-ai%252Fstrongly-ai-plugin%26plugin%3Dstrongly) ·
[Install in VS Code Insiders](https://vscode.dev/redirect?url=vscode-insiders%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dstrongly-ai%252Fstrongly-ai-plugin%26plugin%3Dstrongly)

The links open VS Code's own plugin install
(`vscode://chat-plugin/install?source=strongly-ai%2Fstrongly-ai-plugin&plugin=strongly`): VS Code asks you to add
this repository as a plugin marketplace and to install **strongly**, then signs
you in to Strongly Cloud the first time a tool is used. They need
`chat.plugins.enabled` on in VS Code's settings. For a company install, run
`strongly setup vscode --server https://strongly.example.com` instead.

Cursor has no install link for plugins (its links install MCP servers only):
use the **Install in Cursor** button on your dashboard's **Connect your AI
tools** page, or `strongly setup cursor`.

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

## Every agent from one source

`plugin.source.json` holds every fact the manifests state once: the name, the
version, the display name, each channel's marketplace (`marketplace.channels`), the descriptions, the author, the links, the
license, the keywords, the icon, the starter prompts, the MCP server
(`strongly`, remote streamable HTTP at the Strongly address followed by `/mcp`,
OAuth) and the Strongly address option (`server_url`, default
`https://cloud.strongly.ai`). Its `claude` and `openai` sections hold what only
one agent has (Claude's relevance signals and engine; OpenAI's category,
capabilities, review cases and publication). `scripts/build-manifests.sh`
writes every agent's files from it; the skills, the agent and the hook in
`plugins/strongly` are shared as they are.

| Agent | Files written | Format | MCP server |
| --- | --- | --- | --- |
| Claude Code | `plugins/strongly/.claude-plugin/plugin.json`, `plugins/strongly/.mcp.json`, `.claude-plugin/marketplace.json` | [Claude Code plugins](https://code.claude.com/docs/en/plugins-reference), [marketplaces](https://code.claude.com/docs/en/plugin-marketplaces) | At the **Strongly address** option; skills, commands, agent and SessionStart hook |
| OpenAI Codex, GitHub Copilot (VS Code) | `plugins/strongly/plugin.json`, `plugins/strongly/mcp.json`, `.agents/plugins/marketplace.json` (Codex) | [Agent Plugins 1.0](https://agent-plugins.org/specification), with the OpenAI listing under `extensions."com.openai"` ([Codex](https://developers.openai.com/codex/plugins/build), [submission fields](https://developers.openai.com/plugins/deploy/submission)); [VS Code](https://code.visualstudio.com/docs/agents/reference/agent-plugin-reference) | Strongly Cloud, OAuth (client ID metadata document); skills |
| Cursor | `plugins/strongly/.cursor-plugin/plugin.json`, `.cursor-plugin/marketplace.json` | [Cursor plugins](https://cursor.com/docs/reference/plugins) | Strongly Cloud, from the plugin's `mcp.json` (Cursor loads the Agent Plugins file); skills and agent |
| Google Antigravity | `plugins/strongly/.antigravity-plugin/plugin.json`, `plugins/strongly/mcp_config.json` | [Antigravity plugins](https://antigravity.google/docs/build-plugins), [schema](https://antigravity.google/schemas/v1/plugin.json) | Strongly Cloud, OAuth (client ID metadata document: the App, CLI and IDE; not Remote Agents); skills and agent |

Every file in the table is generated: never edit one by hand (JSON carries no
"generated" comment). Change `plugin.source.json`, then:

```bash
scripts/build-manifests.sh           # writes every file in the table (latest channel, main)
scripts/build-manifests.sh --check   # changes nothing; fails when a file differs (CI)
scripts/build-manifests.sh --channel stable   # the stable channel's files (the stable workflow only)
```

The generator also refuses a source that breaks a limit a format sets (for
example OpenAI's 30-character `shortDescription` and three starter prompts).
`description` is one wording for every agent; `shortDescription` and
`longDescription` exist because the OpenAI listing asks for both.

Only Claude Code has a per-user option, so only Claude Code connects to a
company's own Strongly from the plugin alone; the other agents' manifests
cannot take a default-valued address (Cursor's variables are set by a team
admin, Antigravity's disable the plugin until filled), so they connect to
Strongly Cloud and `strongly setup <agent> --server <url>` sets up a company
install. The SessionStart hook is Claude Code's alone: Antigravity reads hooks
only from a root `hooks.json`, and Cursor's hook events have other names.

## The skill

The Strongly skill has one source, the
[strongly-ai-skill](https://github.com/strongly-ai/strongly-ai-skill)
repository. `plugins/strongly/skills/strongly` is generated from the commit in
`skill.lock` and never edited here; CI fails when the two differ.

**A change of the skill releases the plugin by itself.** A push to that
repository's `main` that touches `strongly/` runs its workflow `plugin.yml`:
`scripts/release-skill.sh` here takes the newest skill, raises the patch version,
writes the manifests and runs every check; the workflow then pushes the commit and
its tag, and the tag publishes `stable`. When a check fails nothing is pushed, and
the skill's commit shows the failure. So the skill's `main` says only what is true
on Strongly Cloud today.

## Tests

CI runs on every push: `claude plugin validate --strict` on the marketplace and
the plugin (`scripts/validate-claude.sh`, which on the latest channel lets
through only the warning that the Claude manifest has no version), the version
check (semver), the skill check (`scripts/sync-skill.sh --check`), the manifest
check (`scripts/build-manifests.sh --check`), the SessionStart
hook's tests (`tests/session-start.test.sh`) and a JSON check.

The eval suite in `plugins/strongly/evals` checks that Claude picks the right
Strongly tools, skill and command for real requests, against recorded answers
from the MCP server, and that requests near Strongly but not for it (another
cloud's deploy, a local container's logs, a Kubernetes question, an unrelated
question) load no Strongly skill and call no Strongly tool. Each case runs with
and without the plugin and pins its model (`model:` in `prompt.md`).

It calls a model, so it runs only by hand, never on a push, a pull request or
a schedule: run `.github/workflows/evals.yml` from Actions (it needs the
`ANTHROPIC_API_KEY` secret and a per-run ceiling in `PLUGIN_EVALS_MAX_USD`)
while the skills, the MCP server, the manifests, the hook or the evals change,
or on your computer:

```bash
claude plugin eval plugins/strongly --trust-plugin --no-publish --judge-model claude-haiku-5-5
```

## Layout

Files marked (generated) are written by a script and never edited by hand.

```
plugin.source.json                       the one source of every manifest
.claude-plugin/marketplace.json          Claude marketplace "strongly", "strongly-stable" on stable (generated)
.agents/plugins/marketplace.json         Codex marketplace (generated)
.cursor-plugin/marketplace.json          Cursor marketplace (generated)
skill.lock                               the skill commit the plugin ships
scripts/build-manifests.sh               writes or checks every manifest from plugin.source.json, per channel
scripts/validate-claude.sh               claude plugin validate --strict for a channel
scripts/release-skill.sh                 prepares the release of a changed skill
scripts/sync-skill.sh                    writes or checks the bundled skill
tests/                                   hook tests
plugins/strongly/
  .claude-plugin/plugin.json             Claude plugin manifest, Strongly address option (generated)
  .mcp.json                              Claude: strongly (remote, at the Strongly address) (generated)
  plugin.json                            Agent Plugins / OpenAI manifest, listing and review cases (generated)
  mcp.json                               Agent Plugins / OpenAI / Cursor: strongly (remote, OAuth via CIMD) (generated)
  .cursor-plugin/plugin.json             Cursor plugin manifest (generated)
  .antigravity-plugin/plugin.json        Antigravity plugin manifest (generated)
  mcp_config.json                        Antigravity: strongly (remote, OAuth) (generated)
  hooks/                                 Claude SessionStart: checks the address and the CLI
  skills/strongly/                       the Strongly skill (generated)
  skills/{setup,deploy,logs,workspace}/  commands
  agents/strongly-debugger.md            agent: finds why something fails (reads only)
  evals/                                 eval suite and MCP server mocks
  assets/icon.png                        icon
  assets/icon-padded.png                 the same icon with a 10% clear border (Antigravity)
```

MIT licensed (see `LICENSE`).
