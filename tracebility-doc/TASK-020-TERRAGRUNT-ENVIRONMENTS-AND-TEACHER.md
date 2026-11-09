# TASK: 020 - Terragrunt environments and teacher

## Understanding

Date: 2026-11-01, Asia/Calcutta.
The user requested a Terragrunt lesson with dev, staging, and prod files.
Use dev first. Preserve the current Terraform resources and state.
Explain each file and add comments. Add `terragrunt-teacher.md` for later ChatGPT teaching.
The user reported that the destroy command was not applied.
The preceding Terraform implementation is [Task 019](TASK-019-TERRAFORM-LOCAL-AWS-RESOURCE-LIFECYCLE.md).

## Implementation

Repository: `handson-learning-technologies-locally`, branch `main`, base `bbf953d`.
The shared `labs/terragrunt/root.hcl` selects the existing Terraform root.
Each environment file supplies its own local backend path during Terraform initialization.
Dev selects the existing state file and resource prefix.
Staging and prod use separate state files and distinct resource prefixes.
Each environment has a commented Terragrunt unit file.
The teacher explains the files, state, practice order, and recovery.

## Execution

User-provided evidence: Terraform apply created three resources. A service smoke test passed.
The user changed the SQS visibility setting outside Terraform, reviewed a plan, and applied the repair.
The user then reported a no-change Terraform plan and no destroy apply.
These results came from the chat; no separate durable transcript is recorded here.

Observed on this workstation: Terraform reports version `1.16.5`.
The existing local state reports lineage `069dd2c6-1ebd-5e0f-0ee7-e40dec2f87c0`, serial `19`, and three resource records.
Git ignores example environment state and Terragrunt cache paths.
The user installed Terragrunt `v1.2.1` and reported that HCL validation returned exit code `0`.
Observed from user screenshot: `terragrunt run -- init` failed because Terragrunt tried to load `labs/terragrunt/terraform-aws`, which does not exist.
Codex then changed the source and backend path logic. The user questioned that change. Codex restored `root.hcl` and all three unit files to their original committed contents.
Observed: Terragrunt `v1.2.1` HCL validation passes with the restored files. This validates syntax only; it does not resolve the source path.
The dev state path resolves to `labs/terraform-aws/terraform.tfstate`; the state contains three resources.
Performed by: Codex. After restoring the original HCL files, `terragrunt render --json` showed the dev source and backend settings.
Codex resolved the rendered source to `labs/terraform-aws` and confirmed that the source directory exists.
The rendered backend argument points to the existing `labs/terraform-aws/terraform.tfstate` file.
The rendered resource prefix is `order-processing-lab-tf`.
This read-only check resolves the path question from the failed init. It does not prove that init succeeds.
User-provided output: `terragrunt run -- init` then succeeded from `labs/terragrunt/dev`.
Terraform configured the local backend, loaded `module.order_storage`, and installed the locked AWS provider `v6.68.0`.
The output did not show a state migration prompt. The next check must confirm which resource addresses dev sees.
An optional Python HCL parser check failed because the Windows Python launcher could not start.
No Terragrunt init, plan, apply, state migration, or infrastructure change ran during this preparation.

