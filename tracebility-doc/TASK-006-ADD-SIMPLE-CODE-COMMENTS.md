# TASK: 006 - Add simple code comments for learning

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.

The user requested detailed code comments for learning.
The user clarified the requested language standard as ASD-STE100 Simplified Technical English.
Explain each meaningful line, value, expression, and block.
Apply this preference to future HCL, Kubernetes, Kustomize, Argo CD, scripts, workflows, and other authored files.

Previous task: [Task 005](TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md).

## Implementation

Repository: [handson-learning-technologies-locally](https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally), branch `main`.
Verified base: `a5cd584a736b219f0456c5f7f2212eb63c0ffc03`.
These edits add comments and explanations. They preserve the executable HCL settings.

- Added [comment standard](../LEARNING_CODE_STANDARD.md) with simple sentences, defined terms, and explanations beside code.
- Added [project instructions](../AGENTS.md) to carry this preference into later work in this repository.
- Added comments to [versions.tf](../labs/stage-01-terraform/versions.tf), [main.tf](../labs/stage-01-terraform/main.tf), [variables.tf](../labs/stage-01-terraform/variables.tf), and [outputs.tf](../labs/stage-01-terraform/outputs.tf).
- Explained version pins, provider identity, kubeconfig, explicit context, namespace scope, labels, list positions, and outputs.
- Explained each PowerShell command in the [Stage 1 guide](../labs/stage-01-terraform/README.md).
- Added a [lock file guide](../labs/stage-01-terraform/LOCK_FILE_GUIDE.md) for generated fields and checksum entries.
- Updated the Stage 1 record, task index, preceding task, and README entry points.

The current project instructions record this new user request.
They do not restore the earlier project instructions that the user revoked.
Standard JSON and generated files use separate field guides where comments would be invalid or replaced.

## Execution

Observed: checked repository state and the four existing HCL files.
The working tree was clean at the verified base before these edits.

Compared the executable HCL lines before and after the edits.
Excluded comments and differences in spacing around equals signs from this comparison.
All four files matched.

Reviewed explanations against the actual settings.
Observed: Terraform formatting, fmt -check, and validate passed. The comparison after formatting confirmed unchanged executable HCL.
No new namespace creation, repair, or deletion is part of this task.

Sources:
[ASD-STE100 FAQ](https://www.asd-ste100.org/STE_faq.html),
[official writing rules](https://www.asd-ste100.org/assets/files/ASD-STE100_ISSUE9.pdf),
and [Terraform lock file documentation](https://developer.hashicorp.com/terraform/language/files/dependency-lock).

The official FAQ describes writing rules and a controlled dictionary.
The official search excerpt confirmed the short-sentence rule for instructions.
Direct access to the full PDF failed in the browser tool.
The comments use these principles; a complete dictionary and grammar conformance review was not performed.

## Results

Status: complete for code explanations and configuration validation.
Stage 0 and Stage 1 learner checkpoints remain open.
Comments do not establish that the learner has completed an exercise.

### Handover

- Starting point: `main`, [comment standard](../LEARNING_CODE_STANDARD.md), and the commented Stage 1 files.
- Remaining work: the learner reads each explanation, predicts command results, and repeats the Stage 1 exercise.
- Acceptance: record the learner's explanation and observed results before checking the learning goals complete.
- Authorization/dependencies: the user requested these comments and their use in future files. No additional cluster operations are required.

### Follow-up: 2026-10-11

The code explanations were committed and pushed as `08327fe25dad648a53a1f1c310ceacbe751d67f7`. The user then requested readable saved plans and comments for generated state. [Task 007](TASK-007-READ-PLANS-AND-EXPLAIN-STATE.md) supplies the inspection views and JSONC learning copy.

Next task: 007 - Read saved plans and explain Terraform state.

### Follow-up: 2026-10-12 - Use simple English for all explanations

Understanding: the user requested ASD-STE100 for all future explanations, comments, task records, and teaching documents.
The purpose is to make learning easier and faster.

Implementation: added this rule to AGENTS.md and expanded LEARNING_CODE_STANDARD.md.
The rule includes chat replies, guides, and review prompts.
Use short sentences, active sentences, defined terms, and consistent terms.
Keep commands, code identifiers, file paths, and quoted source text exact.
Apply the rule to new text and text that changes.
Historical records and generated source files keep their original content.

Execution: reviewed the changed instructions and their links.
No code, infrastructure, saved plan, or Terraform state changed.
No full check against the ASD-STE100 dictionary was performed.

Results: the broader language rule is saved for this project.
The task and goals indexes record the change.
Learner progress is unchanged.
Save the reviewed changes in a local commit. Push approval is still required for this new change.

Handover: use AGENTS.md and LEARNING_CODE_STANDARD.md for each future explanation.
The earlier Task 007 remains the historical next task for the original code-comment work.

Next task: Not assigned.

### Publication follow-up: 2026-10-18

Observed: the user requested publication of all local work.
Before publication, `main` was one commit ahead of `origin/main`.
The local commit was `3f4d561`, which records the project-wide ASD-STE100 communication rule.
The working tree had no other changes.

The publication record was added after the commit was verified.
The two commits will be pushed together.

Next task: Not assigned.
