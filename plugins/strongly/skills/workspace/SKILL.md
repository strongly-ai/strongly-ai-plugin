---
name: workspace
description: Works with a Strongly workspace from this computer - checks or starts it, pushes or pulls project files, and opens a terminal in it.
when_to_use: The user runs /strongly:workspace to move code between this computer and a Strongly workspace, start one, or open its terminal.
argument-hint: "<workspace> [status|start|push <path>|pull [dest]|terminal]"
# Pushing and pulling overwrite files (in the workspace's project code, or on
# this computer) and starting a workspace uses compute: it starts only when the
# user runs /strongly:workspace, never because Claude decided to.
disable-model-invocation: true
---

# Work with a Strongly workspace

Act on the workspace and action in `$ARGUMENTS`.

- **No action, or `status`:** call `list_workspaces` on the `strongly` server
  and report the workspace's status, environment and project.
- **`start`:** call `search_tools` on the `strongly` server with "start a
  workspace", then `call_tool` (the `callWith` it gives a tool that changes
  something) with the tool it names and the workspace's id.
  Report that it is starting, and check `get_workspace` until it is running.
- **`push <path>`:** call `push_to_workspace` on the `strongly-local` server.
  - It commits the local text files to the workspace's project code and syncs
    the workspace.
  - If it refuses binary files, offer `upload_to_volume` for them, or adding
    them to `.stronglyignore`.
  - If the sync reports a merge conflict, tell the user to resolve it in the
    workspace.
- **`pull [dest]`:** call `pull_from_workspace` on the `strongly-local`
  server.
  - It syncs the workspace, then writes its project code into `dest` (default:
    the current folder), replacing local files of the same name. Confirm with
    the user before pulling into a folder that has uncommitted changes.
  - List any files it reports as not pulled.
- **`terminal`:** call `open_workspace_terminal` on the `strongly-local` server
  and give the user the command it returns, to run in their own terminal.

The workspace must be running, and in a project, for push and pull to work.
Push, pull and terminal need the Strongly CLI's local tools: if no
`strongly-local` tools are listed, tell the user to install the CLI
(`brew install strongly-ai/tap/strongly`, or
`curl -fsSL https://www.strongly.ai/install.sh | sh`) and run
`strongly setup claude`.
