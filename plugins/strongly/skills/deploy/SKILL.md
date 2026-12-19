---
name: deploy
description: Deploy a folder on this computer as a Strongly app and report its URL. Use when the user asks to deploy, ship or publish local code to Strongly.
argument-hint: "[folder] [app name]"
---

# Deploy a local folder to Strongly

Deploy `$ARGUMENTS` (a folder, default the current one, and optionally the app's
name) with the `deploy_local_folder` tool of the `strongly-local` MCP server.

1. If `strongly-local` is not connected, tell the user to install the Strongly
   CLI (`curl -fsSL https://strongly.ai/install.sh | sh` or
   `brew install strongly-ai/tap/strongly`) and run `strongly setup claude`,
   then stop.
2. Check that the folder can be built as a container: a `Dockerfile`, or a
   project the Strongly skill's app guide says the platform builds. If neither,
   say what is missing and offer to add it before deploying.
3. Find out whether the app exists (`list_apps` on the `strongly` server). A new
   app needs a size: ask the user for an environment (`environmentId`) or for
   `cpu` and `memory` (for example `0.5` and `1GB`). Never pick one silently.
4. Call `deploy_local_folder` with `path`, `app` and, for a new app, the size.
   It honours `.gitignore` and `.stronglyignore`, waits for the build and the
   rollout, and returns the URL.
5. Report the URL. On a failed build or rollout, show the log tail the tool
   returned, explain the cause, and offer a fix.
