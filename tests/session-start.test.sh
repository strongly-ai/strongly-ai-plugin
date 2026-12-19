#!/bin/sh
# tests/session-start.test.sh
#
# Tests plugins/strongly/hooks/session-start.sh, the plugin's SessionStart hook,
# in every state it reports: CLI missing (told once), CLI installed, and each
# Strongly address that cannot work. Every answer must be valid JSON in the
# shape Claude Code reads. Needs jq. Run: sh tests/session-start.test.sh

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
hook="$root/plugins/strongly/hooks/session-start.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM

# A PATH with the tools the hook uses (sh, sed, tr, mkdir) and no strongly.
mkdir -p "$work/bin-none" "$work/bin-cli"
for tool in sh sed tr mkdir; do
  ln -s "$(command -v "$tool")" "$work/bin-none/$tool"
  ln -s "$(command -v "$tool")" "$work/bin-cli/$tool"
done
printf '#!/bin/sh\nexit 0\n' >"$work/bin-cli/strongly"
chmod +x "$work/bin-cli/strongly"

failures=0
run=0

# hook PATHDIR DATADIR URL: the hook's answer.
hook() {
  env -i PATH="$1" CLAUDE_PLUGIN_DATA="$2" CLAUDE_PLUGIN_OPTION_SERVER_URL="$3" sh "$hook"
}

# expect NAME ANSWER JQ-FILTER: the filter is true for the answer.
expect() {
  run=$((run + 1))
  if printf '%s' "$2" | jq -e "$3" >/dev/null 2>&1; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    echo "     filter: $3"
    echo "     answer: $2"
    failures=$((failures + 1))
  fi
}

shape='.hookSpecificOutput.hookEventName == "SessionStart" and (.hookSpecificOutput.additionalContext | type == "string" and length > 0)'

# CLI missing: the user is told once, Claude every session.
data="$work/data-missing"
first=$(hook "$work/bin-none" "$data" https://cloud.strongly.ai)
expect "CLI missing: valid answer" "$first" "$shape"
expect "CLI missing: user told how to install" "$first" '.systemMessage | test("brew install strongly-ai/tap/strongly") and test("strongly setup claude")'
expect "CLI missing: Claude told the local tools are not available" "$first" '.hookSpecificOutput.additionalContext | test("not installed") and test("deploy_local_folder") and test("Never ask for an API key")'
second=$(hook "$work/bin-none" "$data" https://cloud.strongly.ai)
expect "CLI missing, second session: user not told again" "$second" 'has("systemMessage") | not'
expect "CLI missing, second session: Claude still told" "$second" '.hookSpecificOutput.additionalContext | test("not installed")'

# No data folder: nothing can remember the notice, so the user is not told.
nodata=$(hook "$work/bin-none" "" https://cloud.strongly.ai)
expect "CLI missing, no data folder: no user message" "$nodata" "($shape) and (has(\"systemMessage\") | not)"

# CLI installed: nothing for the user; Claude knows where the CLI is.
installed=$(hook "$work/bin-cli" "$work/data-cli" https://strongly.example.com)
expect "CLI installed: no user message" "$installed" "($shape) and (has(\"systemMessage\") | not)"
expect "CLI installed: Claude told where, and how to add the local tools" "$installed" ".hookSpecificOutput.additionalContext | test(\"installed at $work/bin-cli/strongly\") and test(\"strongly setup claude\")"

# Addresses that work.
for url in https://cloud.strongly.ai https://strongly.example.com/strongly http://localhost:3000 http://127.0.0.1; do
  answer=$(hook "$work/bin-cli" "$work/data-cli" "$url")
  expect "address $url: accepted" "$answer" 'has("systemMessage") | not'
done

# Addresses that cannot work: the user is told every session, with the fix.
for pair in \
  'https://cloud.strongly.ai/|ends with a slash' \
  'https://cloud.strongly.ai/mcp|ends with /mcp' \
  'https://cloud.strongly.ai/mcp/|ends with /mcp' \
  'http://strongly.example.com|must start with https://' \
  'cloud.strongly.ai|must start with https://' \
  '|is empty' \
  'https://strongly.example.com/"x\y/|ends with a slash'; do
  url=${pair%%|*}
  problem=${pair#*|}
  for attempt in 1 2; do
    answer=$(hook "$work/bin-cli" "$work/data-cli" "$url")
    expect "address \"$url\" ($attempt): user told \"$problem\" and how to fix it" "$answer" ".systemMessage | contains(\"$problem\") and contains(\"claude plugin configure strongly\")"
    expect "address \"$url\" ($attempt): Claude told the server cannot connect" "$answer" '.hookSpecificOutput.additionalContext | test("cannot connect")'
  done
done

# No address option in the environment at all: nothing to check.
unset_answer=$(env -i PATH="$work/bin-cli" CLAUDE_PLUGIN_DATA="$work/data-cli" sh "$hook")
expect "no address option: no user message" "$unset_answer" "($shape) and (has(\"systemMessage\") | not)"

# A wrong address and a missing CLI together: both in one message.
both=$(hook "$work/bin-none" "$work/data-both" https://cloud.strongly.ai/)
expect "wrong address and CLI missing: one message with both" "$both" '.systemMessage | test("ends with a slash") and test("install the Strongly CLI")'

echo "$((run - failures))/$run passed"
[ "$failures" -eq 0 ]
