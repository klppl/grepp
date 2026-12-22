#!/usr/bin/env python3
"""Build skillshare-hub.json, the index Skillshare searches and installs from.

  scripts/hub.py          write the index from each skill's frontmatter
  scripts/hub.py --check  exit 1 when the index is out of date (validate.sh runs this)

Tags are the only thing edited by hand, in TAGS below. Standard library only.
"""
import json
import re
import sys
from pathlib import Path

REPO = "klppl/grepp"
ROOT = Path(__file__).resolve().parent.parent
INDEX = ROOT / "skillshare-hub.json"
TAGS = {
    "bevis": ["workflow", "verification"],
    "felsok": ["debugging"],
    "lansera": ["apple", "release"],
    "rensa": ["cleanup", "review"],
    "ship-it": ["git", "workflow"],
    "smak": ["design", "ui"],
    "snickra": ["go", "swift"],
    "synas": ["seo", "web"],
    "titta": ["browser", "testing"],
}


def field(frontmatter, key):
    match = re.search(rf"^{key}:[ \t]*(.+)$", frontmatter, re.M)
    if not match:
        sys.exit(f"hub: no {key} in frontmatter")
    value = match.group(1).strip()
    return json.loads(value) if value.startswith('"') else value.strip("'")


def build():
    skills = []
    for path in sorted((ROOT / "skills").glob("*/SKILL.md")):
        frontmatter = path.read_text(encoding="utf-8").split("\n---\n", 1)[0]
        name = field(frontmatter, "name")
        if name not in TAGS:
            sys.exit(f"hub: add tags for {name} to TAGS in scripts/hub.py")
        skills.append({
            "name": name,
            "description": field(frontmatter, "description"),
            "source": f"{REPO}/skills/{path.parent.name}",
            "tags": TAGS[name],
        })
    return json.dumps({"schemaVersion": 1, "skills": skills}, indent=2, ensure_ascii=False) + "\n"


if __name__ == "__main__":
    text = build()
    if "--check" in sys.argv[1:]:
        if not INDEX.is_file() or INDEX.read_text(encoding="utf-8") != text:
            sys.exit("hub: skillshare-hub.json is out of date, run scripts/hub.py")
    else:
        INDEX.write_text(text, encoding="utf-8")
