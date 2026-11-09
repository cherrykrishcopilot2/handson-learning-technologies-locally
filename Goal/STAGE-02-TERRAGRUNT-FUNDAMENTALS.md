# Stage 2: Terragrunt fundamentals

Updated: 2026-11-09 (Asia/Calcutta). Track: core course.
Status: Dev initialized and no-change plan verified; learner explanation and later exercises pending.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Understand

Application-linked direction, 2026-10-12: first provision local S3, DynamoDB, and SQS with Terraform. Then wrap the same reusable module with Terragrunt. Preserve its state and verify no unintended resource changes. The wrapper and state transition are planned, not executed; see [Task 010](../tracebility-doc/TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md).

- [ ] Explain reusable modules, includes, inputs and root/common/context/env/project HCL.
- [ ] Explain local backends, dependencies and where each unit keeps its state.

## Hands-on work

- [x] Select compatible Terraform `1.16.5` and Terragrunt `v1.2.1` versions. User execution recorded in [Task 020](../tracebility-doc/TASK-020-TERRAGRUNT-ENVIRONMENTS-AND-TEACHER.md).
- [x] Wrap the local AWS Terraform configuration with a Terragrunt dev unit. Existing state lineage and three resource addresses were preserved; the final plan showed no changes.
- [ ] Trace shared inputs and outputs; add a separate dependent unit only when the application requires a real dependency.

## Failure and recovery

- [ ] Change an input and explain the resulting plan.
- [ ] Introduce and diagnose a bad module path; restore it.

## Learning checkpoint

- [ ] Trace each configuration value to its source.
- [ ] Explain state locations and demonstrate the unit dependency.

## Evidence and completion

[Task 020](../tracebility-doc/TASK-020-TERRAGRUNT-ENVIRONMENTS-AND-TEACHER.md) records the dev init, state list, resource recreation, live API inspection, and no-change plan. Learner explanation and later exercises remain open.

Terraform prerequisite: [Task 019](../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md) provisions S3, DynamoDB and SQS through external LocalStack. The dev Terragrunt unit uses its existing root and state. Staging and prod remain prepared only. The earlier namespace/ConfigMap route is replaced for this application-linked lesson; historical tasks remain intact.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.
