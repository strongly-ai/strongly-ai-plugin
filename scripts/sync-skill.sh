#!/bin/sh
# scripts/sync-skill.sh
#
# Generates plugins/strongly/skills/strongly from the Strongly skill's one
# source, the repository and commit in skill.lock. Never edit the generated
# copy by hand: change the skill repository, then run this.
#
#   scripts/sync-skill.sh            write the copy from the commit in skill.lock
#   scripts/sync-skill.sh --update   move skill.lock to the skill repository's
#                                    default branch, then write the copy
#   scripts/sync-skill.sh --check    change nothing; exit 1 and show the
#                                    difference when the copy is not exactly the
#                                    commit's strongly/ folder (CI runs this)
#
# STRONGLY_SKILL_REPO, when set, is cloned instead of skill.lock's repository
# (a local clone holding a commit that is not pushed yet).

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
lock="$root/skill.lock"
dest="$root/plugins/strongly/skills/strongly"

mode=sync
case "${1:-}" in
  '') ;;
  --check) mode=check ;;
  --update) mode=update ;;
  *)
    echo "usage: scripts/sync-skill.sh [--check | --update]" >&2
    exit 2
    ;;
esac

lock_value() {
  sed -n "s/^$1=//p" "$lock"
}

repository=${STRONGLY_SKILL_REPO:-$(lock_value repository)}
commit=$(lock_value commit)
if [ -z "$repository" ] || [ -z "$commit" ]; then
  echo "skill.lock must set repository= and commit=" >&2
  exit 2
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM

git clone --quiet "$repository" "$work/skill"

if [ "$mode" = update ]; then
  commit=$(git -C "$work/skill" rev-parse origin/HEAD)
  sed "s/^commit=.*/commit=$commit/" "$lock" >"$work/skill.lock"
  cat "$work/skill.lock" >"$lock"
fi

git -C "$work/skill" -c advice.detachedHead=false checkout --quiet "$commit"
src="$work/skill/strongly"
if [ ! -f "$src/SKILL.md" ]; then
  echo "commit $commit of $repository has no strongly/SKILL.md" >&2
  exit 1
fi

if [ "$mode" = check ]; then
  if diff -r -x .DS_Store "$src" "$dest" >"$work/diff" 2>&1; then
    echo "plugins/strongly/skills/strongly is the skill at $commit"
    exit 0
  fi
  cat "$work/diff"
  echo "plugins/strongly/skills/strongly differs from the skill at $commit ($repository)." >&2
  echo "Do not edit the copy: change the skill repository, then run scripts/sync-skill.sh (or --update) and commit." >&2
  exit 1
fi

mkdir -p "$dest"
rsync -a --delete --exclude .DS_Store "$src/" "$dest/"
echo "plugins/strongly/skills/strongly written from the skill at $commit"
