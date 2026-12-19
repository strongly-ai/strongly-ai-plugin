---
name: setup
description: Checks that Strongly is ready to use from this computer - the connection to the Strongly account, the Strongly CLI and its local tools, and this folder's link to an app - and says the one next step.
when_to_use: The user runs /strongly:setup, asks how to get started with Strongly, or asks whether Strongly is set up or connected.
---

# Check the Strongly setup

Check each part below in order, then answer with a short checklist (one line
per part: ready, or what is missing) and **one** next step: the first part
that is not ready. Never ask for an API key, a password or a token; sign-in
always happens in the browser.

## 1. The connection to the Strongly account

The plugin connects to the Strongly at `${user_config.server_url}` (its
**Strongly address** option). Call `get_current_user` on the `strongly` MCP
server.

- It answers: ready. Report who is signed in (name or email), the
  organization, and `${user_config.server_url}`.
- No `strongly` tools are listed, or the call asks to authenticate: not
  connected. The next step is to run `/mcp`, choose **strongly** and sign in in
  the browser that opens. If the user's company runs its own Strongly, first
  set the plugin's **Strongly address** in `/config` (or
  `claude plugin configure strongly`) and restart Claude Code.
- It answers 403 or says the connection was revoked: the connection was
  disconnected in Strongly (Profile > Connected AI apps) or an administrator
  turned AI clients off. The next step is to sign in again from `/mcp`; if that
  is refused too, the user's Strongly administrator has to turn AI clients on.

## 2. The Strongly CLI and its local tools

These are only needed for work on files on this computer: deploying a folder,
pushing or pulling a workspace's files, uploading to a volume, following logs
live.

- The `strongly-local` tools (`deploy_local_folder`, `push_to_workspace`, ...)
  are listed: ready.
- They are not listed: if the session's context says the Strongly CLI is
  installed, the next step is `strongly setup claude` in a terminal; if it says
  the CLI is missing, the next step is to install it with
  `brew install strongly-ai/tap/strongly` (or
  `curl -fsSL https://strongly.ai/install.sh | sh`) and then run
  `strongly setup claude`. Say these are optional when the user only works
  through the dashboard and the `strongly` tools.
- When Bash is allowed, `strongly auth status --offline --json` shows whether
  the CLI is signed in to the same install as the plugin (its active install's
  `server` is `${user_config.server_url}`) without contacting any server;
  report a different install as a problem to fix with
  `strongly login --server ${user_config.server_url}`.

## 3. This folder's app

Read `.strongly/project.json` in the current folder or the nearest folder
above it.

- It exists: report the app (`appName`) and install (`server`) it links to, and
  that deploys, logs and env commands run here act on that app.
- It does not: say the folder is not linked, which is fine. If the folder holds
  an app to deploy (a `Dockerfile`, `package.json`, `requirements.txt` or
  `strongly.manifest.yaml`), suggest `strongly init` to link it, or
  `/strongly:deploy` to create the app with the first deploy.

## Answer

```
Strongly setup
- Account: ready - signed in as <who> on <address>
- CLI local tools: not set up (optional, for deploying from this computer)
- This folder: not linked
Next: <the one step>
```
