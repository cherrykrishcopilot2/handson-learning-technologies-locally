"""Document the completed file move and repair portable archive links."""
from pathlib import Path
import hashlib
import json
import os
import re
import sys

# The first argument is the existing repository. Never discover or choose another checkout.
root = Path(sys.argv[1]).resolve()
archive = root / "archive"
task = root / "tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md"
if task.exists():
    raise RuntimeError("Task 016 already exists")

def append(name, addition):
    """Preserve existing text and append a dated follow-up."""
    path = root / name
    path.write_text(path.read_text(encoding="utf-8-sig").rstrip() + "\n\n" + addition.strip() + "\n", encoding="utf-8")

# Current project files provide fallback targets for links authored before the archive move.
canonical = []
for directory in ["Goal", "labs", "apps", "tracebility-doc", "docs"]:
    canonical.extend(path for path in (root / directory).rglob("*") if path.is_file() and "__pycache__" not in path.parts)
link_pattern = re.compile(r"\[([^\]]*)\]\((?:<([^>]+)>|([^\s)]+))\)")
repairs = []
missing = []
for path in archive.rglob("*.md"):
    text = path.read_text(encoding="utf-8-sig")
    def repair(match):
        target = match.group(2) or match.group(3)
        if "://" in target or target.startswith("#"):
            return match.group(0)
        filename, separator, fragment = target.partition("#")
        if (path.parent / filename).exists():
            return match.group(0)
        chosen = None
        # Preserve an explicit canonical subdirectory when the link contains one.
        segments = filename.replace("\\", "/").split("/")
        for marker in ["Goal", "labs", "apps", "tracebility-doc", "docs"]:
            if marker in segments:
                candidate = root.joinpath(*segments[segments.index(marker):])
                if candidate.exists():
                    chosen = candidate
                    break
        if chosen is None:
            candidates = [item for item in canonical if item.name == Path(filename).name]
            if len(candidates) == 1:
                chosen = candidates[0]
        if chosen is None:
            missing.append(f"{path.relative_to(root)} -> {target}")
            return match.group(0)
        relative = os.path.relpath(chosen, path.parent).replace("\\", "/")
        if separator:
            relative += "#" + fragment
        repairs.append({"file": path.relative_to(root).as_posix(), "old": target, "new": relative})
        return f"[{match.group(1)}](<{relative}>)"
    updated = link_pattern.sub(repair, text)
    if updated != text:
        path.write_text(updated, encoding="utf-8")
if missing:
    raise RuntimeError("Unresolved archived links:\n" + "\n".join(missing))

