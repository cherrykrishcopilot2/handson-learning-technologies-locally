# TASK: 009 - Prepare readable plan and state files during lab work

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.

The user requested prepared readable files without running inspection each time.
Use Readable Files for plan views and Readable State Files for state views.
Selected timing: refresh copies after creating a saved plan or changing state during assistant-run lab work.
The user briefly requested inspection only at session end, then explicitly withdrew that instruction.
The latest request restores the original timing.

Previous task: [Task 008](TASK-008-ADD-GUIDED-TERRAFORM-LESSON.md).

## Implementation

Repository: [handson-learning-technologies-locally](https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally), branch `main`.
Verified base: `451f965a289acd20c6196fb469064bdb776ae8df`.

- Updated [inspection script](../labs/stage-01-terraform/inspect-generated-files.ps1) to use the two visible folders.
- Updated the script to skip absent sources and explain state only when a state file exists.
- Added Git ignore rules for both generated folders.
- Updated [project instructions](../AGENTS.md) to refresh copies after saved plans or state change.
- Updated the code standard, README, teacher lesson, inspection guide, stage record, and task index.
- Moved the five existing readable copies into the requested folders and refreshed them.

The selected rule refreshes after plan or state changes.
The session-end-only proposal was prepared in staging but was not saved to the learning repository.
The write, commit, and push request for that proposal was rejected by the user; the command did not run.
The user's latest correction restores the convention already in the repository instructions.
This convention governs assistant-run sessions; it does not install a background file watcher.

## Execution

Observed: parsed the changed script successfully.
A focused state-only check skipped all three missing plans and produced the state views.
The full lab inspection produced all three plan views and both state views.
Original plan and state checksums remained unchanged.

The five old views were moved with native PowerShell file operations.
Resolved folder paths were checked to remain inside the Stage 1 lab.
Removal of the empty old inspection directory was refused by the filesystem.
The empty old directory may remain; this does not affect the new views.
Optional directory cleanup is deferred so it does not delay learning.

An initial staging text replacement did not match the source newline format.
It stopped before saving script changes.
A normalized replacement then produced the script that passed execution.

No Terraform apply, resource mutation, or new cluster query occurred.
This follow-up changes the audit record only. The existing script and timing instructions already match the latest request.
At the earlier documentation handover, the readable-folder changes were uncommitted and unpushed.

## Results

Status: complete for the output folders and the selected refresh convention.
The learner checkpoints remain open.
The readable files are available locally.
Generated copies remain excluded from Git.

### Handover

- Starting point: [Terraform Teacher.md](<../labs/stage-01-terraform/Terraform Teacher.md>), Sections 1–4.
- Remaining work: continue teaching and hands-on practice. Refresh readable views after creating a saved plan or changing state.
- Acceptance: the readable views match available source files and the original plan and state files stay unchanged.
- Authorization/dependencies: the user requested prepared copies and restored the original timing. No new inspection is required now because the source files have not changed.

### Follow-up: 2026-10-11 - Commit and push request

The user authorized committing and pushing the current changes.
Pre-commit review confirmed branch main and the intended private repository remote.
Git diff --check passed. Only the script, ignore rules, teaching documents, and task records changed.
The full inspection and state-only check already recorded above provide the execution evidence.
Generated readable copies remain local and ignored by Git.
This note records the pre-commit review. Git history and the remote branch provide publication evidence after the push.

### Follow-up: 2026-10-11 - Standing commit and push permission

Observed: readable-folder changes were committed and pushed to main as 870b55741033523f9a8e6400164d142e0b096472.
The remote branch matched that commit and the working tree was clean.
The user then gave standing permission to commit and push subsequent learning work in this repository without repeated confirmation.
This preference is recorded in AGENTS.md and applies to handson-learning-technologies-locally.
System sandbox permissions still apply.
This follow-up changes instructions and audit prose only. No lab command or infrastructure change is required.

### Follow-up: 2026-10-11 - Application learning proposal

The standing commit and push preference was saved and pushed as c5553058b2748c2cf622ac7a211c80a41c129949.
The user asked for a proposal to learn the technologies through one application.
[Task 010](TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md) records the analysis. Active stage goals remain unchanged.

Next task: 010 - Propose learning through one application.