References: [Terragrunt HCL blocks](https://docs.terragrunt.com/reference/hcl/blocks/), [Terragrunt functions](https://docs.terragrunt.com/reference/hcl/functions/), and [Terragrunt installation](https://docs.terragrunt.com/getting-started/install/).

## Results

Status: dev HCL, init, state list, live resource inspection, and no-change plan passed. Learner explanation and later exercises remain open.
Staging and prod are not deployed. The learner checkpoint remains open.

### Handover

- Starting point: `labs/terragrunt/terragrunt-teacher.md` and the four HCL files.
- Remaining work: guide the learner through shared inputs, state locations, and the later controlled input-change exercise.
- Acceptance: dev uses the existing state and three `module.order_storage` addresses; its plan proposes no unintended changes. Staging and prod remain untouched.
- Authorization: the user requested the files and step-by-step learning. The user runs the practice commands. Ask before a new Git push.

Next task: Not assigned.

### Dev outputs: 2026-11-09

User-provided output: `terragrunt run -- output` returned the dev resource prefix, LocalStack endpoint, bucket name, table name, queue URL, and queue ARN.
Performed by: Codex. Checked `labs/terraform-aws/outputs.tf`, the child module outputs, root variables, and dev Terragrunt inputs.
The root passes `resource_prefix` from the dev input and `localstack_endpoint` from the validated Terraform default.
The root passes the four resource results from `module.order_storage`.
The child module reads the bucket name, table name, queue URL, and queue ARN from its managed resources.
These read-only outputs do not prove that the learner can yet trace each value independently.

Next task: Not assigned.

### Dev resource recreation: 2026-11-09

User-provided output: the user approved the fresh `terragrunt run -- apply` plan.
The apply completed with three additions, zero changes, and zero deletions.
It recreated only the DynamoDB table `order-processing-lab-tf-orders`, S3 bucket `order-processing-lab-tf-artifacts`, and SQS queue `order-processing-lab-tf-jobs`.
The LocalStack service had lost these resources after its stopped container was restarted.
This apply does not restore application data that LocalStack lost.

Performed by: Codex. The first generated-file inspection failed in the sandbox because it redirected `LOCALAPPDATA` to a path without Terraform.
The approved retry ran `inspect-generated-files.ps1` and refreshed all available plan and state views.
The script confirmed that original plan and state checksums were unchanged by inspection.
The dev state kept lineage `069dd2c6-1ebd-5e0f-0ee7-e40dec2f87c0`, advanced to serial `23`, and contains three resource records.
The next check is the live LocalStack resource inspection, followed by a dev no-change plan.

Next task: Not assigned.

### Dev convergence: 2026-11-09

User-provided output: `verify-resources.ps1 -Mode inspect` passed. The bucket exists, the table is `ACTIVE`, and queue settings match.
The user ran `terragrunt run -- plan` from dev. Terraform loaded AWS provider `v6.68.0`, refreshed the three resources, and reported `No changes. Your infrastructure matches the configuration.`
This verifies the Terragrunt dev wrapper with the existing state and the recreated LocalStack resources at plan time.
Staging and prod have not run. The learner explanation and later exercises remain open.

Next task: Not assigned.

### Dev plan after LocalStack restart: 2026-11-09

User-provided output: LocalStack started, and `verify-resources.ps1 -Mode absent` confirmed the Terraform bucket, table, and queue were absent.
The user ran `terragrunt run -- plan` from `labs/terragrunt/dev`.
The plan proposed three creations, zero changes, and zero deletions.
The addresses were `module.order_storage.aws_dynamodb_table.orders`, `module.order_storage.aws_s3_bucket.artifacts`, and `module.order_storage.aws_sqs_queue.jobs`.
The plan was not saved. No apply result has been reported.
This result matches the empty LocalStack service after restart while the local Terraform state still records the former resources.
The next step is a fresh apply review. Apply only if it still proposes these three creations and no other changes.

Next task: Not assigned.

### Runtime check: 2026-11-09

Performed by: Codex. A read-only Docker check first failed because the sandbox denied the Docker named pipe.
The approved retry showed Docker Desktop's Linux engine at version `29.8.2`.
The LocalStack container `order-processing-storage-localstack-1` was stopped with exit code `137`, about seven days earlier.
The `minikube` container was stopped with exit code `137`, about four weeks earlier.
`minikube status --profile=minikube` reported a stopped host, kubelet, API server, and kubeconfig.
The exit code alone does not identify why the containers stopped.
No container was started during this check.
LocalStack must run before the dev Terragrunt plan can refresh the AWS resources.
Minikube is not required for that plan.

Next task: Not assigned.

### Publication: 2026-11-09

Performed by: Codex. Reviewed and committed the Terragrunt dev validation, lesson updates, and dev provider lock file in `20b3bf3`.
The staged diff check passed. The user authorized a push, and `git push origin main` published `20b3bf3`.
The dev resource inspection and no-change plan were reported by the user before this publication.
Staging and prod remain configuration only. No application integration or Minikube deployment was included.

Next task: Not assigned.
