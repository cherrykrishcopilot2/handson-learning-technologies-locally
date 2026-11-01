# Learning goals and progress

Updated: 2026-10-18 (Asia/Calcutta).

[Learning plan](LEARNING_PLAN.md) defines the course. Stage documents track learning progress; [task records](<../tracebility-doc/0) task.md>) preserve changes, execution evidence and handover.

[Hybrid OCI learning strategy](HYBRID-OCI-LEARNING-STRATEGY.md) records an optional Dev design. It does not change stage status or authorize OCI resources. [Task 022](../tracebility-doc/TASK-022-RECORD-HYBRID-OCI-STRATEGY.md) records this research.

## Core course

- [ ] [Stage 0: Workstation and cluster](STAGE-00-WORKSTATION-AND-CLUSTER.md) — runtime checks complete; learner checkpoint pending
- [ ] [Stage 1: Terraform fundamentals](STAGE-01-TERRAFORM-FUNDAMENTALS.md) — runtime lifecycle complete; learner checkpoint pending
- [ ] [Stage 2: Terragrunt fundamentals](STAGE-02-TERRAGRUNT-FUNDAMENTALS.md) — environment files and lesson prepared; validation and learner practice pending
- [ ] [Stage 3: Docker and Kubernetes apps](STAGE-03-DOCKER-AND-KUBERNETES-APPS.md) — application source verified locally; Docker/Kubernetes deferred
- [ ] [Stage 4: Kustomize and configuration](STAGE-04-KUSTOMIZE-AND-CONFIGURATION.md) — not started
- [ ] [Stage 5: Helm basics](STAGE-05-HELM-BASICS.md) — not started
- [ ] [Stage 6: Argo CD and GitOps](STAGE-06-ARGO-CD-AND-GITOPS.md) — not started
- [ ] [Stage 7: Istio and traffic](STAGE-07-ISTIO-AND-TRAFFIC.md) — not started

## Extensions

- [ ] [Stage 8: Identity and persistence](STAGE-08-IDENTITY-AND-PERSISTENCE.md) — not started
- [ ] [Stage 9: TLS and operations](STAGE-09-TLS-AND-OPERATIONS.md) — not started
- [ ] [Stage 10: Optional cloud and enterprise extensions](STAGE-10-OPTIONAL-EXTENSIONS.md) — LocalStack and Terraform resource lifecycle verified; learner/application integration pending

Stage 10 requires one selected integration, not every optional technology. Extensions are separate from core-course completion.

## Completion rule

Check a stage here only after its required practical work, failure/recovery exercise and learner explanation are demonstrated and recorded. A successful agent command or tool installation alone does not complete learning. Link the supporting task and date in the stage document. Stage 0 remains open for the learner checkpoint despite the successful runtime checks.

## Keep goals and tasks together

During relevant conversations and learning sessions:

1. Open the stage checklist and its latest linked task before continuing.
2. Update that task for the same topic, or create the next numbered task for distinct work.
3. Record actual commands/results, failures, recovery, decisions and remaining work in the task.
4. Check only supported stage items and link the task evidence. Leave understanding items open until the learner demonstrates them.
5. Update stage status, this index and the task index together; preserve historical observations.
6. Finish the task with a usable handover. Start the next stage after the current checkpoint is demonstrated.

This is the project convention for active work, not a background watcher. Reassess runtime health and resource capacity when resuming; earlier readiness evidence is a dated snapshot.

## Teaching lessons

- [Terragrunt Teacher](../labs/terragrunt/terragrunt-teacher.md) — read the shared file and dev unit first; Terragrunt validation remains pending.

Use English based on ASD-STE100 for all project explanations.
This includes chat replies, comments, task records, and teaching documents.
See [writing rules](../LEARNING_CODE_STANDARD.md) and [Task 006](../tracebility-doc/TASK-006-ADD-SIMPLE-CODE-COMMENTS.md).
This language change does not complete a learning stage.

- [Stage 1: Terraform Teacher](<../labs/stage-01-terraform/Terraform Teacher.md>) — start with Sections 1–4, then follow the study route.

Add each later lesson when its stage starts. Use a topic-specific filename beside the stage code.

## Current handover

