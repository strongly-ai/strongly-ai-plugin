#!/bin/sh
# scripts/build-manifests.sh
#
# Writes every agent's plugin manifests from their one source,
# plugin.source.json. The files below are generated: never edit them by hand;
# change plugin.source.json, then run this.
#
#   scripts/build-manifests.sh           write every generated file
#   scripts/build-manifests.sh --check   change nothing; exit 1 and show the
#                                        difference when a generated file is not
#                                        exactly what the source gives (CI runs
#                                        this)
#   --channel latest|stable              the release channel to write or check
#                                        (default latest)
#
# Release channels (README.md, "Channels"). Each channel is a branch with its
# own marketplace name (marketplace.channels in the source); Claude Code tells
# marketplaces apart by name, so a user can add both.
#   latest  main. The Claude plugin.json carries no version, so Claude Code
#           computes the version from the commit and every commit to main
#           reaches latest users.
#   stable  the stable branch: the newest release tag plus its manifests, which
#           .github/workflows/stable-channel.yml writes with --channel stable.
#           The Claude plugin.json carries the release version, so stable users
#           update only when a release moves it.
# The version is set in the plugin manifest only, never in a marketplace entry
# (https://code.claude.com/docs/en/plugins/loading.md). The other agents'
# manifests carry the version on both channels: the Agent Plugins and
# Antigravity schemas and the Cursor reference define it as the plugin's
# version, and their marketplaces have no commit-based versions.
#
# Targets, and the documentation each one follows (only fields these documents
# define are written):
#
# Claude Code - plugin, MCP servers, marketplace:
#   plugins/strongly/.claude-plugin/plugin.json
#   plugins/strongly/.mcp.json
#   .claude-plugin/marketplace.json
#   https://code.claude.com/docs/en/plugins-reference
#   https://code.claude.com/docs/en/plugin-marketplaces
#
# Agent Plugins 1.0 (GitHub Copilot / VS Code, OpenAI Codex), with the OpenAI
# listing, review and sign-in under extensions."com.openai":
#   plugins/strongly/plugin.json
#   plugins/strongly/mcp.json
#   .agents/plugins/marketplace.json (Codex marketplace)
#   https://agent-plugins.org/specification
#   https://agent-plugins.org/schemas/1.0.0/plugin.schema.json
#   https://agent-plugins.org/schemas/1.0.0/mcp.schema.json
#   https://code.visualstudio.com/docs/agents/reference/agent-plugin-reference
#   https://developers.openai.com/codex/plugins/build
#   https://developers.openai.com/plugins/deploy/submission
#
# Cursor (its docs now live at docs.grok.com; cursor.com/docs redirects there):
#   plugins/strongly/.cursor-plugin/plugin.json
#   .cursor-plugin/marketplace.json
#   https://cursor.com/docs/reference/plugins
#   (MCP servers: Cursor discovers the plugin's mcp.json, the Agent Plugins
#   file above, which the same page documents as a format it loads.)
#
# Google Antigravity:
#   plugins/strongly/.antigravity-plugin/plugin.json
#   plugins/strongly/mcp_config.json
#   https://antigravity.google/docs/build-plugins
#   https://antigravity.google/schemas/v1/plugin.json
#
# Needs jq.

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
source_file="$root/plugin.source.json"

usage() {
  echo "usage: scripts/build-manifests.sh [--check] [--channel latest|stable]" >&2
  exit 2
}

mode=write
channel=latest
while [ "$#" -gt 0 ]; do
  case "$1" in
    --check) mode=check ;;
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
  latest|stable) ;;
  *) usage ;;
esac

files='plugins/strongly/.claude-plugin/plugin.json
plugins/strongly/.mcp.json
.claude-plugin/marketplace.json
plugins/strongly/plugin.json
plugins/strongly/mcp.json
.agents/plugins/marketplace.json
plugins/strongly/.cursor-plugin/plugin.json
.cursor-plugin/marketplace.json
plugins/strongly/.antigravity-plugin/plugin.json
plugins/strongly/mcp_config.json'

