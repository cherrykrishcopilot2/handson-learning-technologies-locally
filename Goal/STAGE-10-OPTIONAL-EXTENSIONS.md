# Stage 10: Optional cloud and enterprise extensions

Updated: 2026-10-12 (Asia/Calcutta). Track: extension.
Status: LocalStack storage and CLI setup complete; application integration and learner checkpoint pending.

[Goals index](<0) goals.md>) · [Learning plan](LEARNING_PLAN.md) · [Task index](<../tracebility-doc/0) task.md>)

## Understand

Current focus: provision S3, DynamoDB, and SQS with Terraform through external LocalStack, then wrap that same module with Terragrunt.
The earlier namespace exercise is the introductory lifecycle lab.
Existing script-created storage fixtures are not Terraform-managed resources.
The AWS module and Terragrunt state transition remain planned; no learner checkbox is completed by this clarification.
See [Task 010](../tracebility-doc/TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md) and the current application proposal.

- [ ] Select one extension and explain its local scope and limitations.

## Hands-on work

- [ ] Record the chosen extension: LocalStack S3/SQS with Terraform, personal CI, node labels/taints, ApplicationSets, or ARC.
- [ ] Verify prerequisites, compatibility, access/licensing and capacity for that choice.
- [ ] Implement one complete integration and record versions/configuration.

## Failure and recovery

- [ ] Introduce a relevant reversible fault: wrong local endpoint, stale image, unschedulable Pod or disconnected destination; diagnose and recover.

## Learning checkpoint

- [ ] Demonstrate the selected integration and explain which parts are local analogies.

## Evidence and completion

Early setup is recorded in [Task 012](../tracebility-doc/TASK-012-LOCALSTACK-SETUP-AND-PORTABILITY.md). Activation, S3/DynamoDB storage checks and Windows CLI installation passed. Read [LocalStack Teacher](<../labs/localstack/LocalStack Teacher.md>) for credential and second-laptop setup. This preparation does not complete earlier learning stages.

- [ ] Required work, recovery and learner explanation are demonstrated.
- [ ] Task evidence and handover are updated; this stage and the goals index agree.
- [ ] Stage complete.

## Notes

Choose one extension at a time; completing every option is not required. LocalStack emulates AWS APIs, not Azure, and is not a prerequisite for Terraform. Verify current service coverage and licensing before selecting it.

Update this document and the linked task record during relevant learning sessions. Check only observed outcomes; record dates and evidence before marking completion.

Follow-up, 2026-10-12: [Task 015](../tracebility-doc/TASK-015-EXPLAIN-CROSS-PROJECT-WORKING-FILES.md) explains the LocalStack staging copies found in the separate Elastic Runner project folder. The maintained lab files are here under `labs/localstack`. This investigation did not change runtime configuration or complete a learner checkpoint.

Consolidation follow-up, 2026-10-12: the preparation copies mentioned above were moved into [the repository archive](../archive/learning-preparation/README.md).
[Task 016](../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) records verification. The current LocalStack lab remains under labs/localstack.
