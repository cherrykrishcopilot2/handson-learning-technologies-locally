# Stage 1: Terraform Teacher

Updated: 2026-10-12.
Topic: one namespace in local Minikube.

[Stage checklist](../../Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md) · [Quick guide](README.md) · [Recorded run](../../tracebility-doc/TASK-005-STAGE1-TERRAFORM-NAMESPACE-LIFECYCLE.md)

## How to use this lesson

Start with understanding, then read the code, then practise.
Do not run every command before you understand its purpose.
Use the README as a command reference after this lesson.

Teaching preference, 2026-10-12: read the explanations continuously.
You do not need to answer questions in the Codex chat between teaching steps.
Use the completed lesson and [ChatGPT review prompt](<ChatGPT Review Prompt.md>) for a separate review afterward.
Questions and predictions below are optional review/practice material, not required interruptions during teaching.

| Learning question | What this lesson gives you |
| --- | --- |
| Where do I start? | Read Sections 1–4 first. Establish the goal, tools, and three views of the resource. |
| Why am I learning this? | You must understand a change before you create, repair, or delete infrastructure. |
| What am I working with? | Section 5 connects each file to its role in the exercise. |
| How do I use it? | Sections 6–7 guide one operation at a time, with predictions and observable results. |
| How do I read the results? | Section 8 explains generated files. Section 9 helps diagnose common failures. |
| How do I know I understand? | Section 10 asks you to explain the process without copying the commands. |

### Follow this study order

1. Read Sections 1–4. Explain configuration, live object, and state in your own words.
2. Read versions.tf, variables.tf, main.tf, and outputs.tf while following Section 5.
3. Check the prerequisites in Section 6. Resolve an unexpected result before proceeding.
4. Complete Step A, then Step B. Explain both before creating the namespace.
5. Complete Steps C–D. Compare Kubernetes output with Terraform's recorded values.
6. Complete Steps E–F. Explain the difference and its repair before cleanup.
7. Complete Step G, then Section 8. Explain why the state is now empty.
8. Answer Section 10 without the answer notes. Compare your explanation afterward.

You can use several short sessions.
At a stopping point, record the last completed step and the actual namespace state.
On return, inspect that state before continuing.
Do not restart at creation if your namespace already exists.

## 1. Start with the learning goal

You will learn how Terraform creates, records, changes, and deletes a resource.
Our resource is a Kubernetes namespace named `platform-iac-lab`.

A namespace groups resources inside one cluster.
A namespace is not a second cluster.
Our namespace is an empty learning area.
The existing application and platform namespaces are separate.

At the end, explain these five ideas:

1. Configuration describes the result you want.
2. A provider sends requests to the target system.
3. State records the objects Terraform manages.
4. A plan proposes changes.
5. Apply performs the changes in a plan.

Then explain a manual label change and its repair.

Reading this lesson is preparation.
Your own explanation and successful practice complete the learning checkpoint.

## 2. Know what has already happened

The agent completed the runtime exercise on 2026-10-11.
It created the namespace, changed one label, repaired the label, and deleted the namespace.
The repair kept the namespace's unique identifier.
The original namespace names were unchanged after cleanup.

The local state contained no resources after destruction.
Your independent repetition and explanation remain open.
Stage 0's explanation checkpoint also remains open.

This is a record of that run.
Check current cluster readiness before you practise.
Old output does not prove that the cluster is ready now.

## 3. Understand the tools before the files

### Terraform

Terraform reads configuration and proposes changes to managed objects.
It runs when you start a command.
It does not continuously watch this namespace after the command ends.

A manual change can therefore remain until you run Terraform again.
Later, Argo CD will teach a different reconciliation workflow.

### Kubernetes

Kubernetes provides an API for cluster objects.
API means application programming interface.
A program sends requests to this interface.

Terraform uses the Kubernetes provider to send those requests.
Kubernetes creates or changes the namespace.
Terraform records the result in state.

### Minikube

Minikube supplies our existing local Kubernetes cluster.
Terraform does not create this cluster in Stage 1.
Terraform manages only the declared namespace.

### kubectl

kubectl is a command-line client for Kubernetes.
It lets us inspect the namespace directly.
It also lets us introduce a controlled label change.

A successful kubectl command does not prove that Terraform state matches the live object.
They are different views of the same system.

### PowerShell

PowerShell runs the commands in this lesson.
The `&` character starts the executable stored in a variable.
The `$tf` variable will contain the Terraform executable path.

