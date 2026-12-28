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
# Claude agent and the evals. The server and the listing are every client's: the
# one address, /mcp (the directory locks an app's address once it exists). A
# plugin sells no credits (5.1), so the skill's reference leaves out how credits
# are bought. ChatGPT and Codex are shown the server's listed tools without the
# four that find and call the others, so the skill leaves out how those are used.
#   https://developers.openai.com/plugins/build/plugins
#   https://developers.openai.com/plugins/plugin-guidelines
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

account="$work/skills/strongly/references/account.md"
awk '
  /^\| [A-Z]+ \| `\/organizations\/:id\/credit-(purchases|settings)`/ { next }
  /^On Strongly Cloud \(the credit-settings/ { buying = 1 }
  /^---$/ { buying = 0 }
  !buying
' "$account" >"$account.new"
mv "$account.new" "$account"

skill="$work/skills/strongly/SKILL.md"
awk '
  /^- \*\*/ { finding = /^- \*\*With `search_tools` listed/ }
  /^#/ { finding = 0 }
  !finding
' "$skill" >"$skill.new"
mv "$skill.new" "$skill"

problems=$(
  cd "$work"
  [ ! -e hooks ] || echo "hooks/ is in the package"
  jq -r '
    (if has("hooks") then "plugin.json declares hooks" else empty end),
    (.extensions["com.openai"] as $o
      # Types and limits: the field reference of the submission page.
      | def text($path; $max): ($o | getpath($path)) as $v
          | ($path | map(tostring) | join(".")) as $name
          | if ($v | type) != "string" then "\($name) must be a string, not \($v | type)"
            elif ($v | length) < 1 or ($v | length) > $max then "\($name) must have 1 to \($max) characters, not \($v | length)"
            else empty end;
        text(["interface", "displayName"]; 30),
        text(["interface", "shortDescription"]; 30),
        text(["interface", "longDescription"]; 4000),
        text(["interface", "developerName"]; 80),
        text(["interface", "category"]; 4000),
        text(["interface", "logo"]; 1024),
        (("websiteURL", "supportURL", "privacyPolicyURL", "termsOfServiceURL") as $url | text(["interface", $url]; 1024)),
        text(["publication", "release_notes"]; 4000),
        (range($o.review.test_cases.positive | length) as $i
          | ("description", "prompt", "tools_triggered", "expected_behavior") as $field
          | text(["review", "test_cases", "positive", $i, $field]; 4000)),
        (range($o.review.test_cases.negative | length) as $i
          | ("description", "prompt") as $field
          | text(["review", "test_cases", "negative", $i, $field]; 4000)),
        ($o.interface.defaultPrompt | if length > 3 or any(length > 128) then "defaultPrompt takes at most 3 prompts of 128 characters" else empty end),
        ($o.review.commerce | if type == "boolean" then empty else "review.commerce must be true or false" end),
        ($o.interface | to_entries[] | select(.key | test("URL$")) | select(.value | tostring | test("^https://") | not)
         | "\(.key) is not https"),
        (if ($o.review.test_cases.positive | length) == 5 then empty else "the review needs exactly 5 positive cases" end),
        (if ($o.review.test_cases.negative | length) == 3 then empty else "the review needs exactly 3 negative cases" end))
  ' plugin.json
  jq -r 'if (.mcpServers | length) == 1 then empty else "mcp.json must hold exactly one server" end' mcp.json
  jq -r '.mcpServers[].url | select(. != "https://cloud.strongly.ai/mcp") | "\(.) is not the address every client uses (https://cloud.strongly.ai/mcp)"' mcp.json
  jq -r '.mcpServers[] | select(.extensions["com.openai"].auth.resource != .url) | "mcp.json names no auth.resource (the server its sign-in is for): the portal sends none of its own, and the sign-in is refused"' mcp.json
  grep -rnE 'credit-(purchases|settings)|[Aa]uto-refill|[Bb]uy(ing)? (additional )?credits' skills | cut -c1-120 | sed 's/^/tells how credits are bought: /' || true
  grep -nwE 'search_tools|describe_tool|call_read_tool' skills/strongly/SKILL.md plugin.json | cut -c1-120 | sed 's/^/names a tool ChatGPT and Codex are not shown: /' || true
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