# Facts every target derives from the source, as jq functions.
defs='
def address: .mcpServer.address.default;
def mcp_url: address + .mcpServer.path;
def host: address | sub("^https://"; "") | sub("[:/].*$"; "");
def relative: "./" + .;
def channel: .marketplace.channels[$channel];
'

# The limits the formats' documentation sets on source values.
limits='
[
  (if (.version | test("^(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)\\.(0|[1-9][0-9]*)$")) then empty
   else "version must be semver MAJOR.MINOR.PATCH, such as 1.2.0 (release tags are plugin-vMAJOR.MINOR.PATCH)" end),
  (if (.marketplace.channels | keys) == ["latest", "stable"] then empty
   else "marketplace.channels holds exactly latest and stable" end),
  (if (.marketplace.channels.latest.name) != (.marketplace.channels.stable.name) then empty
   else "each channel needs its own marketplace name (Claude Code tells marketplaces apart by name)" end),
  (.marketplace.channels[] | select((.name | test("^[a-z0-9]+(-[a-z0-9]+)*$")) | not)
   | "marketplace name \"\(.name)\" must be lowercase kebab-case"),
  (if (.name | test("^[a-z0-9]+(-[a-z0-9]+)*$")) then empty
   else "name must be lowercase kebab-case (Agent Plugins, Cursor, Antigravity)" end),
  (if (.displayName | length) <= 30 then empty
   else "displayName is at most 30 characters (OpenAI listing)" end),
  (if (.shortDescription | length) <= 30 then empty
   else "shortDescription is at most 30 characters (OpenAI listing)" end),
  (if (.longDescription | length) <= 4000 then empty
   else "longDescription is at most 4000 characters (OpenAI listing)" end),
  (if (.starterPrompts | length) <= 3 then empty
   else "starterPrompts holds at most 3 prompts (OpenAI defaultPrompt, Antigravity suggestedPrompts)" end),
  (.starterPrompts[] | select(length > 128) | "starter prompt \"\(.)\" is over 128 characters (OpenAI defaultPrompt)"),
  (if (address | test("^https://[^/]+$")) then empty
   else "mcpServer.address.default must be https://host, with no path and no trailing slash" end),
  (.icon, .iconPadded | if test("^[^/.][^ ]*\\.(png|svg|jpg|jpeg|webp)$") then empty
   else "icon and iconPadded must be paths inside the plugin to a png, svg, jpg, jpeg or webp file (Antigravity, Cursor)" end)
] | .[]
'

