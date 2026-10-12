# TASK: 007 - Read saved plans and explain Terraform state

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.

The user could not open create.tfplan, repair.tfplan, and destroy.tfplan as code.
The user also requested comments for terraform.tfstate.

Previous task: [Task 006](<../../../../../tracebility-doc/TASK-006-ADD-SIMPLE-CODE-COMMENTS.md>).

Saved plans use an opaque binary format.
Terraform show produces readable output.
The actual state file uses JSON, which does not permit comments.
A separate JSONC learning copy permits explanations beside fields.

## Implementation

Repository: [handson-learning-technologies-locally](https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally), branch `main`.
Verified base: `08327fe25dad648a53a1f1c310ceacbe751d67f7`.

- Added [inspection script](<../../../../../labs/stage-01-terraform/inspect-generated-files.ps1>) with explanations beside commands and blocks.
- Added [state and plan guide](<../../../../../labs/stage-01-terraform/STATE_AND_PLAN_GUIDE.md>).
- Linked the guide from the existing Stage 1 guide and stage record.
- Added an ignore rule for local inspection output.
- Generated local text views for the three plans and the state.
- Generated a commented state copy named `terraform.tfstate.explained.jsonc`.

Local copies are under `labs/stage-01-terraform/.local-inspection/`.
They remain outside Git.
The actual saved plans and Terraform state remain unchanged.

## Execution

Observed: inspected the files and confirmed current state format version 4.
The executable version was 1.16.5 and the state serial was 6.
The outputs object and resource list were empty after Stage 1 destruction.

Parsed the inspection script successfully.
Ran Terraform show for each saved plan and the state file.
Each operation succeeded and produced a readable text copy.
Created the commented copy from actual state lines.
Removed comment lines in memory and confirmed the JSON matched the source after newline normalization.
Parsed that copied JSON successfully.

Compared SHA256 checksums before and after inspection.
All three original plans and the original state file were unchanged.
No plan was applied. No new cluster query or resource change occurred.

During preparation, a PowerShell string replacement had a syntax error.
It changed no files.
Replaced it with a direct patch, parsed the script, and completed execution successfully.

Sources:
[Terraform show](https://developer.hashicorp.com/terraform/cli/commands/show)
and [saved plan format](https://developer.hashicorp.com/terraform/cli/commands/plan).

## Results

Status: complete for readable views and field explanations.
The learner checkpoints remain open.
The three plan views are historical proposals from the completed exercise.

The original state is valid JSON.
The learning copy has comments and uses JSONC.
It is an explanation file, not a state file for Terraform.

### Handover

- Starting point: [state and plan guide](<../../../../../labs/stage-01-terraform/STATE_AND_PLAN_GUIDE.md>) and the local inspection directory.
- Remaining work: read the proposal for each action and explain the state fields.
- Acceptance: distinguish configuration, saved proposal, stored state, and current cluster state before repeating the exercise.
- Authorization/dependencies: the user requested readable explanations. The script requires the installed Terraform version and existing saved files.

### Follow-up: 2026-10-11

The inspection script and guide were committed and pushed as `d5bd99d54dd8093f9db3dffd5d85010bf25efebc`. The generated local views remain ignored. The user then requested a professional teaching lesson with a topic-specific filename. [Task 008](TASK-008-ADD-GUIDED-TERRAFORM-LESSON.md) adds Terraform Teacher.md.

Next task: 008 - Add a guided Terraform teaching lesson.