### Provider

A provider is a plugin for Terraform.
It knows how to communicate with a particular system.

Our provider is `hashicorp/kubernetes`.
Terraform and this provider have separate version numbers.
Our selected versions are Terraform 1.16.5 and provider 3.3.0.

### Kubeconfig and context

Kubeconfig stores connection information for Kubernetes clients.
A context selects a cluster, a user identity, and an optional default namespace.

Our provider explicitly selects the context named `minikube`.
kubectl commands in this lesson also use `--context=minikube`.

The context name alone is not proof of its destination.
Confirm that it still identifies your local Minikube cluster.

## 4. Keep three things separate

| Item | What it describes | Where you see it |
| --- | --- | --- |
| Configuration | The result you want. | The .tf files. |
| Live object | The object currently in Kubernetes. | kubectl output. |
| State | The objects and values Terraform has recorded. | terraform.tfstate and Terraform state commands. |

For our label, configuration says `exercise=baseline`.
After creation, the live namespace has that value.
State records the namespace and its attributes.

Next, kubectl changes the live label.
The configuration still says `baseline`.
Terraform reads the live object during the next normal plan.
It detects the difference and proposes a repair.

State is not a copy of the entire cluster.
It records this configuration's managed objects.
An empty resource list does not mean the cluster has no resources.

### First guided checkpoint

Resume session: 2026-10-12. This is a prediction exercise, not a new runtime result.

Configuration contains `exercise=baseline`.
Suppose the namespace exists and its live label becomes `exercise=changed-outside-terraform`.
No Terraform command runs after this manual change.

Predict whether Terraform repairs the label immediately.
Then explain what a normal `terraform plan` proposes and whether that plan performs the repair.
Finally, name the command that performs the reviewed change.

Use configuration, live object, and state as separate terms in your explanation.
Your answer and later practice are still needed before completing the checkpoint.

#### Repair drift or change the desired result

Learner discussion, 2026-10-12: the learner correctly identified that Terraform does not repair drift automatically.
The learner also identified that plan shows proposed additions, updates, and deletions.

For this exercise, keep `exercise=baseline` in the configuration.
The live label changed; the desired value did not change.
A normal `terraform plan` proposes restoring the live label.
Plan does not perform this repair.
`terraform apply` performs the reviewed changes.

Edit configuration when you want a different desired result.
Do not edit it just to accept an unwanted manual change.
`terraform show repair.tfplan` displays a saved plan.
`terraform output` displays declared output values from state; it does not display the proposed changes.

Next prediction: suppose the live label is `baseline` after repair.
You now change the configuration to `exercise=canary`.
Explain what the next normal plan proposes and why this differs from repairing unwanted drift.
This is a proposed exercise; no command has run for this discussion.

### The connection path

This diagram shows the configured path.
The namespace exists only between successful creation and destruction.

```mermaid
flowchart LR
  %% The configuration supplies the desired settings.
  C[".tf files: desired settings"] --> T["Terraform"]
  %% State supplies Terraform's recorded object mapping.
  S["Local state: recorded objects"] --> T
  %% Terraform uses the provider to communicate with Kubernetes.
  T --> P["Kubernetes provider"]
  %% Kubeconfig supplies the explicit local connection context.
  K["Kubeconfig: minikube context"] --> P
  %% The provider sends requests to the local API.
  P --> A["Local Kubernetes API"]
  %% Kubernetes manages the actual namespace object.
  A --> N["Namespace: platform-iac-lab"]
```

Terraform saves updated state after a successful apply.
The saved plan is a proposal for that operation.
It is not the live namespace.

### See how Terraform finds drift

Drift means that the live object differs from the declared configuration.
The arrows show the inputs to a normal plan and the proposed repair.
An apply is a separate action after you review the plan.

```mermaid
flowchart LR
  %% A manual change affects the live label first.
  MANUAL["kubectl changes the live label"] --> LIVE["Kubernetes: changed label"]
  CONFIG["Configuration: exercise is baseline"] --> PLAN["Normal Terraform plan"]
  STATE["Stored state: managed namespace mapping"] --> PLAN
  LIVE -->|"provider reads the live object"| PLAN
  PLAN --> REVIEW["Review the saved repair plan"]
  REVIEW --> APPLY["Apply: restore the baseline label"]
  APPLY --> FIXED["Kubernetes: baseline label restored"]
  APPLY --> UPDATED["State: record the apply result"]
```

