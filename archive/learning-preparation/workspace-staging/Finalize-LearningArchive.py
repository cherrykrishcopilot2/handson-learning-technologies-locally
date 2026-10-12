"""Finish archive documentation after the additional .staging move."""
from pathlib import Path
import hashlib
import json
import os
import re
import sys

# Use only the explicitly supplied learning repository.
root = Path(chr(92) * 2 + "?" + chr(92) + sys.argv[1]).resolve()
archive = root / "archive/learning-preparation"
staging = archive / "workspace-staging"
manifest_path = archive / "migration-manifest.json"
staging_manifest = json.loads((archive / "workspace-staging-manifest.json").read_text(encoding="utf-8-sig"))

def replace(name, old, new):
    path = root / name
    text = path.read_text(encoding="utf-8-sig")
    if new in text:
        return
    if old not in text:
        raise RuntimeError(f"Expected documentation missing: {name}")
    path.write_text(text.replace(old, new), encoding="utf-8")

# The entire former .staging folder includes both earlier migration helpers.
replace("archive/learning-preparation/README.md", "[archive tools](../tools/)",
        "[archived workspace staging](workspace-staging/)")
replace("tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md",
        "The two consolidation helpers are preserved under archive/tools as historical migration evidence.",
        "The consolidation helpers are preserved under archive/learning-preparation/workspace-staging as historical migration evidence.")
replace("tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md",
        "| task-tracebility-doc-skill.md | docs/skills/task-tracebility-doc-skill.md |",
        "| task-tracebility-doc-skill.md | docs/skills/task-tracebility-doc-skill.md |\n| .staging (subsequent user request) | archive/learning-preparation/workspace-staging |")
replace("tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md",
        "No activation credential, Terraform state, saved plan or provider cache was added to the archive.",
        "No activation credential or provider cache was moved. The later .staging move preserved one generated Terraform state fixture and its readable copies locally; existing ignore rules exclude them from the commit.")
replace("tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md",
        "The five original items have been relocated into the learning repository.",
        "The five original items and the subsequently requested .staging folder have been relocated into the learning repository.")
replace("archive/learning-preparation/README.md",
        "| [Former workspace audit](../workspace-traceability/tasks.md)",
        "| [Earlier workspace staging](workspace-staging/) | Historical goals, lessons, scripts and initial-repository preparation |\n| [Former workspace audit](../workspace-traceability/tasks.md)")

# Preserve the earlier history while making the extra move explicit.
task = root / "tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md"
text = task.read_text(encoding="utf-8")
text = text if "### Scope follow-up: include .staging" in text else text.replace("Next task: Not assigned.",
    f"### Scope follow-up: include .staging, 2026-10-12\n\n"
    f"The user additionally requested moving the entire .staging folder. Native PowerShell moved it after validating absolute boundaries and refusing an existing destination. All {len(staging_manifest)} files in that folder were verified by SHA256.\n"
    "Earlier source copies, project names and task IDs are historical snapshots. The current repository layout and active task index remain authoritative.\n"
    "Generated state, readable generated copies and Python caches remain locally ignored. The source/documentation/helper files are included in the commit.\n\nNext task: Not assigned.")
task.write_text(text, encoding="utf-8")

# Repair links in earlier project snapshots when the canonical current target is identifiable.
canonical = [root / name for name in ["AGENTS.md", "LEARNING_CODE_STANDARD.md", ".gitignore"]]
for directory in ["Goal", "labs", "apps", "tracebility-doc", "docs", "Knowledge_base"]:
    canonical.extend(item for item in (root / directory).rglob("*") if item.is_file() and "__pycache__" not in item.parts)
pattern = re.compile(r"\[([^\]]*)\]\((?:<([^>]+)>|([^\s)]+))\)")
prior_review = archive / "workspace-staging-link-review.json"
repairs = json.loads(prior_review.read_text(encoding="utf-8")).get("repairs", []) if prior_review.exists() else []
unresolved = []
aliases = {"FUSIONLAB-APPLICATION-LEARNING-PROPOSAL.md": "ORDER-PROCESSING-APPLICATION-LEARNING-PROPOSAL.md", "fusionlab-local-platform.zip": "order-processing-local-platform.zip"}
for path in staging.rglob("*.md"):
    # Generated local inspection output is excluded from the versioned document review.
    if "Readable State Files" in path.parts or "Readable Files" in path.parts:
        continue
    original = path.read_text(encoding="utf-8-sig")
    def repair(match):
        target = match.group(2) or match.group(3)
        if "://" in target or target.startswith("#"):
            return match.group(0)
        filename, separator, fragment = target.partition("#")
        if (path.parent / filename).resolve().exists():
            return match.group(0)
        chosen = None
        segments = filename.replace("\\", "/").split("/")
        for marker in ["Goal", "labs", "apps", "tracebility-doc", "docs", "Knowledge_base"]:
            if marker in segments:
                candidate = root.joinpath(*segments[segments.index(marker):])
                if candidate.exists():
                    chosen = candidate
                    break
        if chosen is None:
            basename = aliases.get(Path(filename).name, Path(filename).name)
            candidates = [item for item in canonical if item.name == basename]
            if len(candidates) == 1:
                chosen = candidates[0]
        if chosen is None:
            unresolved.append({"file": path.relative_to(root).as_posix(), "target": target})
            return match.group(0)
        relative = os.path.relpath(chosen, path.parent).replace("\\", "/")
        if separator:
            relative += "#" + fragment
        repairs.append({"file": path.relative_to(root).as_posix(), "old": target, "new": relative})
        return f"[{match.group(1)}](<{relative}>)"
    updated = pattern.sub(repair, original)
    if updated != original:
        path.write_text(updated, encoding="utf-8")

# Keep a precise list of unresolved historical references rather than claim they all work.
(archive / "workspace-staging-link-review.json").write_text(
    json.dumps({"repairs": repairs, "unresolvedHistoricalReferences": unresolved}, indent=2) + "\n", encoding="utf-8")
readme = archive / "README.md"
text = readme.read_text(encoding="utf-8")
marker = "\nEarlier project names, task IDs and directory layouts in workspace-staging are historical evidence.\n"
text = text.split(marker)[0].rstrip() + marker
text += "Use the maintained current guides; do not run archived delivery scripts.\n"
text += f"The [historical link review](workspace-staging-link-review.json) records {len(repairs)} repairs and {len(unresolved)} unresolved snapshot references.\n"
readme.write_text(text, encoding="utf-8")
for manifest_file in [manifest_path, archive / "workspace-staging-manifest.json"]:
    entries = json.loads(manifest_file.read_text(encoding="utf-8-sig"))
    for entry in entries:
        entry["ArchivedSha256"] = hashlib.sha256((root / entry["DestinationRelative"]).read_bytes()).hexdigest()
    manifest_file.write_text(json.dumps(entries, indent=2) + "\n", encoding="utf-8")
print(f"Documented .staging consolidation; repaired {len(repairs)} links; {len(unresolved)} historical references recorded for review.")
for item in unresolved:
    print(f"Historical reference: {item['file']} -> {item['target']}")
