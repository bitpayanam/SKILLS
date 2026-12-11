#!/usr/bin/env python3
"""Generate IDE adapters from every skills/<name>/SKILL.md.

skills/<name>/SKILL.md is the single source of truth (Agent Skills standard).
This script writes, for each skill:
  adapters/cursor/<name>.mdc                      Cursor project rule (.cursor/rules/)
  adapters/windsurf/<name>.md                     Windsurf rule (.windsurf/rules/)
  adapters/copilot-prompts/<name>.prompt.md       VS Code prompt file (.github/prompts/), run as /<name>
Run it after editing a SKILL.md:  python3 scripts/build-adapters.py
"""
import pathlib, re

ROOT = pathlib.Path(__file__).resolve().parent.parent
FM = re.compile(r"^---\n(.*?)\n---\n(.*)$", re.S)

def parse(path):
    m = FM.match(path.read_text(encoding="utf-8"))
    if not m:
        raise SystemExit(f"{path}: missing YAML frontmatter")
    meta = {}
    for line in m.group(1).splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            v = v.strip()
            if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'":
                v = v[1:-1].replace('\\"', '"')
            meta[k.strip()] = v
    name, desc = meta.get("name"), meta.get("description")
    if not name or not desc:
        raise SystemExit(f"{path}: name and description are required")
    if not re.fullmatch(r"[a-z0-9-]{1,64}", name) or name != path.parent.name:
        raise SystemExit(f"{path}: name must be lowercase-hyphenated, <=64 chars, equal to its folder")
    if len(desc) > 1024:
        raise SystemExit(f"{path}: description over 1024 characters")
    return name, desc, m.group(2).lstrip()

def q(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

def main():
    out = ROOT / "adapters"
    for skill in sorted((ROOT / "skills").glob("*/SKILL.md")):
        name, desc, body = parse(skill)
        note = f"<!-- Generated from skills/{name}/SKILL.md by scripts/build-adapters.py. Edit the SKILL.md, not this file. -->\n\n"
        files = {
            out / "cursor" / f"{name}.mdc":
                f"---\ndescription: {q(desc)}\nglobs:\nalwaysApply: false\n---\n{note}{body}",
            out / "windsurf" / f"{name}.md":
                f"---\ntrigger: model_decision\ndescription: {q(desc)}\n---\n{note}{body}",
            out / "copilot-prompts" / f"{name}.prompt.md":
                f"---\ndescription: {q(desc)}\n---\n{note}{body}",
        }
        for p, text in files.items():
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text, encoding="utf-8")
            print("wrote", p.relative_to(ROOT))

if __name__ == "__main__":
    main()
