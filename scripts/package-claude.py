#!/usr/bin/env python3
"""scripts/package-claude.py [OUT]

Writes the plugin folder that Claude's directory lists (claude.ai/directory/manage),
from the plugin in plugins/strongly. Default: directory/claude. The stable branch
carries it (.github/workflows/stable-channel.yml); main does not.

Why a folder of its own. The directory takes from an organization that is not
Verified only text and images: no hook, no script, a fixed server address, no
command that installs something or reads a key from the computer, and at most 500 KiB
of text. The plugin in plugins/strongly has a SessionStart hook, a setting for a
company's own Strongly address and every guide of the skill (about 730 KB).

What differs here, and nothing else:
- no hook, evals, example script or files of other assistants;
- the server is Strongly Cloud's, and the texts say so;
- KEEP names the guides that ship; for the others the skill names the Strongly
  server's search_docs tool, which answers from docs.strongly.ai;
- the CLI's install page instead of its install command, YOUR_API_KEY instead of a
  variable that holds a key, and no other name of a key;
- references/agents.md is references/strongly-agents.md: the directory takes no file
  called AGENTS.md, in upper or lower case, because assistants read it by itself.

Every replacement must match, and the result is checked against the directory's
rules: a text that changes in the source fails here (CI runs this), not at the
directory.

    https://claude.com/docs/plugins/pre-submission-checklist
"""
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PLUGIN = ROOT / "plugins/strongly"
CLI_PAGE = "https://docs.strongly.ai/docs/ai-tools/cli"
KEEP = {
    "addons", "agents", "ai-gateway", "apps", "compute", "datasources",
    "marketplace", "operate", "projects", "rest-api", "workflows",
}
RENAMED = {"agents": "strongly-agents"}
JSON_FILES = {".claude-plugin/plugin.json", ".mcp.json"}
MAX_TEXT = 500 * 1024
MAX_FILE = 256 * 1024
KEY_VARIABLE = re.compile(r"\$\{?([A-Z_]*(?:KEY|TOKEN|SECRET|PASSWORD)[A-Z_]*)\}?")
KEY_NAME = re.compile(r"\b(?!YOUR_)[A-Z][A-Z_]*(?:KEY|TOKEN|SECRET|PASSWORD)S?\b")
KEY_READ = re.compile(r"os\.environ\[\"[A-Z_]*(?:KEY|TOKEN|SECRET|PASSWORD)[A-Z_]*\"\]")
OWN_KEY_NAME = "`STRONGLY_API_KEY`"
BREW = r"`brew install strongly-ai/tap/strongly`"
CURL = r"`curl -fsSL https://www\.strongly\.ai/install\.sh \| sh`"


def swap(text: str, old: str, new: str, where: str) -> str:
    if text.count(old) != 1:
        sys.exit(f"{where}: this text is there {text.count(old)} times, not once: {old[:70]!r}")
    return text.replace(old, new)


def adapted(text: str, dropped: list[str]) -> str:
    """What every text of the package gets."""
    text = re.sub(rf"\({BREW}, or\s+{CURL}\)", f"({CLI_PAGE})", text)
    text = re.sub(rf"with\s+{BREW} \(or\s+{CURL}\)", f"as\n  {CLI_PAGE} says,", text)
    text = re.sub(BREW, CLI_PAGE, text)
    text = text.replace("$STRONGLY_API_KEY", "YOUR_API_KEY")
    text = KEY_VARIABLE.sub(r"YOUR_\1", text)
    text = KEY_READ.sub('os.environ["NAME"]', text)
    for guide, name in RENAMED.items():
        text = text.replace(f"references/{guide}.md", f"references/{name}.md")
    text = text.replace(OWN_KEY_NAME, "the platform's own API key name")
    guide = "|".join(map(re.escape, dropped))
    text = re.sub(rf"`?(?:references/)?\b(?:{guide})\.md`?(?:\s+section\s+\d+(?:\.\d+)*)?", "`search_docs`", text)
    return re.sub(r"`search_docs`(?:, `search_docs`)+", "`search_docs`", text)


