# TASK: 019 - Terraform local AWS resource lifecycle

## Understanding

Date/timezone: 2026-10-12, Asia/Calcutta.
Request: proceed with Terraform provisioning local S3, DynamoDB and SQS, then connect the working module to Terragrunt.
Preceding route: [Task 010](TASK-010-APPLICATION-DRIVEN-LEARNING-PROPOSAL.md). Teaching preference: [Task 018](TASK-018-CONTINUOUS-TEACHING-AND-CHATGPT-REVIEW.md).
Scope: Terraform AWS-provider module, explicit LocalStack endpoints, lifecycle verification, continuous teaching and readable plan/state views. Terragrunt and application deployment follow later.

## Implementation

Repository: cherrykrishcopilot2/handson-learning-technologies-locally; branch main.
Starting revision: `80d6c8b`. Working tree clean; that route commit is local and not yet pushed.
Terraform executable 1.16.5 already exists. Official registry metadata reports AWS provider 6.68.0, published 2026-10-07. Pin that exact provider for this exercise.
Use separate names prefixed `order-processing-lab-tf`; do not adopt the earlier script-created fixtures.
The reusable child module contains resources and outputs; the root owns provider settings and local state.
Keep state outside provider/Terragrunt caches for the later transition. Generated state and plans remain ignored.

## Execution

Observed preflight: the sandbox denied Docker named-pipe and loopback socket access. The authorized retry found the existing LocalStack container stopped with exit code 137; the endpoint refused connections.
Restarted the existing Compose lab using its protected credential through the existing startup script. No credential value was printed or copied into this repository.
Runtime initialization, plans, applies, API readback, drift repair and cleanup results will be recorded as each completes.

### Verified runtime results

| Action | Observed result |
| --- | --- |
| fmt / PowerShell parsing / Terraform validate | Passed. |
| init | AWS provider 6.68.0 installed, signed by HashiCorp; provider lock generated. |
| Initial API inventory | The three dedicated resource names were absent. |
| Create plan / apply | Exactly 3 additions; 0 updates/deletions. All three created. |
| Service checks | S3 object write/read, DynamoDB consistent item readback, SQS send/receive/delete passed. |
| Initial convergence | No changes; detailed exit code 0. |
| Deliberate drift | Live queue visibility changed through the SDK from 30 to 60 seconds. Configuration stayed 30. |
| Repair plan / apply | Exactly one in-place queue update, 60 to 30. No creation or deletion. |
| Repair API/identity checks | Visibility restored; queue URL and ARN unchanged; next plan had no changes. |
| Endpoint guard | A nonlocal endpoint input was rejected by validation. No plan was saved for that failed input. |
| Destroy plan / apply | Exactly 3 deletions; all three dedicated resources deleted. |
| Absence/state checks | APIs confirmed absence; managed resource list was empty. |
| Recreate plan / apply | Exactly 3 additions; resources recreated for handover. |
| Final functional checks / convergence | S3/DynamoDB/SQS checks passed again; final plan had no changes. |
| Final state | 3 managed resources; lineage 069dd2c6-1ebd-5e0f-0ee7-e40dec2f87c0 preserved; serial 13. |

Applied saved plans only after checking their JSON action/address scope. Creation/recreation targeted the explicit loopback endpoint. Repair targeted only module.order_storage.aws_sqs_queue.jobs. Deletion targeted only the three dedicated resources.
API verification removed its temporary object/item and deleted its test queue message. Infrastructure remains provisioned for Terragrunt. No application AWS integration or Minikube operation ran.
Readable views were refreshed after each saved-plan creation and each state-changing apply. Original checksums remained unchanged by inspection. Final folders contain four plan text views, a state text view and an explained JSONC copy; their generated contents remain ignored.
An early direct state read overlapped Terraform's convergence plan and hit a file lock. Retried after Terraform finished; read succeeded. No state was modified to bypass the lock.
The user requested a meaningful lesson filename. Renamed the new lesson to Terraform AWS Resources Teacher.md and repaired its links; the earlier namespace teacher remains separate.

### Source and handover review

The root controls the provider/backend and calls module.order_storage. The child defines only resources, inputs and outputs. Preserve this module address prefix when adding Terragrunt. Pointing directly to the child requires an explicit state migration; do not silently recreate resources.
Checked authored links, code fences, formatting, script syntax, ignored generated files and the final source diff before local commit. No independent reviewer or GitHub Actions run is claimed.
The bounded source scan found no recognizable private-key, GitHub token, real AWS access-key, or LocalStack token patterns in the new source. This is not a comprehensive secret detector. Git ignore checks confirmed state, plans, provider cache and readable views are excluded; the generated provider lock is included.
Sources: [LocalStack Terraform configuration](https://docs.localstack.cloud/aws/connecting/infrastructure-as-code/terraform/), [official AWS provider registry metadata](https://registry.terraform.io/v1/providers/hashicorp/aws), and the pinned provider documentation linked in the teacher.

## Results

Status: local implementation and runtime lifecycle complete. Commit/publication results are recorded at delivery; push requires approval. Learner assessment and practical repetition remain pending.
Learner assessment remains separate from agent execution. LocalStack persistence remains disabled in the existing Compose lab.

### Handover

- Starting point: [Terraform AWS Resources Teacher](<../labs/terraform-aws/Terraform AWS Resources Teacher.md>) beside labs/terraform-aws, plus labs/localstack for emulator startup. The user requested this topic-specific filename during implementation; links were updated.
- Remaining work: publish reviewed commits after approval; provide actual pushed topic history for ChatGPT assessment. Then begin Terragrunt around the same Terraform configuration and authoritative local state. Application integration remains later work.
- Acceptance: exactly three Terraform resources at explicit local endpoints; functional S3/DynamoDB/SQS readback; correct drift plan; no unintended resources changed; prepared readable copies; repeatable handover for Terragrunt.
- Authorization/dependencies: the user authorized proceeding with this local Terraform lesson. Stage/commit are automatic after checks. Ask before pushing the concrete reviewed commits. System sandbox controls still apply.

Final local state: LocalStack is running; bucket order-processing-lab-tf-artifacts, table order-processing-lab-tf-orders, and queue order-processing-lab-tf-jobs exist. Backend path is labs/terraform-aws/terraform.tfstate. Emulator persistence remains disabled; do not stop/recreate it before a later state/resource check without expecting possible data loss.

### Local delivery record

Implementation saved as `db1b92125bf8c095a7b33488640c6fb666b4c506` with the checked source, provider lock, lesson, stage updates and runtime evidence. All generated state/plans/views remain ignored. Added a tracked ChatGPT review guide after that source commit. The exact published-topic prompt is prepared after push approval so no local commit is falsely described as pushed. Publication is pending approval; no AWS lesson push is claimed yet.

Next task: Not assigned.