# filter_for PATH: the jq program that writes PATH.
filter_for() {
  case "$1" in
    plugins/strongly/.claude-plugin/plugin.json) printf '%s' '
{
  name,
  displayName,
  version,
  description,
  author,
  homepage,
  repository,
  license,
  keywords,
  icon: (.icon | relative),
  documentationUrl,
  supportUrl,
  privacyPolicyUrl,
  termsOfServiceUrl,
  engines: .claude.engines,
  network: { hosts: [host] },
  userConfig: {
    (.mcpServer.address.option): {
      type: "string",
      title: .mcpServer.address.title,
      description: .mcpServer.address.description,
      default: address,
      required: true
    }
  }
} | if $channel == "latest" then del(.version) else . end' ;;
    plugins/strongly/.mcp.json) printf '%s' '
{
  mcpServers: {
    (.mcpServer.name): {
      type: "http",
      url: ("${user_config." + .mcpServer.address.option + "}" + .mcpServer.path)
    }
  }
}' ;;
    .claude-plugin/marketplace.json) printf '%s' '
{
  name: channel.name,
  owner: .marketplace.owner,
  metadata: { description: channel.description },
  plugins: [
    {
      name,
      source: (.marketplace.pluginPath | relative),
      description,
      category: .claude.category,
      relevance: {
        topic: .claude.relevance.topic,
        signals: {
          cwd: .claude.relevance.signals.cwd,
          cli: .claude.relevance.signals.cli,
          hosts: [host],
          filesRead: .claude.relevance.signals.filesRead,
          manifestDeps: .claude.relevance.signals.manifestDeps
        }
      }
    }
  ]
}' ;;
    plugins/strongly/plugin.json) printf '%s' '
{
  "$schema": "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
  name,
  version,
  description,
  author,
  homepage,
  repository,
  license,
  keywords,
  extensions: {
    "com.openai": {
      interface: {
        displayName,
        shortDescription,
        longDescription,
        developerName,
        category: .openai.category,
        capabilities: .openai.capabilities,
        websiteURL: .homepage,
        supportURL: .supportUrl,
        privacyPolicyURL: .privacyPolicyUrl,
        termsOfServiceURL: .termsOfServiceUrl,
        defaultPrompt: .starterPrompts,
        brandColor,
        composerIcon: (.icon | relative),
        logo: (.icon | relative)
      },
      review: .openai.review,
      publication: .openai.publication
    }
  }
}' ;;
    plugins/strongly/mcp.json) printf '%s' '
{
  "$schema": "https://agent-plugins.org/schemas/1.0.0/mcp.schema.json",
  mcpServers: {
    (.mcpServer.name): {
      type: "streamable-http",
      url: mcp_url,
      extensions: {
        "com.openai": {
          auth: {
            type: "oauth",
            authorizationUrl: (address + .mcpServer.oauth.authorizationPath),
            tokenUrl: (address + .mcpServer.oauth.tokenPath),
            resource: mcp_url,
            client: { mode: .mcpServer.oauth.clientMode }
          }
        }
      }
    }
  }
}' ;;
    .agents/plugins/marketplace.json) printf '%s' '
{
  name: channel.name,
  interface: { displayName: channel.displayName },
  plugins: [
    {
      name,
      source: { source: "local", path: (.marketplace.pluginPath | relative) },
      policy: .openai.policy,
      category: .openai.category
    }
  ]
}' ;;
    plugins/strongly/.cursor-plugin/plugin.json) printf '%s' '
{
  name,
  description,
  version,
  author: { name: .author.name },
  homepage,
  repository,
  license,
  keywords,
  logo: .icon
}' ;;
    .cursor-plugin/marketplace.json) printf '%s' '
{
  name: channel.name,
  owner: { name: .marketplace.owner.name },
  metadata: { description: channel.description },
  plugins: [
    {
      name,
      source: .marketplace.pluginPath,
      description
    }
  ]
}' ;;
    plugins/strongly/.antigravity-plugin/plugin.json) printf '%s' '
{
  "$schema": "https://antigravity.google/schemas/v1/plugin.json",
  name,
  displayName,
  description,
  version,
  logo: .iconPadded,
  suggestedPrompts: .starterPrompts,
  author,
  homepage,
  repository,
  license,
  keywords
}' ;;
    plugins/strongly/mcp_config.json) printf '%s' '
{
  mcpServers: {
    (.mcpServer.name): { url: mcp_url }
  }
}' ;;
    *)
      echo "no filter for $1" >&2
      exit 2
      ;;
  esac
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT INT TERM

jq -r --arg channel "$channel" "$defs $limits" "$source_file" >"$work/problems"
if [ -s "$work/problems" ]; then
  echo "plugin.source.json breaks a limit the formats set:" >&2
  sed 's/^/  /' "$work/problems" >&2
  exit 1
fi

echo "$files" | while IFS= read -r path; do
  mkdir -p "$work/out/$(dirname "$path")"
  jq --indent 2 --arg channel "$channel" "$defs $(filter_for "$path")" "$source_file" >"$work/out/$path"
done

if [ "$mode" = check ]; then
  drift=0
  for path in $files; do
    if [ ! -f "$root/$path" ]; then
      echo "missing: $path"
      drift=1
    elif ! diff -u "$root/$path" "$work/out/$path" >"$work/diff"; then
      cat "$work/diff"
      drift=1
    fi
  done
  if [ "$drift" -ne 0 ]; then
    echo "The manifests differ from what plugin.source.json gives for the $channel channel." >&2
    echo "Do not edit generated manifests: change plugin.source.json, then run scripts/build-manifests.sh and commit." >&2
    exit 1
  fi
  echo "Every manifest is what plugin.source.json gives for the $channel channel."
  exit 0
fi

for path in $files; do
  mkdir -p "$root/$(dirname "$path")"
  cat "$work/out/$path" >"$root/$path"
  echo "wrote $path"
done
