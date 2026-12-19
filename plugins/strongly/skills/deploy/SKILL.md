---
name: deploy
description: Deploy a folder on this computer as a Strongly app and report its URL. Use when the user asks to deploy, ship or publish local code to Strongly.
argument-hint: "[folder] [app name]"
---

# Deploy a local folder to Strongly

Deploy `$ARGUMENTS` (a folder, default the current one, and optionally the app's
name) with the `deploy_local_folder` tool of the `strongly-local` MCP server, the
Strongly CLI's local tools.

1. If no `strongly-local` tools are listed, the Strongly CLI is not set up for
   Claude Code. Tell the user to install it
   (`brew install strongly-ai/tap/strongly`, or
   `curl -fsSL https://strongly.ai/install.sh | sh`) and run
   `strongly setup claude`, which signs them in and adds the local tools, then
   stop. Never ask for an API key or upload the folder another way.
2. Check that the folder can be built as a container: a `Dockerfile`, or a
   project the Strongly skill's app guide says the platform builds, with a
   `strongly.manifest.yaml`. If something is missing, say what and offer to add
   it before deploying.
3. Find out whether the app exists (`list_apps` on the `strongly` server). A new
   app needs a size: ask the user for an environment (`environmentId`) or for
   `cpu` and `memory` (for example `0.5` and `1GB`). Never pick one silently.
4. Call `deploy_local_folder` with `path`, `app` and, for a new app, the size.
   It honours `.gitignore` and `.stronglyignore`, waits for the build and the
   rollout, and returns the URL.
5. Report the URL. On a failed build or rollout, show the log tail the tool
   returned, explain the cause, and offer a fix.