def skill(text: str) -> str:
    where = "skills/strongly/SKILL.md"
    text = swap(
        text, "the user creates their own API key and sets it as `STRONGLY_API_KEY`: never\n"
        "   mint one,", "the user creates their own API key and puts it where a sample says\n"
        "   YOUR_API_KEY: never mint one,", where)
    text = swap(
        text, "and sets it in\n  `STRONGLY_API_KEY` themselves; you only use the variable.",
        "and puts\n  it in place of YOUR_API_KEY themselves.", where)
    text = swap(text, " (`pip install strongly-ai`)", "", where)
    return swap(
        text, "Read the matching reference before doing detailed work in that area:",
        "Read the matching reference before doing detailed work in that area. Where the\n"
        "table names `search_docs`, ask that tool of the `strongly` server instead of\n"
        "reading a file:", where)


def compute(text: str) -> str:
    where = "references/compute.md"
    text = swap(text, "whichever applies, and set the key once (outside Strongly):",
                "whichever applies (outside Strongly, a key from Settings -> API Keys):", where)
    return swap(text, "export STRONGLY_API_KEY=sk-...        # Settings -> API Keys\n", "", where)


def apps(text: str) -> str:
    return swap(text, "as `HF_TOKEN` and `HUGGING_FACE_HUB_TOKEN`, read at",
                "under the names the Hugging Face libraries read, taken at", "references/apps.md")


def setup(text: str) -> str:
    where = "skills/setup/SKILL.md"
    text = swap(
        text, "The Strongly address the plugin connects to: in Claude Code its **Strongly\n"
        "address** option, `${user_config.server_url}`; in every other assistant\n"
        "https://cloud.strongly.ai, unless `strongly setup <assistant> --server <url>`\n"
        "set the company's own. Call", "The plugin connects to Strongly Cloud, https://cloud.strongly.ai. Call", where)
    text = swap(
        text, "If the user's company runs its own Strongly, first set its\n"
        "  address: in Claude Code the plugin's **Strongly address** in `/config` (or\n"
        "  `claude plugin configure strongly`), then restart; in other assistants\n"
        "  `strongly setup <assistant> --server <url>`.",
        "If the user's company runs its own Strongly, this\n"
        "  plugin does not reach it: `strongly setup claude --server <url>` (the Strongly\n"
        "  CLI) connects Claude Code to it.", where)
    return swap(
        text, "the address does\n  not serve Strongly's MCP server. Signing in again will not help. Report the\n"
        "  address and the error. The next step is to check the address is the one the\n"
        "  user opens Strongly at (Claude Code: the plugin's **Strongly address** in\n"
        "  `/config`, then restart); if it is, that Strongly is older than its MCP\n"
        "  server (an administrator updates it under Platform > Version) or is down.",
        "Strongly\n  Cloud cannot be reached from here. Signing in again will not help. Report the\n"
        "  error. The next step is to open https://cloud.strongly.ai in a browser: when\n"
        "  that fails too, the network or Strongly Cloud is down.", where)


def manifest(source: dict) -> dict:
    fields = ("name", "displayName", "version", "description", "author", "homepage", "repository",
              "license", "keywords", "documentationUrl", "supportUrl", "privacyPolicyUrl", "termsOfServiceUrl")
    out = {field: source[field] for field in fields}
    out["description"] = swap(out["description"], " or your company's own Strongly", "", "description")
    out["icon"] = "./.claude-plugin/icon.png"
    return out


