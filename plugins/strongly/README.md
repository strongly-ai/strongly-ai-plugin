# Strongly plugin

Build with your assistant in Claude Code, Codex, GitHub Copilot, Cursor or
Antigravity, then deploy and run it on Strongly, the production runtime for AI
apps, agents, and workflows. Ask in plain language:

- **Your code, live:** build an app in this folder, deploy it to Strongly, read
  its logs, fix it and deploy again.
- **Workflows and agents:** build, test and run workflows, find out why a run
  failed, and create and deploy agents.
- **Projects, workspaces and data:** list and create them, start, stop or sync
  a workspace, and use your databases and data sources.
- **AI Gateway:** give your apps and workflows the models in your AI Gateway.
- **STAN, when you want it:** ask Strongly's own assistant for advice, for
  example on a failure you cannot explain.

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

This installs the Latest channel; for released versions only, see
[Channels](https://github.com/strongly-ai/strongly-ai-plugin#channels).

The Strongly CLI signs in the same way: Strongly Cloud by default, another
install with `strongly login --server <url>` (or `STRONGLY_SERVER`). Use the
same install as the plugin's **Strongly address**.

## What it contains

| Part | What it does |
| --- | --- |
| Option **Strongly address** | The Strongly install the plugin connects to: Strongly Cloud by default, or your company's own. Change it in `/config` or with `claude plugin configure strongly`. |
| MCP server `strongly` | Your install's MCP server, at the Strongly address followed by `/mcp`. You sign in with your Strongly account (OAuth) the first time a tool is used. |
| Skill `strongly` | How the Strongly platform works, and when to use the MCP tools, the CLI or the API. |
| `/strongly:setup` | Checks the connection to your Strongly account, the Strongly CLI's local tools and this folder's link to an app, and says the one next step. Start here. |
| Agent `strongly-debugger` | Finds why an app, agent or workflow run fails from its status and logs, and returns the cause, the evidence and the fix. It only reads. |
| `/strongly:deploy [folder] [app]` | Deploys a local folder as an app (needs the Strongly CLI's local tools). Runs only when you type it. |
| `/strongly:logs <app> [seconds]` | Reads or follows an app's logs and explains errors. |
| `/strongly:workspace <workspace> [status\|start\|push\|pull\|terminal]` | Checks or starts a workspace, and moves files between this computer and it. Runs only when you type it. |
| SessionStart hook | When a session starts, says if the Strongly address cannot work, and (once) if the Strongly CLI is missing. |

## What it reads, writes and sends

| Part | Reads | Writes | Network |
| --- | --- | --- | --- |
| MCP server `strongly` | Nothing on this computer | Nothing on this computer; Claude Code keeps the sign-in in its own credential store | Only the Strongly address you set (Strongly Cloud, `cloud.strongly.ai`, by default): the tool calls Claude makes, as you, with your permissions |
| SessionStart hook | The plugin's **Strongly address** option, and `PATH` to find whether the `strongly` command is installed | One empty file, `cli-notice-shown`, in the plugin's own data folder (`CLAUDE_PLUGIN_DATA`), so the CLI notice is shown only once | None |
| Skills | Nothing themselves; they tell Claude which tools to use. `/strongly:setup` reads this folder's `.strongly/project.json` and, when Bash is allowed, runs `strongly auth status --offline` | Nothing | None (`--offline` contacts no server) |
| Agent `strongly-debugger` | Files in this folder that an error names, and the app's, agent's or run's status and logs through the `strongly` server | Nothing | Only your Strongly install |
| `/strongly:deploy` and `/strongly:workspace` | The folder you name, through the Strongly CLI's local tools | Files you pull from a workspace, where you say | Only your Strongly install, through the CLI |

The plugin collects no telemetry and runs no other program than the hook's
`sh` script.

## Files on this computer: the Strongly CLI

Deploying a folder, pushing and pulling workspace code, uploading local files
and following logs live use the Strongly CLI's local tools (`strongly-local`):

```bash
brew install strongly-ai/tap/strongly     # or: curl -fsSL https://www.strongly.ai/install.sh | sh
strongly setup claude                     # signs you in and adds the local tools
```

## Support

- Support: https://www.strongly.ai/support.html
- Documentation: https://docs.strongly.ai

## Privacy policy

The [Strongly Cloud Privacy Policy](https://www.stronglycloud.com/privacy/)
covers Strongly Cloud and the AI assistants you connect to it. In short:

- We keep your data while you have an account.
- If you stop paying and your subscription ends, we delete it 30 days later.
- If you close your account, we delete it within 72 hours.
- Backups, and records the law requires, are kept as the policy describes.

If you use your company's own Strongly install, your company decides how long
its data is kept.