The manual change does not edit the HCL files.
The next normal plan reads the live object through the provider.
The plan proposes a change. Apply performs that change.
This diagram assumes the normal refresh behavior used by this lesson.

## 5. Take a tour of every file

Terraform reads the .tf files in this directory together.
The names help us organize the code.
They do not make Terraform execute versions.tf before main.tf.

Terraform follows dependencies between values and resources.

| File or directory | Purpose | Who writes it |
| --- | --- | --- |
| [versions.tf](versions.tf) | Selects allowed executable and provider versions. | We write it. |
| [main.tf](main.tf) | Selects the provider context and declares the namespace. | We write it. |
| [variables.tf](variables.tf) | Declares the kubeconfig path input. | We write it. |
| [outputs.tf](outputs.tf) | Declares values to display and store as outputs. | We write it. |
| [.terraform.lock.hcl](.terraform.lock.hcl) | Records provider selection and package checksums. | Terraform generates it. |
| .terraform/ | Contains local initialization data and installed providers. | Terraform generates it. |
| create.tfplan | Saves the proposed namespace creation. | Terraform generates it. |
| repair.tfplan | Saves the proposed label repair. | Terraform generates it. |
| destroy.tfplan | Saves the proposed namespace deletion. | Terraform generates it. |
| terraform.tfstate | Records the current local state snapshot. | Terraform writes it. |
| terraform.tfstate.backup | Holds an earlier state snapshot. | Terraform writes it. |
| [inspect-generated-files.ps1](inspect-generated-files.ps1) | Creates readable local copies without applying a plan. | We write it. |
| Readable Files/ | Holds readable saved-plan views. | The inspection script writes it. |
| Readable State Files/ | Holds the state view and commented state copy. | The inspection script writes it. |
| [README.md](README.md) | Gives a compact command reference. | We write it. |
| Terraform Teacher.md | Teaches the concepts and connects the files to the exercise. | We write it. |
| [LOCK_FILE_GUIDE.md](LOCK_FILE_GUIDE.md) | Explains generated provider lock fields. | We write it. |
| [STATE_AND_PLAN_GUIDE.md](STATE_AND_PLAN_GUIDE.md) | Explains how to inspect saved plans and state. | We write it. |

The root [ignore rules](../../.gitignore) exclude state, plans, provider cache, and local inspection copies.
The provider lock file remains in Git.
The [stage goal](../../Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md) tracks learning.
The [task index](<../../tracebility-doc/0) task.md>) points to execution evidence and handover.

### Read versions.tf

`required_version` checks the Terraform executable.
The equals sign permits only version 1.16.5.

`required_providers` declares the provider dependency.
`source` identifies the publisher and provider.
`version` permits only provider 3.3.0.

The provider lock file records the selected package and checksums.
It does not select the cluster.
It also does not install the Terraform executable.

Pause here.
Explain why two version numbers are required.

### Read variables.tf

The input variable is named `kubeconfig_path`.
Its type is `string`, which means a text value.
Its default is `~/.kube/config`.

The default applies when no other value is supplied.
The provider uses `pathexpand` to expand the home-directory symbol `~`.

The `description` supplies help text.
It does not open the file or connect to Kubernetes.

We use a variable for the local file path.
We keep the target context fixed in this first exercise.

Pause here.
Identify the input and the code that uses it.

### Read the provider block in main.tf

`config_path` points to the kubeconfig file.
`config_context` selects `minikube` inside that file.

The provider needs both the connection details and a context choice.
It does not create a namespace merely because this block exists.

The namespace name belongs to the resource block.
The selected cluster belongs to the provider configuration.

Pause here.
Explain why the kubeconfig path and namespace name are different settings.

### Read the resource block in main.tf

`kubernetes_namespace_v1` is the provider's resource type.
`lab` is the local Terraform name.

Together, they form the address `kubernetes_namespace_v1.lab`.
Terraform uses that address in plans and state.

Inside `metadata`, the actual Kubernetes name is `platform-iac-lab`.
The word `lab` is not the namespace's Kubernetes name.

The `labels` map stores names and text values.
Our labels identify the manager, learning stage, and exercise value.
They do not grant access permissions.

The `exercise` label is our repair target.
Its desired value is `baseline`.

Pause here.
Give the Terraform address and Kubernetes name without looking at the code.

