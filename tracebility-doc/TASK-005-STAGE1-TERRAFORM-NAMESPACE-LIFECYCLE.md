# TASK: 005 - Stage 1 Terraform namespace lifecycle

## Understanding

Date/timezone: 2026-10-11, Asia/Calcutta.

The user requested pushing the goal documents and starting Stage 1. Proceeding to Stage 1 was explicitly requested while Stage 0's learner checkpoint remains pending; neither learning checkpoint is marked complete.

Previous task: [Task 004](TASK-004-ADD-STAGE-GOALS-AND-CHECKLISTS.md).
Scope: Terraform fundamentals with a single local Minikube namespace, including plan/apply/state, harmless label drift, repair and destruction.

## Implementation

Repository: [handson-learning-technologies-locally](https://github.com/cherrykrishcopilot2/handson-learning-technologies-locally), branch `main`. Verified base and published goal-document commit: `4332dd4270a04990e20a56f7ca97fd01d8c24e56`.

Runtime tested the new files in the working tree atop that base. The implementation commit will be identified by Git history; no unverified SHA is claimed here.

- Added [Stage 1 lab](../labs/stage-01-terraform/README.md) with separate versions, provider/resource, variable and output files.
- Installed Terraform 1.16.5 in `%LOCALAPPDATA%/hands-on-learning/tools/terraform/1.16.5/`. Global PATH unchanged.
- Archive: `terraform_1.16.5_windows_amd64.zip`; SHA256 `01700102b7291f95c0ab61394b55bfd5f57a12ac65632c2c1958691c8cf438ef`, matched the official HTTPS checksum list. No GPG signature verification of that list was performed.
- Exact Terraform and Kubernetes provider 3.3.0 pins in [versions.tf](../labs/stage-01-terraform/versions.tf). Initialization reported the provider signed by HashiCorp; generated [provider lock file](../labs/stage-01-terraform/.terraform.lock.hcl) is retained for Git.
- Provider explicitly selects `minikube`; namespace name is fixed to `platform-iac-lab`. The variable selects a local kubeconfig path; kubeconfig itself is not copied to the repository.
- Existing ignore rules exclude Terraform state, provider cache and saved plans. Updated goal/task records and README links.

## Execution

### Publication and preflight

Observed: committed and pushed the goal documents as `4332dd4` to `origin/main`. The initial staged diff check found extra blank lines at EOF; corrected those before committing.

Sandboxed Docker/local API queries were denied. Approved execution outside the sandbox confirmed Minikube services Running and node Ready, Kubernetes v1.37.0. `platform-iac-lab` was absent. The selected kubecontext API endpoint was loopback; no cloud cluster was targeted.

Terraform was absent from PATH and the inspected common installation locations. Downloaded the selected official binary and verified the archive checksum. Terragrunt is deferred to Stage 2.

### Runtime results

| Action | Observed result |
| --- | --- |
| fmt / init / validate | Passed; provider 3.3.0 initialized and lock file generated |
| Initial creation plan | 1 add, 0 change, 0 destroy |
| Apply creation | 1 namespace added |
| Output / state list | Context minikube; namespace platform-iac-lab; sole resource kubernetes_namespace_v1.lab |
| Initial convergence check | No changes; detailed exit code 0 |
| External label change | exercise=changed-outside-terraform |
| Repair plan | 0 add, 1 change, 0 destroy; update in place to exercise=baseline |
| Apply repair | 1 resource changed; label restored; UID unchanged |
| Post-repair convergence | No changes; detailed exit code 0 |
| Destroy plan / apply | 0 add, 0 change, 1 destroy; sandbox namespace deleted |
| Final checks | Namespace absent; no managed resource addresses in local state; original namespace names preserved |

Created namespace UID: `ec675535-b839-4dd2-9483-0d749e3fb6ae`. The repaired namespace had the same UID. No Pods were present before destruction.

Namespace names before/after: `arc-runners`, `arc-systems`, `default`, `kube-node-lease`, `kube-public`, `kube-system`, `observability`. Matching names demonstrate this exercise preserved that namespace set; this is not a fresh health check of every existing workload.

Before applying each saved plan, inspected its JSON and verified exactly the expected create/update/delete action for `kubernetes_namespace_v1.lab` and the fixed sandbox namespace.

### Failure and recovery

The first plan invocation failed with `Too many command line arguments` because the saved-plan option was not quoted correctly for PowerShell. Retried with `'-out=create.tfplan'`; succeeded. The guide quotes saved-plan options and explains native exit codes. No cluster mutation occurred in the failed plan.

The deliberate drift was a label update on our newly created sandbox namespace. Terraform detected the difference, proposed an in-place repair and restored the desired label without replacement.

## Results

Status: runtime lifecycle complete; learner checkpoint pending. Cluster remains running; sandbox namespace removed. Local generated state/cache/plans remain excluded from Git. No application deployment, Terragrunt unit or new platform stack was installed.

Understand: configuration declares the desired label. Execute: create, inspect, manually change, repair, destroy. Result: lifecycle passed; the learner must still independently explain and repeat it.

### Handover

- Starting point: `main`, [Stage 1 guide](../labs/stage-01-terraform/README.md), [stage checklist](../Goal/STAGE-01-TERRAFORM-FUNDAMENTALS.md), and the versioned Terraform executable. Generated local state has no managed resources; a fresh normal plan proposes creation again.
- Remaining work: explain provider/resource/variable/output/state and init/plan/apply/destroy; predict outcomes and repeat the exercise independently. Complete the outstanding Stage 0 explanation too.
- Acceptance: record the learner's explanations and successful repeat/recovery, then update stage and goals indexes. Agent execution alone does not complete learning.
- Authorization/dependencies: the user authorized pushing documentation and starting Stage 1; approvals covered local tool download and lab operations. Stage 2 remains planned and was not executed.

### Follow-up: 2026-10-11

The tested Stage 1 lab was committed and pushed as `a5cd584a736b219f0456c5f7f2212eb63c0ffc03`. The user requested ASD-STE100 explanations beside code. [Task 006](TASK-006-ADD-SIMPLE-CODE-COMMENTS.md) adds those explanations. The learner checkpoint remains pending.

Next task: 006 - Add simple code comments for learning.

### Guided learning resume: 2026-10-12

Understanding: the user said "let begin" after the agreed resume route: Terraform checkpoint, application request flow, then Docker/Kubernetes together.
Implementation: added a first guided prediction to [Terraform Teacher](<../labs/stage-01-terraform/Terraform Teacher.md>) and updated stage/index records. Existing HCL is unchanged.
Verified starting revision: `47ae8823ffd41bf59e7e39f9eb88ed626e2b499b`, branch `main`, clean working tree.
Execution: read the four HCL files, teacher, README, stage goals, and previous Task 005 evidence. No Terraform command or cluster operation ran. No new plan or state was created, so generated-file inspection is not applicable.
Results: explanation session started. Learner answers, current cluster readiness, and independent repetition remain pending. The earlier successful runtime exercise is historical evidence.
Handover: first distinguish desired configuration, the live namespace, and recorded state. Predict the response to changing `exercise` outside Terraform. Explain whether plan repairs it and which command performs the change. Review the learner's answer before proceeding to practice or Docker. Do not mark a checkpoint complete from this explanation alone.
Validation/publication: local-link checks and `git diff --check` passed. Committed the five lesson/progress files as `dd0ffbb` and pushed `main` to the private learning repository. This evidence is saved in a follow-up documentation commit.
Terminology clarification: the user asked whether staging outside the sandbox still means this repository. Yes: Git staging selects files in this repository for a commit. Escalation permits writing its protected `.git` metadata; no lesson files move to another workspace.

### First learner answer: 2026-10-12

User-provided evidence: the learner said Terraform does not repair automatically, and plan shows additions, updates, and deletions. The learner was unsure of the repair command and suggested changing configuration before applying.
Feedback: `terraform apply` performs the reviewed change. For unwanted live-label drift, configuration already has the desired `baseline` value and stays unchanged. Editing configuration is appropriate when the desired result changes. `terraform show` displays a saved plan; `terraform output` reads declared outputs from state.
Implementation: added this explanation and the next prediction to the teacher; recorded partial progress in the stage and indexes. Starting revision: `4fc71f3`, branch `main`, clean working tree, one local commit awaiting push approval.
Execution: documentation review only. No Terraform command, saved plan, state change, or cluster operation occurred. Readable-file inspection is therefore not applicable.
Results: two concepts were demonstrated in the learner's answer. Command identification and the desired-change versus drift distinction need a follow-up answer. Full concept explanations and independent practice remain pending; no broad checklist item is completed.
Handover: assume repair restored the live label to `baseline`. The learner now changes configuration to `exercise=canary`. Ask what the next normal plan proposes and why. Continue this record for the same lesson. Stage and commit reviewed documentation locally; obtain approval before pushing.

### Teaching mode correction: 2026-10-12

The user prefers continuous teaching without in-chat quiz interruptions. Codex supplies the complete explanation and a commit-specific prompt; ChatGPT performs later assessment. The earlier interactive handover is superseded by this preference. [Task 018](TASK-018-CONTINUOUS-TEACHING-AND-CHATGPT-REVIEW.md) records the walkthrough and delivery. The first learner answer remains historical evidence; broader assessment and practical repetition remain pending.

Next task: Not assigned.