def problems(out: Path) -> list[str]:
    found, total = [], 0
    texts = {}
    for path in sorted(p for p in out.rglob("*") if p.is_file()):
        name = path.relative_to(out).as_posix()
        if path.suffix == ".png":
            continue
        if path.suffix != ".md" and name != "LICENSE" and name not in JSON_FILES:
            found.append(f"{name}: only Markdown, PNG, the license and the two manifests belong here")
        if path.name.lower() in ("agents.md", "claude.md", "claude.local.md", "gemini.md"):
            found.append(f"{name}: assistants read a file of this name by itself; rename it (RENAMED)")
        data = path.read_bytes()
        total += len(data)
        if len(data) > MAX_FILE:
            found.append(f"{name}: {len(data)} bytes, over {MAX_FILE}")
        if data.startswith(b"#!") or b"\0" in data:
            found.append(f"{name}: a script or a binary")
        texts[name] = data.decode("utf-8")
    if total > MAX_TEXT:
        found.append(f"{total} bytes of text, over {MAX_TEXT}: take a guide out of KEEP")
    print(f"{total} of {MAX_TEXT} bytes of text, {len(texts)} files")
    refused = {
        "a variable that holds a key": KEY_VARIABLE, "the name of a key": KEY_NAME, "a key read from the computer": KEY_READ,
        "an install command": re.compile(r"brew install|\| *(?:ba)?sh\b|pip3? install|npx |uvx |--index-url"
                                         r"|npm (?:i|ci|install)\b|xargs curl|git clone"),
        "the plugin's address setting": re.compile(r"user_config|\*\*Strongly\s+address\*\*|claude plugin configure"),
        "an inline shell command": re.compile(r"!`"),
    }
    for name, text in texts.items():
        found += [f"{name}: {what}: {m.group(0)!r}" for what, rule in refused.items() for m in rule.finditer(text)]
        for m in re.finditer(r"references/([a-z-]+)\.md", text):
            if f"skills/strongly/references/{m.group(1)}.md" not in texts:
                found.append(f"{name}: names {m.group(0)}, which is not in the package")
    server = json.loads(texts[".mcp.json"])["mcpServers"]
    if [s["url"] for s in server.values()] != ["https://cloud.strongly.ai/mcp"]:
        found.append(".mcp.json: the one server is Strongly Cloud's")
    return found


def main() -> None:
    out = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else ROOT / "directory/claude"
    if out.exists():
        shutil.rmtree(out)
    source = json.loads((ROOT / "plugin.source.json").read_text(encoding="utf-8"))
    guides = {p.stem for p in (PLUGIN / "skills/strongly/references").glob("*.md")}
    if KEEP - guides:
        sys.exit(f"KEEP names guides the skill does not have: {sorted(KEEP - guides)}")
    dropped = sorted(guides - KEEP)

    def write(name: str, text: str) -> None:
        target = out / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")

    own = {
        "skills/strongly/SKILL.md": skill, "skills/setup/SKILL.md": setup,
        "skills/strongly/references/compute.md": compute, "skills/strongly/references/apps.md": apps,
    }
    names = [p.relative_to(PLUGIN).as_posix() for p in sorted(PLUGIN.glob("skills/*/SKILL.md"))]
    names += [f"skills/strongly/references/{guide}.md" for guide in sorted(KEEP)]
    names += [p.relative_to(PLUGIN).as_posix() for p in sorted(PLUGIN.glob("agents/*.md"))]
    for name in names:
        text = (PLUGIN / name).read_text(encoding="utf-8")
        path = Path(name)
        target = path.with_stem(RENAMED.get(path.stem, path.stem)).as_posix()
        write(target, adapted(own.get(name, str)(text), dropped))
    write("README.md", (ROOT / "scripts/claude-directory/README.md").read_text(encoding="utf-8"))
    write("LICENSE", (ROOT / "LICENSE").read_text(encoding="utf-8"))
    write(".claude-plugin/plugin.json", json.dumps(manifest(source), indent=2, ensure_ascii=False) + "\n")
    server = {source["mcpServer"]["name"]: {
        "type": "http", "url": source["mcpServer"]["address"]["default"] + source["mcpServer"]["path"]}}
    write(".mcp.json", json.dumps({"mcpServers": server}, indent=2) + "\n")
    shutil.copyfile(PLUGIN / source["icon"], out / ".claude-plugin/icon.png")

    found = problems(out)
    if found:
        sys.exit("The package breaks the directory's rules:\n  " + "\n  ".join(found))
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
