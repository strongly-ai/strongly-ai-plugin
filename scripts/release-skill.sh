#!/bin/sh
# scripts/release-skill.sh
#
# Prepares the plugin release that ships the skill repository's newest skill:
# moves skill.lock to it, raises the patch version, writes every manifest, runs
# the checks of ci.yml, then commits and tags. It pushes nothing.
#
# The skill repository's workflow plugin.yml runs this on every push to its main
# and pushes the commit and the tag; the tag starts stable-channel.yml, which
# publishes. A skill text that breaks a rule (scripts/package-claude.py holds the
# ones of Claude's directory) fails here, on the push that wrote it.
#
# When the bundled skill is already the newest, it changes nothing and says so.

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

sh scripts/sync-skill.sh --update
if git diff --quiet -- skill.lock plugins/strongly/skills/strongly; then
  echo "The plugin already carries the newest skill; nothing to release."
  exit 0
fi
# A push that changes only files outside strongly/ moves the commit in skill.lock
# and nothing a user gets.
if git diff --quiet -- plugins/strongly/skills/strongly; then
  git checkout --quiet -- skill.lock
  echo "The skill itself did not change; nothing to release."
  exit 0
fi

# The next version nobody released: the source's own when it has no tag yet.
version=$(jq -r .version plugin.source.json)
while git rev-parse --quiet --verify "refs/tags/plugin-v$version" >/dev/null; do
  version="${version%.*}.$((${version##*.} + 1))"
done
source_file=$(mktemp)
sed "s/^  \"version\": \"[^\"]*\"/  \"version\": \"$version\"/" plugin.source.json >"$source_file"
cat "$source_file" >plugin.source.json
test "$(jq -r .version plugin.source.json)" = "$version"

sh scripts/build-manifests.sh
sh scripts/build-manifests.sh --check
sh scripts/validate-claude.sh --channel latest
sh scripts/sync-skill.sh --check
package="$(mktemp -d)/claude"
python3 scripts/package-claude.py "$package"
claude plugin validate --strict --profile directory "$package"

commit=$(sed -n 's/^commit=//p' skill.lock)
git add -u
git add plugins/strongly/skills/strongly
git commit --quiet -m "chore(skill): $version ships the skill at $(printf %.7s "$commit")"
git tag -a "plugin-v$version" -m "Strongly plugin $version"
echo "Prepared plugin-v$version with the skill at $commit."
