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
It supplies a local backend path during Terraform initialization.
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
The Terragrunt executable was not found on PATH. Its HCL and dev backend have not been verified by Terragrunt.
An optional Python HCL parser check failed because the Windows Python launcher could not start.
No Terragrunt init, plan, apply, state migration, or infrastructure change ran during this preparation.

References: [Terragrunt HCL blocks](https://docs.terragrunt.com/reference/hcl/blocks/), [Terragrunt functions](https://docs.terragrunt.com/reference/hcl/functions/), and [Terragrunt installation](https://docs.terragrunt.com/getting-started/install/).

## Results

Status: files and lesson prepared. Validation and dev adoption are pending.
Staging and prod are not deployed. The learner checkpoint remains open.

### Handover

- Starting point: `labs/terragrunt/terragrunt-teacher.md` and the four HCL files.
- Remaining work: install a compatible Terragrunt version, validate the HCL, then initialize dev and inspect its state list and plan.
- Acceptance: dev uses the existing state and three `module.order_storage` addresses; its plan proposes no unintended changes. Staging and prod remain untouched.
- Authorization: the user requested the files and step-by-step learning. The user runs the practice commands. Ask before a new Git push.

Next task: Not assigned.