### Read outputs.tf

An output exposes a selected value.
It does not create another resource.

`namespace_name` reads the name from the resource.
`namespace_uid` reads its Kubernetes unique identifier.

`metadata[0]` selects the first item in the provider's metadata list.
List positions start at zero.
The list structure is part of the provider's resource model.

The context output is the literal text `minikube`.
It reports the configured setting.
It is not an independent test of the destination.

Pause here.
Explain why the namespace identifier is useful during the repair exercise.

## 6. Prepare your practice session

Use one PowerShell window for this session.
The window must use the Stage 1 lab as its current directory.
Run the commands in order.
Keep that window open so `$tf` remains available.

If you opened the repository root, change directory first:

```powershell
# Select the lab directory relative to the repository root.
Set-Location -LiteralPath './labs/stage-01-terraform'
```

Then prepare the executable path and inspect the local cluster:

```powershell
# Store the installed Terraform 1.16.5 executable path in a variable.
$tf = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'

# Start that executable and display its version.
& $tf version

# Inspect the existing local profile's lifecycle services.
minikube status --profile=minikube

# Inspect the node through the explicitly selected context.
kubectl --context=minikube get nodes

# Display the sandbox name if it exists. Return no name if it is absent.
kubectl --context=minikube get namespace platform-iac-lab --ignore-not-found -o name
```

Expected before a fresh practice run:

- The executable reports version 1.16.5.
- Minikube services are running.
- The node is Ready.
- The namespace query prints no namespace name.

These are expected results, not new observations from this lesson.
If the namespace already exists, inspect its source and contents before continuing.
Keep existing application and platform resources outside this exercise.

The root ignore rules keep generated local files outside Git.
They do not stop Terraform from writing local state.

## 7. Learn the lifecycle one operation at a time

### Read the practice route

Follow this route one operation at a time.
Each plan is a proposal. Read it before you apply it.

```mermaid
flowchart TD
  %% Preparation checks the directory before resource changes.
  PREP["A: init, format check, and validate"] --> CREATE["B: save and review creation plan"]
  CREATE --> APPLY["C: apply creation plan"]
  APPLY --> VERIFY["Inspect the live namespace and stored state"]
  VERIFY --> MATCH["D: plan shows no changes"]
  MATCH --> DRIFT["E: change one live label with kubectl"]
  DRIFT --> REPAIR["Save and review the repair plan"]
  REPAIR --> RESTORE["F: apply the repair and verify the label"]
  RESTORE --> CLEAN["Plan shows no changes again"]
  CLEAN --> REMOVE["G: save and review the destroy plan"]
  REMOVE --> DESTROY["Apply the destroy plan"]
  DESTROY --> CHECK["Verify namespace absent and managed state empty"]
```

The repair changes a label in place.
The destroy step removes only the empty practice namespace.
Refresh readable copies after a saved plan or state change, as described in Section 8.
The chart explains the exercise. It does not run these operations.

### Step A: Prepare the directory

Predict first: no namespace will be created.

```powershell
# Prepare the directory and install or reuse the required provider.
& $tf init

# Check formatting without changing the source files.
& $tf fmt -check

# Check configuration structure and provider arguments.
& $tf validate
```

Init prepares the backend, dependencies, and provider selection.
A backend is the place where Terraform stores state.
This configuration uses the default local backend.

Fmt checks source layout.
Validate checks configuration consistency.
Neither check proves that the current cluster connection works.

If initialization succeeds, read the provider version in its output.
Read the generated lock file next.

Before continuing, explain what init prepared.

### Step B: Save and read the creation proposal

Predict first: one namespace will be added.

```powershell
# Save the proposed changes without applying them.
& $tf plan '-out=create.tfplan'

# Display the saved plan without terminal color codes.
& $tf show -no-color ./create.tfplan
```

The `-out` option saves the proposal.
The quoted argument keeps the filename in one PowerShell argument.
The plan is binary; use show to read it.

The expected summary is:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

This summary is an example for the unchanged lesson configuration.
Read your actual output before applying.

Find these details:

- The resource address is `kubernetes_namespace_v1.lab`.
- The namespace name is `platform-iac-lab`.
- The desired exercise label is `baseline`.
- The operation is creation, shown by `+`.

A value marked `known after apply` will be determined later.
The namespace identifier is one such value.

Before continuing, explain why plan did not create the namespace.

### Step C: Apply the creation proposal

