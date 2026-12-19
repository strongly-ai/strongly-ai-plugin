# Strongly plugin

Use Strongly from Claude and Codex. Strongly is a platform for apps, data,
models, agents and workflows. Ask your assistant about it in plain language:

- **Projects and workspaces:** list projects and workspaces, create them, and
  start, stop or sync them.
- **Apps:** create and deploy apps, and read their status and logs.
- **Workflows and agents:** build and run workflows, find out why a run failed,
  and create and deploy agents.
- **AI Gateway:** use the models in your AI Gateway.
- **STAN:** hand a multi-step task to STAN, Strongly's assistant. STAN works in
  a session you can also open in the Strongly dashboard.

Everything runs as you, with your permissions.

## Install

In Claude Code:

```bash
claude plugin marketplace add strongly-ai/strongly-ai-plugin
claude plugin install strongly@strongly
```

When asked for the **Strongly address**, keep `https://cloud.strongly.ai` for
Strongly Cloud or enter your company's Strongly address. Then ask about
Strongly; your browser opens to approve the connection the first time.

The Strongly CLI signs in the same way: Strongly Cloud by default, another
install with `strongly login --server <url>` (or `STRONGLY_SERVER`). Use the
same install as the plugin's **Strongly address**.

## What it contains

| Part | What it does |
| --- | --- |
| Option **Strongly address** | The Strongly install the plugin connects to: Strongly Cloud by default, or your company's own. Change it in `/config` or with `claude plugin configure strongly`. |
| MCP server `strongly` | Your install's MCP server, at the Strongly address followed by `/mcp`. You sign in with your Strongly account (OAuth) the first time a tool is used. |
| Skill `strongly` | How the Strongly platform works, and when to use the MCP tools, the CLI or the API. |
| `/strongly:deploy [folder] [app]` | Deploys a local folder as an app (needs the Strongly CLI's local tools). |
| `/strongly:logs <app> [seconds]` | Reads or follows an app's logs and explains errors. |
| `/strongly:workspace <workspace> [status\|start\|push\|pull\|terminal]` | Checks or starts a workspace, and moves files between this computer and it. |
| SessionStart hook | When a session starts, says if the Strongly address cannot work, and (once) if the Strongly CLI is missing. It reads nothing but its own settings and makes no network call. |

## Files on this computer: the Strongly CLI

Deploying a folder, pushing and pulling workspace code, uploading local files
and following logs live use the Strongly CLI's local tools (`strongly-local`):

```bash
brew install strongly-ai/tap/strongly     # or: curl -fsSL https://strongly.ai/install.sh | sh
strongly setup claude                     # signs you in and adds the local tools
```

## Support

- Support: https://www.strongly.ai/support.html
- Documentation: https://docs.strongly.ai
- Privacy policy: https://strongly.ai/legal/privacy.html
