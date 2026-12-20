---
name: deploy
description: Deploys a folder on this computer as a Strongly app and reports its URL.
when_to_use: The user runs /strongly:deploy to deploy, ship or publish local code to Strongly.
argument-hint: "[folder] [app name]"
# A deploy changes what runs for the app's users: it starts only when the user
# runs /strongly:deploy, never because Claude decided to.
disable-model-invocation: true
---

# Deploy a local folder to Strongly

Deploy `$ARGUMENTS` (a folder, default the current one, and optionally the app's
name) with the `deploy_local_folder` tool of the `strongly-local` MCP server, the
Strongly CLI's local tools.

1. If no `strongly-local` tools are listed, the Strongly CLI is not set up for
   Claude Code. Tell the user to install it
   (`brew install strongly-ai/tap/strongly`, or
   `curl -fsSL https://www.strongly.ai/install.sh | sh`) and run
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
   A build and rollout often take longer than one tool call waits. Then the
   tool answers `"status": "running"` with a `jobId` while the deploy goes on
   on this computer. Call `get_local_job` with that `jobId`: it waits up to
   about 40 seconds and returns the result once the deploy has ended, or
   `running` again; call it again until it answers with the result. Tell the
   user the deploy is still building between calls. Never call
   `deploy_local_folder` again for the same folder while its job runs: that
   starts a second deploy. If the user asks to stop, call `cancel_local_job`
   with the `jobId`.
5. Report the URL. On a failed build or rollout, show the log tail the tool
   returned, explain the cause, and offer a fix.
