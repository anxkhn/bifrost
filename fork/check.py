"""Finds paid pages and sales text in the dashboard, and workflows that came from Bifrost. Bifrost adds new ones from time to time."""
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
ui = root / "ui"
found = [f"{line} is back" for line in (root / "fork/removed.txt").read_text().split() if (root / line).exists()]
for folder in ("app", "components"):
    for path in (ui / folder).rglob("*.tsx"):
        if re.search(r"[cC]ontactUsView|calendly\.com", path.read_text()):
            found.append(f"{path.relative_to(root)} shows an advert")
if "!item.enterpriseOnly" not in (ui / "components/navigation/navItems.tsx").read_text():
    found.append("navItems.tsx no longer hides the paid menu items")

for path in (root / ".github/workflows").glob("*.y*ml"):
    if path.name != "fork-release.yml":
        found.append(f"{path.relative_to(root)} is a workflow of Bifrost")

if found:
    print("\n".join(found))
    print("Remove these, and add deleted files to fork/removed.txt.")
    sys.exit(1)
print("No paid pages, and no workflows of Bifrost.")