Complete the Stage 0 learner checkpoint using [Task 003](../tracebility-doc/TASK-003-STAGE0-WORKSTATION-AND-CLUSTER.md). The user requested starting Stage 1; its namespace lifecycle passed and the sandbox was removed. Stage 0 and Stage 1 learner checkpoints remain pending. Follow the [Stage 1 lab guide](../labs/stage-01-terraform/README.md) and [Task 005](../tracebility-doc/TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md). Existing ARC failures are separate from this course's completed core readiness checks. [Task 004](../tracebility-doc/TASK-004-ADD-STAGE-GOALS-AND-CHECKLISTS.md) records this documentation structure.

LocalStack preparation started early at user request. See [Task 012](../tracebility-doc/TASK-012-LOCALSTACK-SETUP-AND-PORTABILITY.md) and [LocalStack Teacher](<../labs/localstack/LocalStack Teacher.md>). Activation, storage checks and Windows CLI installation passed. The current Terraform learner checkpoint remains open.

Selected architecture: application workloads run inside Minikube; LocalStack remains outside in Docker. Read [Architecture Teacher](<Application Architecture Teacher.md>) and [Task 013](../tracebility-doc/TASK-013-APPLICATION-PLACEMENT-AND-CONNECTIONS.md). No learning checkpoint or application deployment is completed by this documentation decision.

Application source is prepared in [Task 014](../tracebility-doc/TASK-014-FRONTEND-AND-PYTHON-API-SOURCE.md).
Read [Application Teacher](<../apps/order-processing/Application Teacher.md>) before the next application exercise.
Dockerfiles and Kubernetes implementation are deferred at the user's request. Stage 0 and Stage 1 learner checkpoints remain open.

Documentation follow-up, 2026-10-12: [Task 015](../tracebility-doc/TASK-015-EXPLAIN-CROSS-PROJECT-WORKING-FILES.md) identifies the working copies and documentation skill files in the sibling Elastic Runner folder. Learning-stage status is unchanged.

Learning resume, 2026-10-12: the guided Terraform explanation checkpoint has started in [Task 005](../tracebility-doc/TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md). Begin with the first prediction in [Terraform Teacher](<../labs/stage-01-terraform/Terraform Teacher.md>). Learner completion and Docker/Kubernetes practice remain pending.

First learner answer recorded, 2026-10-12: no automatic Terraform repair and plan's proposed changes were explained. Feedback covers apply and desired configuration versus live drift. Continue Task 005; the full Stage 1 checkpoint remains open.

Teaching mode, 2026-10-12: continuous explanation in Codex, then separate assessment in ChatGPT using the delivered commit. [Task 018](../tracebility-doc/TASK-018-CONTINUOUS-TEACHING-AND-CHATGPT-REVIEW.md) records the complete Terraform walkthrough and review prompt. Learner checkpoints remain open.

Current route clarification, 2026-10-12: use Terraform to provision S3, DynamoDB, and SQS in external LocalStack, then connect that same module to Terragrunt while preserving its state. The namespace lab was an introduction, not a replacement for AWS provisioning. [Task 010](../tracebility-doc/TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md) records the route. The review prompt now lists actual pushed topic commits; no learner checkpoint is completed by this documentation.

Terraform AWS implementation, 2026-10-12: [Task 019](../tracebility-doc/TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md) records provisioning, API checks, drift repair and cleanup/recreation. Start with [Terraform AWS Resources Teacher](<../labs/terraform-aws/Terraform AWS Resources Teacher.md>). Existing state will support the next Terragrunt lesson. Learner assessment remains external and pending.

Terraform AWS publication, 2026-10-12: the approved implementation and delivery record are pushed to main. [ChatGPT review guide](../labs/terraform-aws/CHATGPT_REVIEW_GUIDE.md) explains the generated prompt with actual published commits. Publication does not complete a learner checkpoint.

Repository preference, 2026-10-12: stage and commit checked changes automatically; ask before pushing. [Task 017](../tracebility-doc/TASK-017-STAGE-AND-COMMIT-AUTOMATICALLY-ASK-BEFORE-PUSH.md) records this change. Learning-stage completion is unchanged.

Repository organization follow-up, 2026-10-12: [Task 016](../tracebility-doc/TASK-016-CONSOLIDATE-LEARNING-PREPARATION-FILES.md) consolidates the former cross-project working files.
Preparation evidence is now inside this repository's archive; current lab entry points and learner checkpoints are unchanged.
