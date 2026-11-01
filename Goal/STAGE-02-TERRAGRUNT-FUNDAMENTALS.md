# Stage 2: Terragrunt fundamentals

Updated: 2026-10-12 (Asia/Calcutta). Track: core course.
Status: Environment files and lesson prepared; Terragrunt validation and learner practice pending.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Understand

Application-linked direction, 2026-10-12: first provision local S3, DynamoDB, and SQS with Terraform. Then wrap the same reusable module with Terragrunt. Preserve its state and verify no unintended resource changes. The wrapper and state transition are planned, not executed; see [Task 010](../tracebility-doc/TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md).

- [ ] Explain reusable modules, includes, inputs and root/common/context/env/project HCL.
- [ ] Explain local backends, dependencies and where each unit keeps its state.

## Hands-on work

- [ ] Select compatible Terraform/Terragrunt versions and record them.
- [ ] Wrap the verified local AWS Terraform configuration with a Terragrunt unit, preserving its three resources and existing state.
- [ ] Trace shared inputs and outputs; add a separate dependent unit only when the application requires a real dependency.

## Failure and recovery

- [ ] Change an input and explain the resulting plan.
- [ ] Introduce and diagnose a bad module path; restore it.

## Learning checkpoint

- [ ] Trace each configuration value to its source.
- [ ] Explain state locations and demonstrate the unit dependency.

## Evidence and completion

[Task 020](../tracebility-doc/TASK-020-TERRAGRUNT-ENVIRONMENTS-AND-TEACHER.md) records the prepared files and pending checks. Do not mark planned exercises complete.

Terraform prerequisite: [Task 019](../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md) provisions S3, DynamoDB and SQS through external LocalStack. The prepared Terragrunt files select its existing root and state for dev. Terragrunt validation and the dev plan remain pending. The earlier namespace/ConfigMap route is replaced for this application-linked lesson; historical tasks remain intact.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.