Predict first: Kubernetes will create the namespace.
Terraform will record the object and output values.

```powershell
# Perform the changes from the saved creation plan.
& $tf apply ./create.tfplan

# Inspect the actual namespace and its labels through Kubernetes.
kubectl --context=minikube get namespace platform-iac-lab --show-labels

# Display the output values stored in Terraform state.
& $tf output

# Display the resource addresses recorded in Terraform state.
& $tf state list

# Display the stored attributes for the namespace resource.
& $tf state show kubernetes_namespace_v1.lab
```

Applying a saved plan does not ask for another interactive approval.
Review the plan before this command.
The file you supply determines the planned operations.

Expected results:

- Kubernetes shows the namespace and its labels.
- State list shows one managed resource address.
- Output shows the namespace name and identifier.

The recorded run added one namespace.
Your repetition must establish its own result.

Write down the namespace identifier.
You will compare it after repair.

### Step D: Check a matching configuration

Predict first: the next plan proposes no resource changes.

```powershell
# Compare the declared settings with recorded state and the live object.
& $tf plan
```

A matching object should produce a no-change result.
Terraform did not continuously enforce the labels between commands.
It inspected them when you ran this plan.

Before continuing, explain why another apply is unnecessary here.

### Step E: Introduce a controlled difference

Predict first: the live label changes, while main.tf still says `baseline`.

```powershell
# Change one label directly through Kubernetes.
# The overwrite option permits changing the label's existing value.
kubectl --context=minikube label namespace platform-iac-lab exercise=changed-outside-terraform --overwrite

# Inspect the changed label before Terraform repairs it.
kubectl --context=minikube get namespace platform-iac-lab --show-labels

# Save the proposed repair without performing it.
& $tf plan '-out=repair.tfplan'

# Read the repair proposal.
& $tf show -no-color ./repair.tfplan
```

This difference is called drift.
The normal plan reads the live object and compares it with configuration.
It proposes restoring the declared value.

The expected summary is:

```text
Plan: 0 to add, 1 to change, 0 to destroy.
```

The `~` symbol means an update in place.
The label should change from `changed-outside-terraform` to `baseline`.

The proposed repair does not require namespace replacement.
If your plan proposes replacement or unrelated changes, inspect the cause before applying.

Before continuing, explain which value Terraform treats as the desired value.

### Step F: Apply the repair

Predict first: the label returns to `baseline`.
The namespace identifier stays the same.

```powershell
# Perform the saved repair.
& $tf apply ./repair.tfplan

# Inspect the restored label.
kubectl --context=minikube get namespace platform-iac-lab --show-labels

# Display the stored namespace identifier for comparison.
& $tf output namespace_uid

# Check that the repaired object now matches configuration.
& $tf plan
```

Compare the identifier with your creation result.
The recorded run preserved it during repair.
An unchanged identifier confirms that Kubernetes did not replace this namespace.

A new no-change plan confirms the declared label now matches.
It does not prove that every resource in the cluster is healthy.

### Step G: Remove the empty practice namespace

Predict first: only this configuration's managed namespace will be deleted.

Namespace deletion also deletes its contents.
Keep this namespace empty during the exercise.
Inspect any unexpected contents before deletion.

```powershell
# Check for Pods in the practice namespace.
kubectl --context=minikube -n platform-iac-lab get pods

# Save a proposal to delete resources managed by this configuration.
& $tf plan -destroy '-out=destroy.tfplan'

# Inspect the resource address and namespace in the deletion proposal.
& $tf show -no-color ./destroy.tfplan

# Perform the reviewed deletion proposal.
& $tf apply ./destroy.tfplan

# Confirm that Kubernetes no longer reports the namespace.
kubectl --context=minikube get namespace platform-iac-lab --ignore-not-found -o name

# Confirm that this state has no managed resource addresses.
& $tf state list
```

The Pod check is a useful inspection.
It is not a complete inventory of every possible namespaced object.
Our fresh exercise adds only the namespace and changes its label.

The expected plan has one deletion.
After apply, the namespace query and state list should return no names.

Terraform keeps the source files and provider files.
It also keeps a local state file with no managed resources.
A fresh normal plan can propose creation again.

Before continuing, explain why the state file still exists after destruction.

## 8. Read the generated files with the correct tool

The `.tf` files are HCL source.
HCL means HashiCorp Configuration Language.
Read their comments in the editor.

