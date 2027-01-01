# Strongly

Build with Claude, then deploy and run it on Strongly Cloud, the production
runtime for AI apps, agents, and workflows. Ask in plain language:

- **Your code, live:** build an app, deploy it to Strongly, read its logs, fix it
  and deploy again.
- **Workflows and agents:** build, test and run workflows, find out why a run
  failed, and create and deploy agents.
- **Projects, workspaces and data:** list and create them, start or stop a
  workspace, and use your databases and data sources.
- **AI Gateway:** give your apps and workflows the models in your AI Gateway.

Everything runs as you, with your permissions. You need a Strongly Cloud account;
Claude opens the sign-in page the first time a Strongly tool is used.

## What it contains

| Part | What it does |
| --- | --- |
| MCP server `strongly` | Strongly Cloud's own server, `https://cloud.strongly.ai/mcp`. You sign in with your Strongly account (OAuth). |
| Skill `strongly` | How the Strongly platform works, and which tool to use. |
| `/strongly:setup` | Checks the connection to your account and says the one next step. Start here. |
| `/strongly:deploy [folder] [app]` | Deploys a folder on this computer as an app. Runs only when you type it. Needs the Strongly CLI. |
| `/strongly:logs <app>` | Reads an app's logs and explains errors. |
| `/strongly:workspace <workspace>` | Checks or starts a workspace, and moves files between this computer and it. Runs only when you type it. Needs the Strongly CLI. |
| Agent `strongly-debugger` | Finds why an app, agent or workflow run fails. It only reads. |

The Strongly CLI is optional and separate:
[install it](https://docs.strongly.ai/docs/ai-tools/cli) when you want Claude to
deploy folders from this computer.

## What it reads and sends

- The plugin holds no program and no hook. It collects no telemetry.
- Claude's calls go to `cloud.strongly.ai`, as you. Strongly answers with what your
  own account may see.
- The debugger reads files in your folder that an error names.

## Support and privacy

- Support: https://www.strongly.ai/support.html
- Documentation: https://docs.strongly.ai
- [Privacy policy](https://www.stronglycloud.com/privacy/): your data is kept while
  you have an account, for 30 days after a subscription ends, and is deleted within
  72 hours when you close your account.

Your company runs its own Strongly? Use the plugin from
[our repository](https://github.com/strongly-ai/strongly-ai-plugin), which connects to
any Strongly address.
