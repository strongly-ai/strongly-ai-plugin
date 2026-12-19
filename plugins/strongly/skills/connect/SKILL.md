---
name: connect
description: Point Claude Code at a company's own Strongly install instead of Strongly Cloud.
argument-hint: "<https://your-strongly-url>"
disable-model-invocation: true
---

# Connect to your company's Strongly

This plugin connects to Strongly Cloud (`https://cloud.strongly.ai/mcp`) by
default. To use a company's own Strongly install at `$ARGUMENTS`:

1. If `$ARGUMENTS` is empty, ask the user for their Strongly address (the URL
   they open the Strongly dashboard at), then continue.
2. Run, in the user's terminal (ask before running it):

   ```bash
   strongly setup claude --server $ARGUMENTS
   ```

   If `strongly` is not installed, install it first:
   `curl -fsSL https://strongly.ai/install.sh | sh`, or
   `brew install strongly-ai/tap/strongly`.

   This command does three things:
   - It signs the CLI in to that install through the browser.
   - It adds the install's MCP server as `strongly` and the local tools as
     `strongly-local` in the user's Claude Code configuration.
   - It installs the Strongly skill.
3. The plugin's own server (shown in `/mcp` as the plugin's `strongly`) still
   points at Cloud. If the user has no Cloud account, tell them to disable it
   in `/mcp` so that only their company's server answers. If `setup` reports
   that a `strongly` server of their own already points somewhere else, it
   prints the command that removes it; run that only with the user's OK.
4. Tell the user to run `/mcp`, choose their `strongly` server and sign in.
   Then check the connection by calling `list_projects`.

For a whole team, run `strongly setup claude --server <url> --project` in the
repository instead. It writes `.mcp.json` and `.claude/skills`, which the team
commits.
