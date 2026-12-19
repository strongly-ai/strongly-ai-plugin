#!/bin/sh
# scripts/validate-claude.sh
#
# Validates the Claude marketplace and the plugin with
# `claude plugin validate --strict` (and the plugin directory's checks,
# --profile directory) for one release channel:
#
#   scripts/validate-claude.sh                    the latest channel (main)
#   scripts/validate-claude.sh --channel stable   the stable channel
#
# Every error, every warning and every plugin directory finding fails, with one
# exception on the latest channel: the warning that the Claude plugin.json has
# no version. Latest carries no version on purpose, so that Claude Code computes
# it from the commit and every commit to main reaches latest users
# (scripts/build-manifests.sh, README.md "Channels"). On stable the version is
# set and nothing is excepted.
#
# Needs claude (the version in .claude-code-version) and jq.

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)

usage() {
  echo "usage: scripts/validate-claude.sh [--channel latest|stable]" >&2
  exit 2
}

channel=latest
while [ "$#" -gt 0 ]; do
  case "$1" in
    --channel)
      [ "$#" -ge 2 ] || usage
      channel=$2
      shift
      ;;
    *) usage ;;
  esac
  shift
done
case "$channel" in
  latest) versionless=true ;;
  stable) versionless=false ;;
  *) usage ;;
esac

# Every problem in a `claude plugin validate --json` report, one per line,
# without the versionless warning when $versionless is true.
problems='
def versionless_warning:
  (.path | test("(^|→ )version$")) and (.message | startswith("No version specified"));
[
  (.. | objects | .errors? // empty | arrays | .[]
   | "error: \(.path // ""): \(.message // tojson)"),
  (.. | objects | .warnings? // empty | arrays | .[]
   | select(($versionless and versionless_warning) | not)
   | "warning: \(.path // ""): \(.message // tojson)"),
  ((.directory // {}) | (.findings // [])[] | "plugin directory: \(tojson)"),
  ((.directory // {}) | (.undecided // [])[] | "plugin directory, undecided: \(tojson)"),
  ((.directory // {}) | select(.failure != null) | "plugin directory failure: \(.failure | tojson)"),
  ((.directory // {}) | select(.incomplete == true) | "plugin directory checks are incomplete")
] | .[]
'

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM

failed=0

# validate NAME TARGET [OPTIONS...]
validate() {
  name=$1
  target=$2
  shift 2
  # The exit status is decided below from the report: with --strict, the
  # versionless warning alone exits 1 on latest.
  claude plugin validate --strict --json "$@" "$target" >"$work/report.json" || true
  if ! jq -e 'type == "object" and has("manifest")' "$work/report.json" >/dev/null 2>&1; then
    echo "$name: claude plugin validate did not return a report:" >&2
    cat "$work/report.json" >&2
    failed=1
    return
  fi
  jq -r --argjson versionless "$versionless" "$problems" "$work/report.json" >"$work/problems"
  if [ -s "$work/problems" ]; then
    echo "$name: failed ($channel channel)"
    sed 's/^/  /' "$work/problems"
    failed=1
  else
    echo "$name: passed ($channel channel)"
  fi
}

validate "Claude marketplace" "$root"
validate "Claude plugin" "$root/plugins/strongly" --profile directory

if [ "$failed" -ne 0 ]; then
  echo "Run claude plugin validate --strict on the target for the full report." >&2
  exit 1
fi
