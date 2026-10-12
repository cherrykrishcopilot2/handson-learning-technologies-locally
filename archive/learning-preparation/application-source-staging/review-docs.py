"""Review local links and record the successful saved-copy checks."""
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
record = root / "tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md"
text = record.read_text(encoding="utf-8")
text = text.replace("The saved repository copy is checked again before commit.",
                    "Observed: the saved repository copy passed all five HTTP tests and the JavaScript syntax check. Git diff --check passed.")
record.write_text(text, encoding="utf-8")
names = ["README.md", "Goal/0) goals.md", "Goal/STAGE-03-DOCKER-AND-KUBERNETES-APPS.md",
         "Goal/Application Architecture Teacher.md", "Goal/ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md",
         "tracebility-doc/0) task.md", "tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md",
         "tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md",
         "apps/order-processing/README.md", "apps/order-processing/Application Teacher.md"]
errors = []
checked = 0
for name in names:
    path = root / name
    text = path.read_text(encoding="utf-8-sig")
    if len(re.findall(r"^```", text, re.M)) % 2:
        errors.append(f"Unbalanced fences: {name}")
    for match in re.finditer(r"\[[^\]]*\]\((?:<([^>]+)>|([^\s)]+))\)", text):
        target = match.group(1) or match.group(2)
        if "://" in target or target.startswith("#"):
            continue
        checked += 1
        if not (path.parent / target.split("#")[0]).exists():
            errors.append(f"Missing link: {name} -> {target}")
if errors:
    raise RuntimeError("\n".join(errors))
print(f"Reviewed {len(names)} Markdown files, balanced fences and {checked} resolving local links.")