The `.tfplan` files are binary saved proposals.
Use show or their readable text copies.

The `terraform.tfstate` file is JSON.
JSON means JavaScript Object Notation.
Its fields contain Terraform's stored snapshot.

JSON does not permit comments.
The learning copy uses JSONC, which means JSON with Comments.
Use the explained copy to read field explanations.
Terraform still uses the original JSON state.

During assistant-run lab work, the assistant refreshes readable copies after creating a plan or changing state.
Open the prepared copies directly.
The following command is an optional refresh for your own practice.

```powershell
# Generate readable views of the available saved plans and current state.
# The script verifies that the original files remain unchanged.
& ./inspect-generated-files.ps1
```

The script reads available source files.
It skips a source file that the exercise has not created yet.

Open plan views in `Readable Files/`.
Open the state view and commented copy in `Readable State Files/`.
The text views preserve Terraform's descriptions.
The explained JSONC copy adds comments beside the state fields.

After destruction, `resources: []` means no managed resources are recorded.
`outputs: {}` means no output values remain in that snapshot.
`serial` identifies a state revision.
`lineage` identifies the state history.

The backup is an earlier snapshot.
It does not represent an additional active namespace.

Read the [state and plan guide](STATE_AND_PLAN_GUIDE.md) for the complete field table.

## 9. Understand common failures

| What you see | What to inspect | What to do next |
| --- | --- | --- |
| Terraform executable is absent | The selected executable path and installation. | Locate the selected version before using the commands. |
| Required version is unsupported | The version output and versions.tf. | Use the lesson's selected executable version. |
| Too many command-line arguments | The saved-plan option in PowerShell. | Quote the entire option, such as '-out=create.tfplan'. |
| Context was not found | The context entries in the selected kubeconfig. | Find the local minikube entry before proceeding. |
| Connection is refused | Minikube services and the context destination. | Restore the local cluster connection before planning. |
| Namespace already exists | The live namespace and local state list. | Determine which configuration manages it before making changes. |
| Saved plan is stale | Whether another apply changed this state. | Create and review a fresh plan. |
| State list is empty after destroy | The recorded deletion result. | Treat this as the expected final result. |

Validation success is not connection success.
A correct connection is not proof that a proposed change is appropriate.
Use the actual plan and object inspection to establish the result.

For a native PowerShell command, inspect its exit code immediately.
Another native command can replace that value.

```powershell
# Display the exit code from the most recent native command.
$LASTEXITCODE
```

With plan's `-detailed-exitcode` option:

- 0 means success with no changes.
- 2 means success with proposed changes.
- 1 means an error.

This option changes the meaning of exit code 2.
Do not treat every nonzero plan result as an error when you use it.

## 10. Test your understanding

Answer these questions before checking the stage complete:

1. Which tool creates the cluster, and which tool creates this namespace?
2. Why does Terraform need a Kubernetes provider?
3. What is the difference between lab and platform-iac-lab?
4. What does the kubeconfig path select?
5. What does config_context select?
6. What did init prepare?
7. What does a saved plan contain?
8. Why did the manual label change require an update rather than replacement?
9. Why did the repaired namespace keep its identifier?
10. Why can state be empty while the cluster still contains other namespaces?
11. What files remain after destruction?
12. Why does the commented JSONC copy not replace the real state?

Write predictions before your next run.
Record your actual output and explanation in the task record.
Record mistakes and the steps that corrected them.

### Compare your explanation after you answer

- Minikube manages cluster lifecycle. This Terraform configuration manages one namespace.
- The provider communicates with the Kubernetes API.
- lab is the local Terraform name. platform-iac-lab is the Kubernetes name.
- The path identifies a kubeconfig file. The context identifies an entry inside that file.
- Init prepares the directory and required dependencies.
- The saved plan contains proposed operations for a specific run.
- The changed label can be updated without deleting the namespace.
- An unchanged namespace identifier shows that the object was preserved.
- This state tracks only its managed objects, not every object in the cluster.
- Source, provider files, plans, and the empty local state can remain after destruction.
- Comments require a learning copy because the real JSON state does not permit them.

Use these points to check your explanation.
Do not mark completion merely because the sentences look familiar.

## 11. Connect the lesson to later stages

Stage 2 introduces Terragrunt and reusable modules.
The provider, resource, plan, and state concepts still apply.

