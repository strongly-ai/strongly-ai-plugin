#!/bin/sh
# plugins/strongly/hooks/session-start.sh
#
# The Strongly plugin's SessionStart hook. It runs when a Claude Code session
# starts and prints one JSON answer (https://code.claude.com/docs/en/hooks):
#
# - It checks the plugin's "Strongly address" option (the install the plugin's
#   MCP server connects to) and tells the user, every session, when the address
#   cannot work: not https, a trailing slash, or "/mcp" already on the end.
# - It tells Claude whether the Strongly CLI is on this computer, so Claude
#   knows whether the local tools (deploys and file sync from this computer)
#   can exist, and how the user adds them.
# - When the CLI is missing it tells the user once, the first time (a marker in
#   the plugin's data folder remembers it was said).
#
# It reads only the environment Claude Code gives a plugin hook
# (CLAUDE_PLUGIN_DATA, CLAUDE_PLUGIN_OPTION_SERVER_URL) and PATH, makes no
# network call, and always exits 0: a check that cannot run must never stop a
# session from starting.

set -u

# json_escape VALUE: VALUE as the inside of a JSON string.
json_escape() {
  printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | tr -d '\n\r\t'
}

install_cmd='brew install strongly-ai/tap/strongly (or: curl -fsSL https://www.strongly.ai/install.sh | sh)'
local_tools='deploy_local_folder, push_to_workspace, pull_from_workspace, upload_to_volume, follow_app_logs, open_workspace_terminal'

user_message=''
context=''

# --- The Strongly address -----------------------------------------------------
# Claude Code exports every option to plugin hooks; when the variable is not
# set at all there is no address to check.
server_url=${CLAUDE_PLUGIN_OPTION_SERVER_URL-}
address_problem=''
case "${CLAUDE_PLUGIN_OPTION_SERVER_URL+set}:$server_url" in
  :*) ;;
  set:) address_problem='it is empty' ;;
esac
case "$server_url" in
  '') ;;
  */mcp | */mcp/) address_problem='it ends with /mcp; give the address you open Strongly at, without /mcp' ;;
  */) address_problem='it ends with a slash; remove the trailing slash' ;;
  https://?*) ;;
  http://localhost | http://localhost:* | http://127.0.0.1 | http://127.0.0.1:*) ;;
  *) address_problem='it must start with https://' ;;
esac
if [ -n "$address_problem" ]; then
  user_message="Strongly plugin: the Strongly address \"$server_url\" cannot work: $address_problem. Change it in /config (Strongly address) or with: claude plugin configure strongly. Then restart Claude Code."
  context="The Strongly plugin's address option (\"$server_url\") is wrong ($address_problem), so the strongly MCP server cannot connect until the user fixes it in /config or with \`claude plugin configure strongly\`."
fi

# --- The Strongly CLI ---------------------------------------------------------
cli_path=$(command -v strongly 2>/dev/null || true)
if [ -n "$cli_path" ]; then
  cli_context="The Strongly CLI is installed at $cli_path. Its local tools ($local_tools) come from the strongly-local MCP server; if they are not listed, the user adds them with \`strongly setup claude\` in a terminal."
else
  cli_context="The Strongly CLI is not installed on this computer, so the local tools ($local_tools) are not available. Everything else on Strongly works through the strongly MCP server's tools. When the user asks for work on files on this computer (deploy this folder, push or pull a workspace's code, upload local files to a volume, follow logs live), tell them to install the CLI with $install_cmd and then run \`strongly setup claude\`, which signs them in and adds the local tools. Never ask for an API key instead."
  marker_dir=${CLAUDE_PLUGIN_DATA:-}
  if [ -n "$marker_dir" ] && [ ! -e "$marker_dir/cli-notice-shown" ]; then
    if mkdir -p "$marker_dir" 2>/dev/null && : >"$marker_dir/cli-notice-shown" 2>/dev/null; then
      cli_message="Strongly plugin: to deploy and sync files from this computer, install the Strongly CLI: $install_cmd, then run: strongly setup claude. Everything else works now through the strongly MCP server."
      if [ -n "$user_message" ]; then
        user_message="$user_message $cli_message"
      else
        user_message=$cli_message
      fi
    fi
  fi
fi
if [ -n "$context" ]; then
  context="$context $cli_context"
else
  context=$cli_context
fi

# --- The answer ---------------------------------------------------------------
printf '{'
if [ -n "$user_message" ]; then
  printf '"systemMessage":"%s",' "$(json_escape "$user_message")"
fi
printf '"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$(json_escape "$context")"
exit 0
