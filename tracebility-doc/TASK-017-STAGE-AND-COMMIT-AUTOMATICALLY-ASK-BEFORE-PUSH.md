# TASK: 017 - Stage and commit automatically; ask before push

## Understanding

Date/timezone: 2026-10-12, Asia/Calcutta.
Request: do not ask for staging or commits; ask only before pushing.
Previous task: [Task 016](TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md). The active Terraform lesson continues in [Task 005](TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md).
This instruction replaces the older standing permission to push without confirmation. System sandbox controls still apply.

## Implementation

Repository: `cherrykrishcopilot2/handson-learning-technologies-locally`; branch `main`.
Verified starting commit: `1ad1b53`; working tree clean.
Updated [AGENTS.md](../AGENTS.md) to stage and commit checked changes automatically, then request approval for the identified commits before pushing.
Updated this record and the task/goals indexes. No application or infrastructure code changed.

## Execution

Observed: read the existing instructions and checked the current branch and clean working tree.
Reviewed the documentation diff and local links. No cluster, Terraform, Docker, or application commands ran.
Local staging and commit use the standing permission. The containing Git commit identifies this saved preference change.
No push is performed for this change without a new user approval.

## Results

Status: preference documented locally; remote publication pending approval.
The earlier lesson commits were already pushed before this new instruction. They are not rewritten.
Learning checkpoints remain open.

### Handover

- Starting point: the updated AGENTS.md and this record on `main`.
- Remaining work: obtain approval for any future push before executing it. Continue the Terraform prediction checkpoint in Task 005.
- Acceptance: no routine user-confirmation question for staging or commits; an explicit approval is obtained before each new push.
- Authorization/dependencies: staging and commits are authorized. Push approval has not been granted for these changes. System sandbox requirements are separate from the repository preference.

Next task: Not assigned.

### Delivery authorization follow-up: 2026-10-12

The user explicitly allowed pushing the continuous teaching update and receiving a ChatGPT review prompt. This authorizes publishing the pending local preference/feedback commits together with Task 018's reviewed teaching changes. Future unrelated pushes still require approval. This note records authorization, not a completed push.

Project-only clarification: the user reiterated no requests for saving or committing and asked to remember this only for the learning project. AGENTS.md now explicitly covers saving, staging, and commits within this repository. No global skill or other project instruction was modified. System sandbox checks cannot be disabled by this preference; they are distinct from asking for workflow authorization.
Observed publication: push of this teaching delivery, including the pending preference and learner-feedback commits, succeeded through `79c504d`. The earlier pending publication status above is historical.

### Direct commit and sandbox explanation: 2026-10-12

The user asked why staging/committing need permission and requested direct commits instead of a separate staging step. Git staging selects a snapshot in its index; commit records that snapshot. Reviewed edits to tracked files can be committed with explicit paths in one command. New files still need adding before their first commit.
The active environment grants this agent read-only access to `.git`, even though normal project files are writable. Earlier `index.lock` failures demonstrated this boundary. Both staging and committing write repository metadata; combining commands cannot remove the system boundary. AGENTS.md records workflow authorization but cannot override enforced sandbox controls.
Consulted [official OpenAI sandbox documentation](https://learn.chatgpt.com/docs/sandboxing), which explains that spawned Git commands inherit sandbox restrictions and that approval and sandbox controls are separate.
Updated only this project's instructions and existing preference record/index. These reviewed tracked changes use one direct commit command. No push is authorized by this explanation request; publication remains pending. Terraform teaching and assessment status are unchanged.

Next task: Not assigned.
