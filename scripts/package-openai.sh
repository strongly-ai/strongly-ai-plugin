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
# Claude agent and the evals. Two of its rules change what is copied:
#   - each operation is a tool of its own, none finds or runs another (6.2(b)):
#     mcp.json names /mcp/direct, the server that lists every tool it has, and
#     the listing does not offer STAN, which that server has not;
#   - a plugin sells no credits (5.1): the skill's reference leaves out how
#     credits are bought.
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

jq '.mcpServers[].url |= sub("/mcp$"; "/mcp/direct")' "$work/mcp.json" >"$work/mcp.json.new"
mv "$work/mcp.json.new" "$work/mcp.json"

jq '.extensions["com.openai"].interface.longDescription |= sub(" Your assistant does the work; STAN[^.]*\\."; "")' \
  "$work/plugin.json" >"$work/plugin.json.new"
mv "$work/plugin.json.new" "$work/plugin.json"

account="$work/skills/strongly/references/account.md"
awk '
  /^\| [A-Z]+ \| `\/organizations\/:id\/credit-(purchases|settings)`/ { next }
  /^On Strongly Cloud \(the credit-settings/ { buying = 1 }
  /^---$/ { buying = 0 }
  !buying
' "$account" >"$account.new"
mv "$account.new" "$account"

problems=$(
  cd "$work"
  [ ! -e hooks ] || echo "hooks/ is in the package"
  ! grep -q STAN plugin.json || echo "plugin.json names STAN, which /mcp/direct has not"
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
  jq -r '.mcpServers[].url | select(test("^https://[^/]+/mcp/direct$") | not) | "\(.) is not the server that lists every tool by name"' mcp.json
  grep -rnE 'credit-(purchases|settings)|[Aa]uto-refill|[Bb]uy(ing)? (additional )?credits' skills | cut -c1-120 | sed 's/^/tells how credits are bought: /' || true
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
