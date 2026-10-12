# TASK: 018 - Continuous teaching and ChatGPT review

## Understanding

Date/timezone: 2026-10-12, Asia/Calcutta.
Previous preference task: [Task 017](TASK-017-STAGE-AND-COMMIT-AUTOMATICALLY-ASK-BEFORE-PUSH.md). Terraform lesson: [Task 005](TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md).
Request: teach without intermediate question-and-answer exchanges. Provide a ChatGPT prompt for assessment after teaching, based on the delivered commit. The user explicitly permits pushing this teaching update.
This push authorization covers this delivery and its recorded follow-up. It does not silently restore blanket permission for future pushes.

## Implementation

Repository: `cherrykrishcopilot2/handson-learning-technologies-locally`; branch `main`.
Starting revision: `77b0e18`; clean working tree; two local commits await publication.
Updated AGENTS.md with the teaching/assessment preference. Expanded the existing Terraform Teacher with a continuous walkthrough and a conceptual flowchart. Added a copyable ChatGPT review prompt and linked it from the stage README.
Updated Task 005, Task 017, stage goals, and both indexes. No executable HCL, scripts, runtime configuration, saved plans, or state changed.

## Execution

Observed: read the existing lesson, code, active instructions, and task records. Reviewed the continuous explanation against the four HCL files and the earlier recorded namespace exercise.
Validated authored document links and Git whitespace changes. No Terraform, Kubernetes, application, or Docker operation ran. Generated-file inspection is not applicable because no plan or state was created or changed.
Publication is authorized by this user request. Actual commit/push results are recorded after execution.

## Results

Status: written foundational teaching and assessment prompt prepared; learner assessment and independent practical repetition remain pending.
No question is posed to the learner during this teaching delivery. The completed document retains questions for the separate ChatGPT review.
The prompt instructs ChatGPT to request files if private-repository access is unavailable and to avoid claiming unseen evidence.

### Handover

- Starting point: continuous walkthrough in [Terraform Teacher](<../labs/stage-01-terraform/Terraform Teacher.md>) and [ChatGPT Review Prompt](<../labs/stage-01-terraform/ChatGPT Review Prompt.md>) at the delivered teaching commit.
- Remaining work: user reads the lesson and requests a separate ChatGPT review. Later, practise the namespace lifecycle with current cluster checks and provide execution evidence. Proceed to application flow and Docker/Kubernetes teaching when appropriate.
- Acceptance: teaching explains the files, operations, drift, state, cleanup, and failure recovery without demanding intermediate answers. A copyable prompt names exact review files and the delivered commit. Assessment results are not fabricated.
- Authorization/dependencies: this teaching delivery and push are explicitly authorized. Later pushes retain the request-for-approval rule. ChatGPT file access and learner evidence are external dependencies; no review has yet occurred.

### Publication evidence and project-only preference

Authored document links, code-fence pairing, and `git diff --check` passed. Teaching commit `79c504d` was created on `main` and pushed successfully to origin. The push also published pending commits `4fc71f3` and `77b0e18`, as explicitly authorized by this user request.
The user reiterated that saving and committing should not require questions and that this preference is project-only. The clarification is saved in this repository's AGENTS.md and Task 017; global skills and sibling projects remain unchanged.
This follow-up is saved in a delivery audit commit. The exact teaching reference for ChatGPT remains `79c504d`; its lesson files are unchanged by the audit follow-up. No learner assessment or runtime practice occurred.

Next task: Not assigned.

### Actual pushed topic commits: 2026-10-12

The user requested all pushed commits for each topic rather than a placeholder teaching commit. Updated the project instruction and current Terraform review prompt with 14 chronological topic commits and published review revision `fa03dd22d6d85173d6b96c3294be2274c34888f3`.
Observed: enumerated topic-file history reachable through `origin/main`, covering the stage directory, Stage 1 goals and Terraform task records. The local workflow commit `2c55b80` is excluded from the pushed list. No new remote query ran; origin/main matches the last successful push observed in this chat.
Earlier commits are teaching history, and the latest published files define the current lesson. Local AWS provisioning and the later Terragrunt wrapper are clearly marked as planned. Separate ChatGPT assessment remains unperformed.
Reviewed the authored diff, document links and exact commit IDs. This prompt/route clarification is committed locally; no new push is authorized by the clarification alone.

Next task: Not assigned.