Later Kubernetes stages add application objects.
Kustomize will teach how to produce manifests from a base and overlays.
Argo CD will teach how Git changes reach the cluster through reconciliation.

Keep the IaC sandbox separate from the application namespace.
IaC means infrastructure as code.
Assign one manager to each resource before combining these tools.

## 12. Where to continue

Start with the commented files.
Then perform each prediction and practice step.
Finish with the understanding questions.

Use [Stage 1 goals](../../Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md) to record progress.
Use [task records](<../../tracebility-doc/0) task.md>) for evidence and handover.
Stage 1 remains open until you explain and repeat the exercise.

## 13. Continuous walkthrough: what each operation means

This section teaches the complete foundation without asking you to stop and answer.
Examples describe proposed practice. No new runtime execution is claimed.

### The system and the files

Minikube supplies the existing Kubernetes cluster.
Terraform does not create that cluster in this lesson.
Terraform manages one namespace inside it.
A namespace groups Kubernetes objects. It is not another cluster.

Terraform reads all `.tf` files in this directory as one configuration.
The filenames help people organize the lesson; they do not define an execution order.

| File | Read it for | Effect |
| --- | --- | --- |
| `versions.tf` | Terraform and provider version requirements. | Selects the permitted tools. It does not select the target cluster. |
| `variables.tf` | The `kubeconfig_path` input. | Supplies a file path, normally `~/.kube/config`. It does not copy credentials. |
| `main.tf` | Provider settings and the namespace resource. | Selects context `minikube` and declares `platform-iac-lab` with labels. |
| `outputs.tf` | Values to display after apply. | Reads the namespace name and UID; declares a context text output. It creates no extra objects. |
| `.terraform.lock.hcl` | Provider selection and package checksums. | Records the chosen provider dependency. Keep it in Git. |
| `terraform.tfstate` | Managed-object mapping and stored attributes. | Records what this configuration manages. Keep it outside Git. |

The provider is a plugin named `hashicorp/kubernetes`.
It sends requests to the Kubernetes API, or application programming interface.
Kubeconfig supplies connection details and a user identity.
`config_context = "minikube"` selects an entry inside that file.
It takes precedence over the global current context for this provider.
Verify the entry still points to the local cluster before practice.

The resource type is `kubernetes_namespace_v1`.
Its local Terraform name is `lab`.
Its complete Terraform address is `kubernetes_namespace_v1.lab`.
Its real Kubernetes name is `platform-iac-lab`.
These names have different roles; they do not identify two namespaces.

### Initialize and check

`terraform init` prepares the working directory and required provider.
It does not create this namespace.
`terraform fmt -check` checks formatting without rewriting files.
`terraform validate` checks configuration structure and arguments.
Validation does not prove the cluster is reachable.

The executable is installed in a versioned folder rather than the global PATH.
The following PowerShell setup prepares a variable for the lesson commands.
Run from the stage directory only when you begin practice.

```powershell
# Store the prepared Terraform executable path in a variable named tf.
# LOCALAPPDATA identifies this Windows user's local application directory.
# Join-Path combines that directory with the versioned installation path.
$tf = Join-Path $env:LOCALAPPDATA 'hands-on-learning\tools\terraform\1.16.5\terraform.exe'
# The ampersand starts the executable whose path is stored in tf.
# Init prepares this directory and its required provider; it does not create the namespace.
& $tf init
# Check formatting without changing the source files.
& $tf fmt -check
# Validate the configuration structure; do not treat this as a cluster readiness check.
& $tf validate
```

### Plan, inspect, and apply

A normal plan compares configuration, recorded state, and current managed-object attributes read through the provider.
It proposes operations to reach the desired configuration.
The plan does not execute those resource changes.

| Plan symbol | Meaning |
| --- | --- |
| `+` | Create a resource. |
| `~` | Update the existing resource in place. |
| `-` | Destroy a resource. |
| `-/+` | Destroy and recreate a resource. This is a replacement, not an in-place update. |

If the sandbox is absent and state is empty, the expected creation plan has one addition.
That is an expectation for practice, not a current cluster observation.

```powershell
# Save proposed resource operations to create.tfplan without performing them.
# Quote the entire option so PowerShell passes it as one native argument.
& $tf plan '-out=create.tfplan'
# Display the saved plan for review.
& $tf show create.tfplan
# Perform the operations from that reviewed saved plan.
# This creates the namespace if the saved plan proposes its creation and apply succeeds.
& $tf apply create.tfplan
```

