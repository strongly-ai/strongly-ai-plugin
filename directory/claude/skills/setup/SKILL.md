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

The plugin connects to Strongly Cloud, https://cloud.strongly.ai. Call `get_current_user` on the `strongly` MCP server.

- It answers: ready. Report who is signed in (name or email), the
  organization, and the address.
- No `strongly` tools are listed, or the call asks to authenticate: not
  connected. The next step is to sign in to the `strongly` server in the
  browser the assistant opens (in Claude Code: run `/mcp` and choose
  **strongly**). If the user's company runs its own Strongly, this
  plugin does not reach it: `strongly setup claude --server <url>` (the Strongly
  CLI) connects Claude Code to it.
- The `strongly` server failed to connect with an HTTP error that is not a
  sign-in (404, 405, a 5xx, or the address does not answer): Strongly
  Cloud cannot be reached from here. Signing in again will not help. Report the
  error. The next step is to open https://cloud.strongly.ai in a browser: when
  that fails too, the network or Strongly Cloud is down.
- It answers 403 or says the connection was revoked: the connection was
  disconnected in Strongly (Profile > Connected AI apps) or an administrator
  turned AI clients off. The next step is to sign in again; if that is refused
  too, the user's Strongly administrator has to turn AI clients on.

## 2. The Strongly CLI and its local tools

These are only needed for work on files on this computer: deploying a folder,
pushing or pulling a workspace's files, uploading to a volume, following logs
live.

- The `strongly-local` tools (`deploy_local_folder`, `push_to_workspace`, ...)
  are listed: ready.
- They are not listed: if the CLI is installed, the next step is
  `strongly setup <assistant>` in a terminal (`strongly setup claude` in Claude
  Code); if it is missing, the next step is to install it as
  https://docs.strongly.ai/docs/ai-tools/cli says, and then run that setup. Say these are optional when the user only works
  through the dashboard and the `strongly` tools.
- When Bash is allowed, `strongly auth status --offline --json` shows whether
  the CLI is signed in to the same install as the plugin (its active install's
  `server` is the address above) without contacting any server; report a
  different install as a problem to fix with `strongly login --server <address>`.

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
