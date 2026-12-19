# Strongly plugin

Use Strongly from Claude and Codex. Strongly is a platform for apps, data,
models, agents and workflows. Ask your assistant about it in plain language:

- **Projects and workspaces:** list projects and workspaces, create them, and
  start, stop or sync them.
- **Apps:** create and deploy apps, and read their status and logs.
- **Workflows and agents:** build and run workflows, and create and deploy
  agents.
- **AI Gateway:** use the models in your AI Gateway.
- **STAN:** hand a multi-step task to STAN, Strongly's assistant. STAN works in
  a session you can also open in the Strongly dashboard.

Everything runs as you, with your permissions.

## Install

In Claude Code:

```
/plugin install strongly --marketplace strongly-ai/strongly-ai-plugin
```

Then run `/mcp`, choose `strongly` and sign in with your Strongly account.

## What it contains

| Part | What it does |
| --- | --- |
| MCP server `strongly` | Strongly Cloud's MCP server, `https://cloud.strongly.ai/mcp`. You sign in with your Strongly account (OAuth) the first time a tool is used. |
| MCP server `strongly-local` (Claude Code) | `strongly mcp` from the Strongly CLI. These tools work with files on your computer: deploy a folder, push and pull workspace files, upload data, follow logs. It needs the CLI installed. |
| Skill `strongly` | How the Strongly platform and its API work. |
| `/strongly:deploy [folder] [app]` | Deploys a local folder as an app. |
| `/strongly:logs <app> [seconds]` | Follows an app's logs and explains errors. |
| `/strongly:workspace <workspace> [start\|push\|pull\|terminal]` | Moves files between this computer and a workspace. |
| `/strongly:connect <url>` | Points Claude Code at your company's own Strongly install. |

## The Strongly CLI (for the local tools)

```bash
curl -fsSL https://strongly.ai/install.sh | sh
# or: brew install strongly-ai/tap/strongly
strongly login
```

## Support

- Documentation: https://docs.strongly.ai
- Privacy policy: https://strongly.ai/legal/privacy.html
