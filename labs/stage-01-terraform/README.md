# Stage 1: Terraform namespace lifecycle

[Stage goals](../../Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md) · [Goals index](<../../Goal/0) goals.md>) · [Task evidence](../../tracebility-doc/TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md)

## Start with the teaching lesson

Read [Terraform Teacher.md](<Terraform Teacher.md>) for a guided lesson.
It explains the tools, each file, the operation sequence, and the learning checkpoints.
Use this README as a compact command reference afterward.

Teaching continues without in-chat quiz interruptions.
After reading the lesson, use [ChatGPT Review Prompt.md](<ChatGPT Review Prompt.md>) for a separate review.
Use the exact teaching commit supplied in the delivery message.

## How to read the code

The four HCL files contain explanations beside each block and setting.
Read the comments before you run a command.
See the [comment standard](../../LEARNING_CODE_STANDARD.md), [lock file guide](LOCK_FILE_GUIDE.md), and [state and plan guide](STATE_AND_PLAN_GUIDE.md).

## What you are learning

Terraform describes desired infrastructure, compares it with state and the live API, and proposes changes.

| Concept | In this exercise |
| --- | --- |
| Provider | The HashiCorp Kubernetes plugin talks to the Kubernetes API. |
| Resource | `kubernetes_namespace_v1.lab` declares one namespace. |
| Variable | `kubeconfig_path` selects the local client configuration file. |
| Output | Namespace name/UID and context are readable results. |
| State | Local `terraform.tfstate` maps the resource address to its real namespace. |
| Pin | Terraform 1.16.5 and provider 3.3.0 are exact selected versions. |
| Lock file | `.terraform.lock.hcl` records the provider selection and package hashes; keep it in Git. |

The provider selects `minikube` explicitly even if your current context changes. Confirm that this kubecontext still points to your laptop Minikube before running. This directory manages only `platform-iac-lab`, separate from application namespace `order-processing-lab`. Do not import an existing namespace for this exercise.

State is local to this directory. Never commit state, kubeconfig or saved plans. Check the repository's ignore rules. Do not copy another lab's state into this directory.

## Prepared readable files

During assistant-run lab work, readable copies are refreshed after saved-plan creation and state changes.
Open plan views in Readable Files.
Open state views and the commented copy in Readable State Files.
See the [inspection guide](STATE_AND_PLAN_GUIDE.md) for the folder contents and optional manual refresh.

## Before you run

Stage 0 learner checkpoint remains pending; the user requested proceeding to Stage 1. Practise both learning checkpoints before marking either stage complete.

The prepared tool is installed in a versioned user-local directory; global PATH is unchanged:

```powershell
# Open PowerShell in this labs/stage-01-terraform directory.
# Set the executable path for Terraform 1.16.5 in the local application directory.
$tf = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'
# Display the Terraform executable version.
& $tf version
# Inspect the lifecycle services for the profile named minikube.
minikube status --profile=minikube
# Use the minikube context to inspect node readiness.
kubectl --context=minikube get nodes
# Display the sandbox name if it exists. Return no name if it is absent.
kubectl --context=minikube get namespace platform-iac-lab --ignore-not-found -o name
```

The last command must return no namespace before your first apply. If it exists unexpectedly, inspect who created it and its contents before proceeding.

## Predict, run and explain

### 1. Initialize and validate

Predict: initialization downloads a provider; it does not create the namespace.

```powershell
# Download the required provider and prepare this directory. This command does not create the namespace.
& $tf init
# Check the HCL layout without changing the files.
& $tf fmt -check
# Check the configuration structure and provider arguments. This command does not prove cluster readiness.
& $tf validate
```

Explain the difference between Terraform itself and its provider.

### 2. Review a plan

Predict: exactly one namespace will be created.

```powershell
# Save the proposed creation changes to a plan file. This command does not apply them.
& $tf plan '-out=create.tfplan'
# Display the saved plan so you can inspect its changes before apply.
& $tf show create.tfplan
```

