# Stage 10: Optional cloud and enterprise extensions

Updated: 2026-10-12 (Asia/Calcutta). Track: extension.
Status: LocalStack and Terraform resource lifecycle verified; application integration and learner checkpoint pending.

Publication, 2026-10-12: the approved Terraform AWS module, lesson and delivery record are pushed to main. [Task 019](../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md) records remote verification. Use the [ChatGPT review guide](../labs/terraform-aws/CHATGPT_REVIEW_GUIDE.md) for the separate assessment. Learner completion remains pending.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Understand

Current focus: provision S3, DynamoDB, and SQS with Terraform through external LocalStack, then wrap that same module with Terragrunt.
The earlier namespace exercise is the introductory lifecycle lab.
Existing script-created storage fixtures are not Terraform-managed resources.
Task 019 implements the AWS module. The Terragrunt wrapper/state transition remains planned; learner assessment remains pending.
See [Task 010](../tracebility-doc/TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md) and the current application proposal.

- [ ] Select one extension and explain its local scope and limitations.

## Hands-on work

- [x] Record the chosen extension: Terraform S3, DynamoDB and SQS through external LocalStack.
- [x] Verify prerequisites and local service availability for this selected resource exercise.
- [x] Implement the Terraform/provider-to-emulator integration and record versions/configuration; application integration remains later work.

## Failure and recovery

- [x] Change the queue visibility timeout outside Terraform, inspect its in-place repair, and restore the declared value.

## Learning checkpoint

- [ ] Demonstrate the selected integration and explain which parts are local analogies.

## Evidence and completion

Early setup is recorded in [Task 012](../tracebility-doc/TASK-012-LOCALSTACK-SETUP-AND-PORTABILITY.md). Activation, S3/DynamoDB storage checks and Windows CLI installation passed. Read [LocalStack Teacher](<../labs/localstack/LocalStack Teacher.md>) for credential and second-laptop setup. This preparation does not complete earlier learning stages.

Terraform execution: [Task 019](../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md), 2026-10-12. A reusable module creates three dedicated resources using AWS provider 6.68.0 and Terraform 1.16.5. API readback, controlled queue drift repair, deletion/absence and recreation checks passed. Final state has three resources and the final plan has no changes. These checked implementation items describe agent execution, not learner checkpoint completion.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

Choose one extension at a time; completing every option is not required. LocalStack emulates AWS APIs, not Azure, and is not a prerequisite for Terraform. Verify current service coverage and licensing before selecting it.

Design follow-up, 2026-10-18: the [hybrid OCI learning strategy](HYBRID-OCI-LEARNING-STRATEGY.md) proposes an optional, separate OCI Dev exercise. It preserves this LocalStack extension and its Terraform state. No OCI work or learner checkpoint is complete because of this design.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

Follow-up, 2026-10-12: [Task 015](../tracebility-doc/TASK-015-EXPLAIN-CROSS-PROJECT-WORKING-FILES.md) explains the LocalStack staging copies found in the separate Elastic Runner project folder. The maintained lab files are here under `labs/localstack`. This investigation did not change runtime configuration or complete a learner checkpoint.

Consolidation follow-up, 2026-10-12: the preparation copies mentioned above were moved into [the repository archive](../archive/learning-preparation/README.md).
[Task 016](../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) records verification. The current LocalStack lab remains under labs/localstack.