# Use a visible archive directory. Git normally ignores generated caches within it.
(archive / "learning-preparation/README.md").write_text("""# Learning preparation archive

Moved into this repository on 2026-10-12 at the user's request.
These are historical preparation copies, helper scripts and evidence. They are not the normal lab entry points.

| Archive | Current learning files |
| --- | --- |
| [LocalStack preparation](localstack-doc-staging/) | [LocalStack lab](../../labs/localstack/README.md) |
| [Architecture preparation](architecture-doc-staging/) | [Architecture Teacher](<../../Goal/Application Architecture Teacher.md>) |
| [Application preparation](application-source-staging/) | [Application source](../../apps/order-processing/README.md) |
| [Former workspace audit](../workspace-traceability/tasks.md) | [Current task index](<../../tracebility-doc/0) task.md>) |
| [Skill source](../../docs/skills/task-tracebility-doc-skill.md) | Installed separately in the local Codex skills directory |

The archive retains the [verified application screenshot](application-source-staging/order-preview.jpg).
The [migration manifest](migration-manifest.json) records the original locations and hashes.
OriginalSha256 identifies each file before moving. ArchivedSha256 identifies its bytes after document-link repairs.
The manifest also identifies the generated Python cache, which remains local and ignored by Git.

Do not run save-source.py or review-docs.py as lab commands.
They are one-time historical delivery helpers and can edit repository documents.
The PowerShell migration helper in [archive tools](../tools/) is also historical; its original source paths no longer exist.
Use the current guides in labs, apps and Goal when resuming learning.
Keep future learning source and audit records in this repository.

These moves do not start containers, create manifests or change cluster resources.
See [Task 016](../../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) for execution and handover.
""", encoding="utf-8")
(root / "docs/skills/README.md").write_text("""# Documentation skill source

[task-tracebility-doc-skill.md](task-tracebility-doc-skill.md) is the versioned source copy of the personal documentation skill.
The local installed entry point remains C:/Users/CharanSaiM/.codex/skills/task-tracebility-doc/SKILL.md.
Moving the source into this repository does not install or activate it on another laptop.
The source and installed copy matched when checked during this migration.

Keep learning task records in [the repository task index](<../../tracebility-doc/0) task.md>).
The previous workspace audit is preserved under [archive/workspace-traceability](../../archive/workspace-traceability/tasks.md).
""", encoding="utf-8")
append("archive/workspace-traceability/TASK-002-EXPLAIN-STAGING-FOLDERS.md", """### Follow-up: consolidation performed, 2026-10-12

The user subsequently requested moving all learning-related artifacts into the private learning repository.
The three preparation folders, this workspace audit and the skill source were moved and verified.
Historical IDs 001 and 002 here remain unchanged. They are not the learning repository's main task IDs.
Read [Task 016](../../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) and [archive guide](../learning-preparation/README.md) for current locations.
""")
append("tracebility-doc/TASK-015-EXPLAIN-CROSS-PROJECT-WORKING-FILES.md", """### Follow-up: user-authorized consolidation, 2026-10-12

The user later requested moving the artifacts into this repository and tracking them in the private GitHub remote.
[Task 016](TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) records the move and preservation of the old workspace audit.
The earlier rejected staging attempt remains historical evidence; the subsequent request authorizes this consolidation and publication.
The source items no longer remain in the sibling workspace. Their archive paths are documented in Task 016.
The earlier local Task 015, index and goal edits are reviewed alongside this consolidation.
""")
append("README.md", """## Preparation archive and skill source

[Learning preparation archive](archive/learning-preparation/README.md) preserves earlier drafts, delivery helpers and the verified application screenshot.
Use labs, apps and Goal for current learning work. Archive scripts are historical records, not the next lesson's commands.
[Documentation skill source](docs/skills/README.md) and the imported workspace audit are versioned here.
[Task 016](tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) records the consolidation.
""")
append("AGENTS.md", """## Learning repository location

Keep all learning source, teacher documents, preparation evidence and task records in this repository.
If a chat starts from another project directory, select this repository before creating learning artifacts.
Use tracebility-doc/0) task.md as the active learning task index.
Use archive/learning-preparation for historical preparation copies. Do not create new learning staging folders in sibling projects.
Preserve generated cache and credential exclusions. The local installed Codex skill remains outside the repository.
""")
append("Goal/0) goals.md", """Repository organization follow-up, 2026-10-12: [Task 016](../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) consolidates the former cross-project working files.
Preparation evidence is now inside this repository's archive; current lab entry points and learner checkpoints are unchanged.
""")
append("Goal/STAGE-10-OPTIONAL-EXTENSIONS.md", """Consolidation follow-up, 2026-10-12: the preparation copies mentioned above were moved into [the repository archive](../archive/learning-preparation/README.md).
[Task 016](../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) records verification. The current LocalStack lab remains under labs/localstack.
""")
index = root / "tracebility-doc/0) task.md"
text = index.read_text(encoding="utf-8-sig").replace("Origin and purpose explained; original items unchanged", "Explanation complete; consolidation recorded in Task 016")
text = text.rstrip() + "\n| 016 | Consolidate learning preparation files | Files moved and verified; publication pending | 2026-10-12 | [Task 016](TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) |\n"
index.write_text(text, encoding="utf-8")
task.write_text("""# TASK: 016 - Consolidate learning preparation files

## Understanding

Date/timezone: 2026-10-12, Asia/Calcutta.
Previous learning record: [Task 015](TASK-015-EXPLAIN-CROSS-PROJECT-WORKING-FILES.md).
The user requested moving the discussed artifacts into the learning repository and tracking them in the private GitHub repository.
This supersedes the earlier recommendation to retain the audit and skill source in the sibling workspace.
Application Docker and Kubernetes implementation remains deferred.

## Implementation

Repository: cherrykrishcopilot2/handson-learning-technologies-locally. Branch: main.
Verified base: ef7f0c91999bffe23e3e6e7377a148372b65c697.
The repository already contained uncommitted Task 015, index and related goal edits from an earlier explanation. Those edits were inspected and preserved.
GitHub repository visibility was verified as private before the move.

| Former item in the sibling workspace | Repository destination |
| --- | --- |
| localstack-doc-staging | archive/learning-preparation/localstack-doc-staging |
| architecture-doc-staging | archive/learning-preparation/architecture-doc-staging |
| application-source-staging | archive/learning-preparation/application-source-staging |
| tracebility-doc | archive/workspace-traceability |
| task-tracebility-doc-skill.md | docs/skills/task-tracebility-doc-skill.md |

The imported workspace audit keeps its original IDs. The active learning index remains [0) task.md](<0) task.md>).
Current labs, Goal and apps files are preserved. Archived drafts are clearly identified in [the archive guide](../archive/learning-preparation/README.md).
The installed local Codex skill is preserved outside Git; its versioned source is now under docs/skills.
AGENTS.md records using this repository for future learning artifacts even when the chat starts in another directory.
The two consolidation helpers are preserved under archive/tools as historical migration evidence.

## Execution

Observed: inspected all five named items and confirmed destination repository identity, branch, existing changes and private visibility.
Inspected credential-handling configuration and scanned candidate text for recognizable credential patterns without printing matching values. No matches were found in that focused scan; it is not a comprehensive secret detector.
The PowerShell migration validated absolute source and destination boundaries, refused overwrites and used native Move-Item.
All 26 moved files matched their original SHA256 values immediately after relocation.
Historical Markdown links were repaired to resolve within the repository. The manifest stores original hashes and final archived hashes.
The generated Python bytecode cache was moved locally but remains excluded by existing Git ignore rules.
No activation credential, Terraform state, saved plan or provider cache was added to the archive.
No app server, Docker build, Kubernetes deployment or LocalStack runtime operation was performed.
Final path, local-link, Git diff and tracked-file checks are performed before publication.

## Results

Status: filesystem consolidation complete; publication pending.
The five original items have been relocated into the learning repository. The archive preserves preparation evidence while current guides remain the normal entry points.

### Handover

- Starting point: [archive guide](../archive/learning-preparation/README.md), [skill source guide](../docs/skills/README.md), and the active task index.
- Remaining work: commit and push the reviewed consolidation; verify the remote revision. Learning checkpoints and deployment remain pending.
- Acceptance: source items absent from the sibling workspace, all intended source/documentation/evidence files tracked, hashes verified, document links valid, and origin/main matches the delivered commit.
- Authorization/dependencies: the user explicitly requested moving and pushing these artifacts. Standing learning-repository commit/push permission also applies. Filesystem sandbox approval is required for this repository's path.

Next task: Not assigned.
""", encoding="utf-8")

# Record final archive hashes after link repairs and the relocation follow-up.
manifest_path = archive / "learning-preparation/migration-manifest.json"
manifest = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
for entry in manifest:
    entry["ArchivedSha256"] = hashlib.sha256((root / entry["DestinationRelative"]).read_bytes()).hexdigest()
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
(archive / "learning-preparation/link-repairs.json").write_text(json.dumps(repairs, indent=2) + "\n", encoding="utf-8")
print(f"Documented Task 016, preserved prior edits, and repaired {len(repairs)} archived document links.")
