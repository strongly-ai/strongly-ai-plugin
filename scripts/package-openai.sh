#!/bin/sh
# scripts/package-openai.sh [OUT.zip]
#
# Writes the ZIP that is uploaded to OpenAI's plugin portal
# (platform.openai.com/plugins; ChatGPT and Codex share one directory), from
# what is committed at HEAD. Default: dist/strongly-openai-VERSION.zip.
#
# It holds only what that directory reads: plugin.json (the listing and the
# review cases), mcp.json (the one remote server), skills/, assets/ and the
# license. The directory refuses a package with lifecycle hooks, so the Claude
# Code SessionStart hook stays out, with the files of the other assistants, the
# Claude agent and the evals.
#   https://developers.openai.com/plugins/build/plugins
#   https://developers.openai.com/plugins/deploy/submission
#
# Needs git, jq and zip.

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
version=$(git -C "$root" show HEAD:plugin.source.json | jq -r .version)
out=${1:-"$root/dist/strongly-openai-$version.zip"}
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM

git -C "$root" archive HEAD:plugins/strongly plugin.json mcp.json skills assets/icon.png | tar -x -C "$work"
git -C "$root" show HEAD:LICENSE >"$work/LICENSE"

problems=$(
  cd "$work"
  [ ! -e hooks ] || echo "hooks/ is in the package"
  jq -r '
    (if has("hooks") then "plugin.json declares hooks" else empty end),
    (.extensions["com.openai"] as $o
      | ($o.interface | to_entries[] | select(.key | test("URL$")) | select(.value | test("^https://") | not)
         | "\(.key) is not https"),
        (if ($o.review.test_cases.positive | length) == 5 then empty else "the review needs exactly 5 positive cases" end),
        (if ($o.review.test_cases.negative | length) == 3 then empty else "the review needs exactly 3 negative cases" end))
  ' plugin.json
  jq -r 'if (.mcpServers | length) == 1 then empty else "mcp.json must hold exactly one server" end' mcp.json
  for file in $(jq -r '.extensions["com.openai"].interface | .logo, .composerIcon' plugin.json | sort -u); do
    [ -f "$file" ] || echo "$file is named by plugin.json and is not in the package"
  done
)
if [ -n "$problems" ]; then
  echo "The package breaks the directory's rules:" >&2
  echo "$problems" | sed 's/^/  /' >&2
  exit 1
fi

mkdir -p "$(dirname "$out")"
rm -f "$out"
(cd "$work" && zip -q -X -r "$out" .)
echo "wrote $out"
jq -e '.extensions["com.openai"].review.demo_recording_url' "$work/plugin.json" >/dev/null \
  || echo "Before submitting: set openai.review.demo_recording_url in plugin.source.json (the portal requires it)."
