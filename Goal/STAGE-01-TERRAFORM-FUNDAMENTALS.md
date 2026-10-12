# Stage 1: Terraform fundamentals

Updated: 2026-10-12 (Asia/Calcutta). Track: core course.
Status: Runtime lifecycle complete; learner checkpoint pending.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Start learning here

Read [Terraform Teacher.md](<../labs/stage-01-terraform/Terraform Teacher.md>).
Start with Sections 1–4, then follow its study route and predictions.
[Task 008](../tracebility-doc/TASK-008-ADD-GUIDED-TERRAFORM-LESSON.md) records the lesson.
Reading the document does not complete the learner checkpoint.

## Understand

- [ ] Explain provider, resource, variable, output and state.
- [ ] Explain init, plan, apply and destroy before executing them.

## Hands-on work

- [x] Locate or install Terraform; record the selected version and Kubernetes provider version.
- [x] Configure the Kubernetes provider with an explicit local context and preserve the provider lock file.
- [x] Create only the platform-iac-lab sandbox namespace; inspect outputs and local state.
- [x] Exclude state/credentials from Git and keep the application namespace separate.

## Failure and recovery

- [x] Change a harmless namespace label outside Terraform, inspect drift and restore the declared value.

## Learning checkpoint

- [ ] Explain the plan and state in your own words.
- [ ] Create and destroy only the sandbox namespace, verifying the result.

## Code explanations

[Task 006](../tracebility-doc/TASK-006-ADD-SIMPLE-CODE-COMMENTS.md) adds explanations beside each HCL setting and guide command.
Use the [comment standard](../LEARNING_CODE_STANDARD.md) for future files.
The learner checkpoint remains open.
[Task 007](../tracebility-doc/TASK-007-READ-PLANS-AND-EXPLAIN-STATE.md) adds readable saved-plan views and a commented state copy. See the [state and plan guide](../labs/stage-01-terraform/STATE_AND_PLAN_GUIDE.md).

## Prepared readable copies

During assistant-run lab work, copies are refreshed after a saved plan or state change.
Plan views are in Readable Files beside the lab code.
State views are in Readable State Files beside the lab code.
[Task 009](../tracebility-doc/TASK-009-PREPARE-READABLE-FILES-AUTOMATICALLY.md) records this convention.

## Evidence and completion

Runtime evidence: [Task 005](../tracebility-doc/TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md), executed 2026-10-11. Terraform 1.16.5/provider 3.3.0: create, state/output inspection, label drift, in-place repair and destroy passed. Sandbox namespace removed; other namespace names preserved. Checked practical items represent agent execution; the learner must still explain and repeat the lifecycle using the [guide](../labs/stage-01-terraform/README.md).

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

Guided session, 2026-10-12: resumed the explanation checkpoint in Terraform Teacher Sections 1–4. The first prediction covers a manual label change, plan, and apply. No learner answer or new runtime result is recorded yet. Continue in Task 005; all open learning items remain open.

Learner follow-up, 2026-10-12: the first answer correctly described no automatic repair and plan's proposed changes. Feedback identified `apply` as the execution command and distinguished repairing drift from changing desired configuration. Command understanding and independent practice remain pending. See Task 005; no full checkpoint is marked complete.

Teaching preference, 2026-10-12: the user wants continuous explanation and separate ChatGPT assessment after delivery. The teacher now includes a complete foundational walkthrough and a copyable review prompt. [Task 018](../tracebility-doc/TASK-018-CONTINUOUS-TEACHING-AND-CHATGPT-REVIEW.md) records this change. Written teaching delivery does not complete the learner checkpoint.