Check the context in configuration and namespace name before applying. Read every action; stop if unrelated resources appear.

### 3. Apply and inspect state

```powershell
# Apply the saved creation plan to create the declared namespace.
& $tf apply create.tfplan
# Inspect the namespace and its current labels through the Kubernetes API.
kubectl --context=minikube get namespace platform-iac-lab --show-labels
# Display the output values from the local Terraform state.
& $tf output
# Display the resource addresses recorded in local state.
& $tf state list
# Display the stored attributes for the namespace resource.
& $tf state show kubernetes_namespace_v1.lab
# Compare configuration, state, and the live object. A matching object needs no changes.
& $tf plan
```

Explain why the next plan should report no changes. State maps Terraform's address to a real object; the live cluster and the configuration can still drift apart.

### 4. Introduce and repair drift

Predict: changing the label outside Terraform creates drift; the next plan proposes an in-place update.

```powershell
# Change only the exercise label outside Terraform. The overwrite option permits changing an existing value.
kubectl --context=minikube label namespace platform-iac-lab exercise=changed-outside-terraform --overwrite
# Save the proposed changes that restore the desired label value.
& $tf plan '-out=repair.tfplan'
# Display the saved plan so you can inspect its changes before apply.
& $tf show repair.tfplan
# Apply the saved repair plan to restore the declared label.
& $tf apply repair.tfplan
# Inspect the namespace and its current labels through the Kubernetes API.
kubectl --context=minikube get namespace platform-iac-lab --show-labels
# Compare configuration, state, and the live object. A matching object needs no changes.
& $tf plan
```

Explain which label is desired and why applying the plan repairs the difference without replacing the namespace.

### 5. Destroy only the empty sandbox namespace

First confirm no workload was added during the exercise:

```powershell
# Inspect Pods only in the sandbox namespace before deletion.
kubectl --context=minikube -n platform-iac-lab get pods
# Save a plan to delete all resources managed by this directory. Inspect the namespace before apply.
& $tf plan -destroy '-out=destroy.tfplan'
# Display the saved plan so you can inspect its changes before apply.
& $tf show destroy.tfplan
# Apply the saved deletion plan. Namespace deletion also deletes its contents.
& $tf apply destroy.tfplan
# Display the sandbox name if it exists. Return no name if it is absent.
kubectl --context=minikube get namespace platform-iac-lab --ignore-not-found -o name
# Display the resource addresses recorded in local state.
& $tf state list
```

Predict: the namespace disappears, other namespaces remain, and state has no managed resources. A fresh normal plan would propose creating it again. Namespace deletion deletes everything inside it; keep this sandbox empty.

Quote the entire saved-plan option in PowerShell, as shown above, to keep the filename in one native argument. Saved plans are ignored. Provider cache and local state remain available for repetition. Check native-command exit codes: in PowerShell, `$LASTEXITCODE` carries the result, and plan `-detailed-exitcode` uses 0=no changes, 2=changes, 1=error.

## Explain before checking the goal complete

1. What did init download, and what did apply create?
2. What is the difference between configuration, live object and state?
3. Why did the manual label change produce an update rather than a replacement?
4. What does destroy remove, and what does it leave behind?
5. Why does switching your global context not change this provider's explicit context?

Record your answers and any mistakes/recovery in the linked task. The agent's successful run proves the lab works; it does not establish your learning checkpoint.

## Official references

- [Install Terraform](https://developer.hashicorp.com/terraform/install)
- [Verify binary archives](https://developer.hashicorp.com/terraform/tutorials/cli/verify-archive)
- [Kubernetes provider](https://registry.terraform.io/providers/hashicorp/kubernetes/3.3.0/docs)
- [Namespace resource](https://registry.terraform.io/providers/hashicorp/kubernetes/3.3.0/docs/resources/namespace_v1)
- [Terraform plan](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Terraform state](https://developer.hashicorp.com/terraform/language/state)
