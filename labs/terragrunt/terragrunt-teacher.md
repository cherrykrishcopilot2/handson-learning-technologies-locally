# Terragrunt Teacher: local environments

## 1. Learning goal

Use Terragrunt to run the existing Terraform root for three environments.
Start with dev. Keep the existing bucket, table, queue, and state.
Staging and prod are prepared for later practice. They are not deployed.

Terraform defines and manages the resources.
Terragrunt supplies shared settings and environment inputs to Terraform.
LocalStack emulates the AWS service APIs on this laptop.
An API is an interface that accepts requests from a program.
This lab uses `http://127.0.0.1:4566`, the local LocalStack endpoint.

## 2. Read the files in this order

1. Read `root.hcl`. It gives all units one Terraform source and one backend rule.
2. Read `dev/terragrunt.hcl`. It keeps the existing resource prefix.
3. Read `staging/terragrunt.hcl`. It uses a separate prefix.
4. Read `prod/terragrunt.hcl`. It uses another separate prefix.
5. Read `../terraform-aws/main.tf` and its `modules/order-storage` child.
6. Read `../terraform-aws/backend.tf` and `variables.tf`.

A unit is a Terragrunt configuration directory. Each unit runs a Terraform root.
An input is a value that Terragrunt passes to a Terraform variable.
The `include` block reads common settings from `root.hcl`.
The `source` setting selects the existing Terraform root. That root calls `module.order_storage`.
The common `queue_visibility_seconds` input is `30` seconds.
Each environment supplies its own `resource_prefix` input.

## 3. State and resource names

State is the file that maps Terraform addresses to managed resources.
The local backend stores that state on this computer.
Dev points to `../terraform-aws/terraform.tfstate`, relative to this lesson folder.
This is the existing state file. It stays outside the Terragrunt cache.
The cache is a temporary working copy of the Terraform source.
Staging and prod use `terraform.tfstate` in their own unit directories.
Git ignores these state files. Keep them private and keep backups safe.

| Unit | Resource prefix | State file | Status |
| --- | --- | --- | --- |
| dev | `order-processing-lab-tf` | `labs/terraform-aws/terraform.tfstate` | Initialized and checked with a no-change plan on 2026-11-09. |
| staging | `order-processing-lab-tf-staging` | `labs/terragrunt/staging/terraform.tfstate` | Prepared, not deployed. |
| prod | `order-processing-lab-tf-prod` | `labs/terragrunt/prod/terraform.tfstate` | Prepared, not deployed. |

The dev prefix has no `-dev` suffix. Changing it would change resource names.
Dev keeps the address prefix `module.order_storage` by using the same root.
Do not point Terragrunt directly at `modules/order-storage` for this transition.
Do not run two Terraform or Terragrunt operations on the same state at once.

## 4. First practice: inspect before apply

These are the practice steps. The user ran steps 1 through 6 for dev on 2026-11-09.
LocalStack had lost its resources after its container stopped. The user reviewed a three-create plan and recreated them with Terragrunt.
The later dev plan showed no changes. Staging and prod were not deployed.

1. Check that LocalStack is running and that Terraform is version `1.16.5`.
2. Install Terragrunt using the [official installation guide](https://docs.terragrunt.com/getting-started/install/). Record its exact version.
3. From `labs/terragrunt/dev`, run `terragrunt --version`.
4. Initialize dev with `terragrunt run -- init`. This selects the configured local state path.
5. Run `terragrunt run -- state list`. Check for the three `module.order_storage` addresses.
6. Run `terragrunt run -- plan`. Expect no resource changes if LocalStack and state still match.
7. Stop if the plan proposes creation, replacement, or deletion. Diagnose the state path and live resources first.

The `init` command prepares Terraform and its backend. The `plan` command previews changes.
A no-change plan does not prove that staging or prod exists.
Do not run apply merely to make a no-change plan pass.
Do not delete or move the existing state as a shortcut.
Do not run a saved plan from an earlier exercise. Create a fresh plan when needed.

## 5. Later exercises

After the dev plan is verified, change an input for a controlled practice plan.
Review the proposed change before any apply. Restore the input after practice.
For path recovery, use a deliberately incorrect source path in a separate practice copy.
Restore the path and validate it. Do not alter the live state file.
Staging and prod require their own deliberate plan and separate user decision before apply.
Their names and local state locations avoid sharing dev's state and resource names.

## 6. Reading results and recovery

- `3 to add` for dev can mean Terragrunt selected an empty state or LocalStack lost resources. Check both before apply.
- A backend initialization error can mean that the absolute state path is incorrect. Inspect the path before changing anything.
- A provider error can mean LocalStack is stopped or the provider is unavailable. Check the endpoint and Terraform initialization.
- `No changes` means the refreshed resources matched the configuration at plan time.
- LocalStack persistence is disabled in this lab. A restart can remove emulator data. Terraform cannot restore lost application data.
- The readable state inspector currently targets the Terraform AWS root and its existing dev state. Use it after dev state changes.

## 7. Later ChatGPT review

After the files are committed and pushed, provide ChatGPT the exact published revision and all pushed commits for this topic.
Ask it to read this lesson, all four Terragrunt HCL files, and the Terraform AWS root and child module.
Ask it to explain one file at a time and ask questions only after the teaching.
If it cannot access the private repository, give it the files. It must not claim to have read unseen files.

Sources: [Terragrunt HCL blocks](https://docs.terragrunt.com/reference/hcl/blocks/), [Terragrunt functions](https://docs.terragrunt.com/reference/hcl/functions/), and [Terraform local backend](https://developer.hashicorp.com/terraform/language/backend/local).