Saved plans describe a particular proposed change. They are not reusable source configuration.
A later state-changing operation can make a saved plan stale.
Create and review a fresh plan when its assumptions no longer hold.

Apply sends the resource operations through the provider.
Kubernetes assigns a UID, or unique identifier, to the namespace.
Terraform records the resulting managed-object mapping and attributes in state.
State is not a backup of the entire cluster or the application's order data.

`terraform state list` displays managed resource addresses.
`terraform state show kubernetes_namespace_v1.lab` displays that resource's stored attributes.
`terraform output` displays declared output values stored in state.
`terraform show create.tfplan` displays a saved plan; these commands serve different purposes.

The `cluster_context` output is declared text. It does not independently verify the actual target cluster.
A matching configuration and live object should produce a subsequent plan with no resource changes.

### Repair drift or choose a new desired value

Drift means the live object differs from the declared desired result.
Suppose configuration says `exercise=baseline`, but kubectl changes the live label to another value.
Terraform does not repair it automatically after the kubectl command.
The next normal plan proposes an in-place label update back to `baseline`.
Applying that reviewed plan performs the repair.
The namespace stays the same object; this label update does not replace it.

Suppose you instead want the label to become `canary`.
Change the configuration to `exercise=canary`, then review and apply the new plan.
The desired result has changed, so Terraform now proposes updating the live label to `canary`.
Both examples update a label; the reason for the update differs.
Do not change configuration to accept an unwanted manual change when your goal is to restore the declared value.

```mermaid
flowchart TD
  C["Configuration: desired label"] --> P["Plan: compare and propose"]
  S["State: recorded managed object"] --> P
  L["Kubernetes: live namespace"] --> P
  P --> R["Read the saved plan"]
  R --> A["Apply the reviewed operations"]
  A --> K["Kubernetes changes the namespace"]
  K --> U["Terraform records the result in state"]
```

Arrows into Plan show its information sources.
The later arrows show the proposed review-and-apply sequence.
This diagram explains the operation. It does not establish current runtime state.

### Delete the sandbox and read the remaining files

A destroy plan proposes deletion of resources managed by this configuration.
It does not propose deleting the Minikube cluster or unrelated namespaces.
Deleting a namespace also deletes resources inside it, so keep this exercise namespace empty.

```powershell
# Save proposed deletion operations for this configuration's managed resources.
& $tf plan -destroy '-out=destroy.tfplan'
# Read the deletion plan before performing it.
& $tf show destroy.tfplan
# Perform only the operations in that reviewed deletion plan.
& $tf apply destroy.tfplan
```

Successful cleanup leaves no managed namespace resource in this local state.
The `.tf` files still declare the namespace.
A later normal plan therefore proposes creating it again.
Source files, provider cache, lock file, saved plans, and an empty state can remain after cleanup.
Destroying infrastructure does not mean deleting the working directory.

After creating a saved plan or changing state during assistant-run practice, the assistant runs `inspect-generated-files.ps1`.
It prepares readable views without changing the original plan or state.
Those generated views remain outside Git.
This explanation created neither a saved plan nor a state change.

### Common errors and their meaning

A refused connection usually requires checking the cluster, selected context, and endpoint.
An unsupported version requires checking `versions.tf` and the selected executable/provider.
An unexpected existing namespace requires checking ownership and state before making changes.
Do not remove state to hide a mismatch; state connects configuration addresses with managed objects.

For `plan -detailed-exitcode`, 0 means no changes, 2 means proposed changes, and 1 means an error.
In PowerShell, read `$LASTEXITCODE` immediately after the native command.

### Teaching delivery and separate assessment

This walkthrough completes the written foundational explanation, not the learner checkpoint.
Use [ChatGPT Review Prompt.md](<ChatGPT Review Prompt.md>) after finishing the lesson.
The delivery message supplies the exact commit and source paths.
Ask ChatGPT to assess understanding separately and distinguish explanations from actual practical execution.
Private-repository access must be established before it claims to have read the files.

## Official references

- [Initialization](https://developer.hashicorp.com/terraform/cli/commands/init)
- [Planning](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Applying](https://developer.hashicorp.com/terraform/cli/commands/apply)
- [State purpose](https://developer.hashicorp.com/terraform/language/state/purpose)
- [Provider configuration](https://registry.terraform.io/providers/hashicorp/kubernetes/3.3.0/docs)
