# Stage 2: Terragrunt fundamentals

Updated: 2026-10-11 (Asia/Calcutta). Track: core course.
Status: Not started.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Understand

Application-linked direction, 2026-10-12: first provision local S3, DynamoDB, and SQS with Terraform. Then wrap the same reusable module with Terragrunt. Preserve its state and verify no unintended resource changes. The wrapper and state transition are planned, not executed; see [Task 010](../tracebility-doc/TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md).

- [ ] Explain reusable modules, includes, inputs and root/common/context/env/project HCL.
- [ ] Explain local backends, dependencies and where each unit keeps its state.

## Hands-on work

- [ ] Select compatible Terraform/Terragrunt versions and record them.
- [ ] Recreate the sandbox namespace through a reusable module and Terragrunt unit.
- [ ] Add a separate ConfigMap unit consuming the namespace output; keep ownership separate from Argo CD.

## Failure and recovery

- [ ] Change an input and explain the resulting plan.
- [ ] Introduce and diagnose a bad module path; restore it.

## Learning checkpoint

- [ ] Trace each configuration value to its source.
- [ ] Explain state locations and demonstrate the unit dependency.

## Evidence and completion

No execution task assigned yet. Add a link when work begins; do not mark planned exercises complete.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.
