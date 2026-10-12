# TASK: 008 - Add a guided Terraform teaching lesson

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.

The user found the README too compact for learning.
The user requested a lesson that teaches like a professional teacher.
It must explain where to start, why, what, and how.
Use simple English based on the earlier ASD-STE100 request.

The user requested topic-specific names.
The Stage 1 filename is Terraform Teacher.md.
Future stage lessons will use names such as Terragrunt Teacher.md and Argo CD Teacher.md.

Previous task: [Task 007](<../../../../../tracebility-doc/TASK-007-READ-PLANS-AND-EXPLAIN-STATE.md>).

## Implementation

Repository: [handson-learning-technologies-locally](https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally), branch `main`.
Verified base: `d5bd99d54dd8093f9db3dffd5d85010bf25efebc`.

- Added [Terraform Teacher.md](<../../../../../labs/stage-01-terraform/Terraform Teacher.md>) beside the Stage 1 README.
- Added a study route and learning objectives before commands.
- Explained the tools and the distinction between configuration, live object, and state.
- Connected every current lab file to its role.
- Added guided file reading and questions at stopping points.
- Added prediction, command, expected result, and explanation for each lifecycle operation.
- Added generated-file explanations, common failures, and an understanding check with answer notes.
- Linked the lesson from the README, stage goal, and goals index.
- Recorded the teaching-document naming rule in project instructions and the learning code standard.

The lesson is specific to the existing local lab.
Its runtime account cites Task 005.
Expected practice results are marked as expected, not as new observations.

## Execution

Observed: read the existing README, state/plan guide, stage checklist, and project instructions.
Confirmed a clean working tree at the base before this documentation change.
Reviewed official Terraform command and state documentation.

Reviewed the lesson against the four HCL files and recorded lifecycle results.
Checked local links and fenced code blocks.
Checked the PowerShell examples for syntax.
No command examples were executed against the cluster for this documentation task.

## Results

Status: complete for the teaching document.
The user still needs to explain and repeat the exercise.
No learner checklist was marked complete.

### Handover

- Starting point: [Terraform Teacher.md](<../../../../../labs/stage-01-terraform/Terraform Teacher.md>), Sections 1–4.
- Remaining work: follow the study route, predict each operation, practise, and record the learner's own explanation.
- Acceptance: distinguish the three resource views and explain the lifecycle before checking Stage 1 complete.
- Authorization/dependencies: the user requested this teaching document and stage-specific filenames. Future lessons apply this convention when their stages start.

### Follow-up: 2026-10-11

The teaching lesson was committed and pushed as `451f965a289acd20c6196fb469064bdb776ae8df`.
The user requested prepared readable files without running inspection each time.
[Task 009](TASK-009-PREPARE-READABLE-FILES-AUTOMATICALLY.md) updates the workflow convention and output folders.

Next task: 009 - Prepare readable plan and state files during lab work.
